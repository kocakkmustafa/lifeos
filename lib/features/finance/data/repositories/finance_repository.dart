import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:flutter/foundation.dart';
import 'package:lifeos/core/storage/finance_entry_write_lock.dart';
import 'package:lifeos/features/finance/domain/manual_finance_intent.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/data/repositories/money_entry_rows.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

/// Offline-first repository for Finance data.
/// Three Hive boxes: entries, portfolio assets, portfolio snapshots.
///
/// A/1 owner isolation: entry and asset rows carry [FinanceOwnerEnvelope] in
/// the same put as their business fields; snapshots use owner-qualified keys.
/// Rows without this owner's envelope (legacy unclaimed archive, other
/// owners) are never listed, summed, edited or deleted here. Mutating a known
/// ID of another owner is denied; deleting one is a silent no-op.
///
/// L2-229: once an owner's money entries were handed over ([MoneyEntryRows])
/// each is one record, which the writer of the movement writes in one
/// transaction. From then on the entries box of that owner is neither read
/// nor written here: the day's list reads the records, adding and deleting
/// an entry here does nothing, and a manual entry needs no intent.
class FinanceRepository {
  /// [money]: the entries in the store that counts. Without it only the box
  /// is known; the app always gives it.
  FinanceRepository({this._money});

  final MoneyEntryRows? _money;

  /// What [_holds] last said of the current owner; null = not asked yet.
  bool? _held;

  /// Whether [ownerRef]'s entries are records now. A writer asks it while it
  /// has the lock of its entry: the handover waits for that lock, and a
  /// writer that took it later gets its answer after the handover.
  Future<bool> _holds(String ownerRef) async {
    final money = _money;
    return _held = money != null && await money.holds(ownerRef);
  }

  /// Whether the entries of the current owner are records now.
  Future<bool> entriesAreRecords() => _holds(_owner().ref);

  /// Whether the entry [id] of the current owner, a handed-over one, stands.
  Future<bool> recordStands(String id) async {
    final row = await _money!.standing(_owner().ref, id);
    return row != null;
  }

  /// The entries of [date] of a handed-over owner that an undo took back.
  Future<Set<String>> unmadeOn(DateTime date, FinanceOwner owner) async =>
      await _holds(owner.ref)
      ? await _money!.unmadeOn(owner.ref, _dayKey(date))
      : const {};

  final _lifetime = PrivateDataLifetime();
  static const String entriesBoxName = 'finance_daily_entries';
  static const String assetsBoxName = 'finance_portfolio_assets';
  static const String snapshotsBoxName = 'finance_portfolio_snapshots';

  Box<Map>? _entriesBox;
  Box<Map>? _assetsBox;
  Box<Map>? _snapshotsBox;

  // Bind a single write attempt to the account lifetime before opening boxes.
  // Opening an encrypted box awaits its key; cancellation after action() is
  // too late to prevent a stale put/delete from reaching the shared file.
  Future<T> _write<T>(Future<T> Function() action, {FinanceOwner? owner}) =>
      _lifetime.run(() async {
        final revision = BackupLifecycle.revision;
        await _ensureBoxOpen();
        if (BackupLifecycle.isWiping || revision != BackupLifecycle.revision) {
          throw const BackupOperationCancelled();
        }
        owner?.check();
        return await action();
      });

  /// Current owner for a mutation; captured before the first await.
  static FinanceOwner _owner() => FinanceOwner.capture();

  Future<void> ensureBoxOpen() => _lifetime.run(_ensureBoxOpen);

  Future<void> _ensureBoxOpen() async {
    _lifetime.checkCurrent();
    _entriesBox ??= Hive.isBoxOpen(entriesBoxName)
        ? Hive.box<Map>(entriesBoxName)
        : await EncryptedBoxOpener.open<Map>(entriesBoxName);
    _lifetime.checkCurrent();
    _assetsBox ??= Hive.isBoxOpen(assetsBoxName)
        ? Hive.box<Map>(assetsBoxName)
        : await EncryptedBoxOpener.open<Map>(assetsBoxName);
    _lifetime.checkCurrent();
    _snapshotsBox ??= Hive.isBoxOpen(snapshotsBoxName)
        ? Hive.box<Map>(snapshotsBoxName)
        : await EncryptedBoxOpener.open<Map>(snapshotsBoxName);
    _lifetime.checkCurrent();
    final owner = _held == null ? FinanceOwner.tryCapture() : null;
    if (owner != null) await _holds(owner.ref);
  }

  /// The entries of [date], in the order of their ids: the day's list of the
  /// current owner, from the store that counts.
  Future<List<DailyFinanceEntry>> entriesOn(DateTime date) =>
      entriesBetween(date, date);

  /// The entries of the days [from] to [to] (both with), day by day.
  Future<List<DailyFinanceEntry>> entriesBetween(
    DateTime from,
    DateTime to,
  ) async {
    final owner = FinanceOwner.tryCapture();
    if (owner == null) return const [];
    if (await _holds(owner.ref)) {
      final rows = await _money!.dayList(owner.ref, _dayKey(from), _dayKey(to));
      owner.check();
      final out = [
        for (final (:row, :targetAssetId) in rows)
          DailyFinanceEntry(
            id: row.id,
            date: DateTime.parse(row.date),
            type: row.type,
            amount: row.amount,
            category: row.category.isEmpty ? null : row.category,
            targetAssetId: targetAssetId,
            note: row.note.isEmpty ? null : row.note,
            createdAt: row.createdAt,
          ),
      ];
      final place = {for (final (i, e) in out.indexed) e.id: i};
      return out..sort((a, b) {
        final c = a.date.compareTo(b.date);
        return c != 0 ? c : place[a.id]!.compareTo(place[b.id]!);
      });
    }
    owner.check();
    return [
      for (
        var day = DateTime(from.year, from.month, from.day);
        !day.isAfter(to);
        day = DateTime(day.year, day.month, day.day + 1)
      )
        ...listEntriesByDate(day),
    ];
  }

  static String _dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  bool get isReady =>
      _lifetime.isCurrent &&
      (_entriesBox?.isOpen ?? false) &&
      (_assetsBox?.isOpen ?? false) &&
      (_snapshotsBox?.isOpen ?? false);

  Box<Map> get _entries {
    _lifetime.checkCurrent();
    if (_entriesBox == null) {
      throw StateError(
        'FinanceRepository: _entriesBox is null. '
        'Call ensureBoxOpen() before accessing entries.',
      );
    }
    return _entriesBox!;
  }

  Box<Map> get _assets {
    _lifetime.checkCurrent();
    if (_assetsBox == null) {
      throw StateError(
        'FinanceRepository: _assetsBox is null. '
        'Call ensureBoxOpen() before accessing assets.',
      );
    }
    return _assetsBox!;
  }

  Box<Map> get _snapshots {
    _lifetime.checkCurrent();
    if (_snapshotsBox == null) {
      throw StateError(
        'FinanceRepository: _snapshotsBox is null. '
        'Call ensureBoxOpen() before accessing snapshots.',
      );
    }
    return _snapshotsBox!;
  }

  // ── ENTRIES ────────────────────────────────────────────────────

  Future<T> _entryWrite<T>(
    String id,
    Future<T> Function(FinanceEntryWriteToken token, FinanceOwner owner)
    action, {
    FinanceEntryWriteToken? token,
    FinanceOwner? owner,
  }) {
    final FinanceOwner bound;
    try {
      bound = owner ?? _owner();
    } catch (error, stack) {
      return Future<T>.error(error, stack);
    }
    if (token == null) {
      return FinanceEntryWriteLock.run(
        id,
        (held) => _entryWrite(id, action, token: held, owner: bound),
      );
    }
    final held = token;
    held.check(id);
    return _write(() async {
      held.check(id);
      return action(held, bound);
    }, owner: bound);
  }

  Future<DailyFinanceEntry> addEntry(DailyFinanceEntry entry) =>
      _addEntry(entry, null);

  /// L2-043: [addEntry] under an owner captured once by a caller that writes
  /// several rows (import); a switch in between makes the write fail, never
  /// land under the next owner.
  Future<DailyFinanceEntry> addEntryAs(
    DailyFinanceEntry entry,
    FinanceOwner owner,
  ) => _addEntry(entry, owner);

  Future<DailyFinanceEntry> _addEntry(
    DailyFinanceEntry entry,
    FinanceOwner? owner,
  ) => _entryWrite(entry.id, owner: owner, (token, owner) async {
    if (await _holds(owner.ref)) return entry;
    token.check(entry.id);
    final previous = _entries.get(entry.id);
    // A known ID of another owner or of the unclaimed archive is never
    // overwritten; the denial does not reveal which of them it was.
    if (previous != null && !FinanceOwnerEnvelope.owns(previous, owner.ref)) {
      throw const FinanceOwnerMutationDenied();
    }
    final row = FinanceOwnerEnvelope.stamp(entry.toJson(), owner.ref);
    if (previous != null &&
        previous.containsKey(ManualFinanceIntent.metadataKey)) {
      final original = ManualFinanceIntent.decode(previous, token.scope);
      final state = ManualFinanceIntent.state(previous);
      final changed = original.payload != ManualFinanceIntent.rowPayload(row);
      if (state == 'cancelled' || (state == 'pending' && changed)) {
        throw const ManualFinanceConflict();
      }
      // A legitimate edit after ACK supersedes the old replay receipt in
      // the SAME row put. General two-store edit atomicity is unchanged.
      row[ManualFinanceIntent.metadataKey] = state == 'complete' && changed
          ? original.metadata('superseded')
          : previous[ManualFinanceIntent.metadataKey];
    }
    token.check(entry.id);
    await _entries.put(entry.id, row);
    await RecordErasureHook.back('hive/${_entries.name}', entry.id, owner.ref);
    if (row.containsKey(ManualFinanceIntent.metadataKey)) {
      token.check(entry.id);
      await _entries.flush();
      token.check(entry.id);
    }
    return entry;
  });

  Future<void> prepareManual(
    ManualFinanceIntent intent,
    FinanceEntryWriteToken token,
  ) => _entryWrite(intent.id, (held, owner) async {
    intent.checkCurrent();
    final previous = _entries.get(intent.id);
    if (previous != null) {
      if (!FinanceOwnerEnvelope.owns(previous, owner.ref)) {
        throw const ManualFinanceConflict();
      }
      final existing = ManualFinanceIntent.decode(previous, held.scope);
      if (existing.payload != intent.payload ||
          const {
            'cancelled',
            'superseded',
          }.contains(ManualFinanceIntent.state(previous)) ||
          ManualFinanceIntent.rowPayload(previous) != intent.payload) {
        throw const ManualFinanceConflict();
      }
      return;
    }
    final row = FinanceOwnerEnvelope.stamp(intent.entry.toJson(), owner.ref)
      ..[ManualFinanceIntent.metadataKey] = intent.metadata('pending');
    held.check(intent.id);
    // Business fields + pending metadata share one atomic Hive row put.
    await _entries.put(intent.id, row);
    held.check(intent.id);
    await _entries.flush();
    held.check(intent.id);
  }, token: token);

  Future<Map<dynamic, dynamic>> readManual(
    String id,
    FinanceEntryWriteToken token,
  ) => _entryWrite(id, (held, owner) async {
    final row = _ownedOrNull(id, owner);
    if (row == null) throw const ManualFinanceConflict();
    ManualFinanceIntent.decode(row, held.scope);
    return Map<dynamic, dynamic>.from(row);
  }, token: token);

  /// The row only if it carries this owner's envelope.
  Map<dynamic, dynamic>? _ownedOrNull(String id, FinanceOwner owner) {
    final row = _entries.get(id);
    return row != null && FinanceOwnerEnvelope.owns(row, owner.ref)
        ? row
        : null;
  }

  Future<void> flushManual(String id, FinanceEntryWriteToken token) =>
      _entryWrite(id, (held, owner) async {
        final row = _ownedOrNull(id, owner);
        if (row == null) throw const ManualFinanceConflict();
        ManualFinanceIntent.decode(row, held.scope);
        held.check(id);
        await _entries.flush();
        held.check(id);
      }, token: token);

  Future<void> acknowledgeManual(
    ManualFinanceIntent intent,
    FinanceEntryWriteToken token,
  ) => _entryWrite(intent.id, (held, owner) async {
    final previous = _ownedOrNull(intent.id, owner);
    if (previous == null) throw const ManualFinanceConflict();
    final existing = ManualFinanceIntent.decode(previous, held.scope);
    if (existing.payload != intent.payload ||
        ManualFinanceIntent.state(previous) != 'pending' ||
        ManualFinanceIntent.rowPayload(previous) != intent.payload) {
      throw const ManualFinanceConflict();
    }
    final row = Map<dynamic, dynamic>.from(previous)
      ..[ManualFinanceIntent.metadataKey] = intent.metadata('complete');
    held.check(intent.id);
    await _entries.put(intent.id, row);
    held.check(intent.id);
    await _entries.flush();
    held.check(intent.id);
  }, token: token);

  /// Only new intent-managed IDs take the conditional path. Ownerless legacy
  /// rows return false and retain their existing write semantics.
  Future<bool> guardManualTransaction(
    FinanceTransaction tx,
    FinanceEntryWriteToken token,
  ) => _entryWrite(tx.id, (held, owner) async {
    if (await _holds(owner.ref)) return false;
    held.check(tx.id);
    final raw = _entries.get(tx.id);
    if (raw == null || !raw.containsKey(ManualFinanceIntent.metadataKey)) {
      return false;
    }
    // Another owner's managed row is never replayed, superseded or reused.
    if (!FinanceOwnerEnvelope.owns(raw, owner.ref)) {
      throw const ManualFinanceConflict();
    }
    final intent = ManualFinanceIntent.decode(raw, held.scope);
    final expected = intent.transaction;
    final state = ManualFinanceIntent.state(raw);
    if (state == 'cancelled') throw const ManualFinanceConflict();
    if (state == 'superseded') {
      held.check(tx.id);
      await _entries.flush();
      held.check(tx.id);
      return false;
    }
    final same =
        tx.deletedAt == null &&
        tx.date == expected.date &&
        tx.type == expected.type &&
        tx.amount == expected.amount &&
        tx.category == expected.category &&
        tx.note == expected.note &&
        tx.createdAt.millisecondsSinceEpoch ~/ 1000 ==
            expected.createdAt.millisecondsSinceEpoch ~/ 1000;
    if (ManualFinanceIntent.rowPayload(raw) != intent.payload ||
        (state == 'pending' && !same)) {
      throw const ManualFinanceConflict();
    }
    if (same) return true;
    // Preserve the old edit API after completion. Invalidate its original
    // replay payload durably BEFORE the existing SQL edit may commit.
    final superseded = Map<dynamic, dynamic>.from(raw)
      ..[ManualFinanceIntent.metadataKey] = intent.metadata('superseded');
    held.check(tx.id);
    await _entries.put(tx.id, superseded);
    held.check(tx.id);
    await _entries.flush();
    held.check(tx.id);
    return false;
  }, token: token);

  /// Called under the SAME ID token before a Drift soft-delete, including when
  /// no Drift row exists yet. Cancellation survives a crash between sinks.
  Future<void> cancelManualBeforeDelete(
    String id,
    FinanceEntryWriteToken token,
  ) => _entryWrite(
    id,
    (held, owner) => _cancelManualLocked(id, held, owner),
    token: token,
  );

  Future<void> _cancelManualLocked(
    String id,
    FinanceEntryWriteToken token,
    FinanceOwner owner,
  ) async {
    if (await _holds(owner.ref)) return;
    token.check(id);
    // Missing, legacy and foreign rows: the same no-op, nothing is touched.
    final previous = _ownedOrNull(id, owner);
    if (previous == null ||
        !previous.containsKey(ManualFinanceIntent.metadataKey)) {
      return;
    }
    final intent = ManualFinanceIntent.decode(previous, token.scope);
    if (ManualFinanceIntent.state(previous) == 'cancelled') {
      token.check(id);
      await _entries.flush();
      token.check(id);
      return;
    }
    final row = Map<dynamic, dynamic>.from(previous)
      ..[ManualFinanceIntent.metadataKey] = intent.metadata('cancelled');
    token.check(id);
    await _entries.put(id, row);
    token.check(id);
    await _entries.flush();
    token.check(id);
  }

  Future<List<ManualFinanceIntent>> pendingManual(
    String scope,
    int expectedRevision,
  ) => _write(() async {
    if (expectedRevision != BackupLifecycle.revision) {
      throw const BackupOperationCancelled();
    }
    final ownerRef = FinanceOwnerRefs.forScope(scope);
    if (await _holds(ownerRef)) return const [];
    final pending = <ManualFinanceIntent>[];
    for (final raw in _entries.values) {
      if (!FinanceOwnerEnvelope.owns(raw, ownerRef)) continue;
      if (!raw.containsKey(ManualFinanceIntent.metadataKey)) continue;
      final metadata = ManualFinanceIntent.envelope(raw);
      if (metadata['scope'] != scope) continue;
      final intent = ManualFinanceIntent.decode(raw, scope);
      if (metadata['state'] != 'pending') continue;
      if (ManualFinanceIntent.rowPayload(raw) != intent.payload) {
        throw const ManualFinanceConflict();
      }
      pending.add(intent);
    }
    return pending;
  });

  /// The day's list as the box has it, for a first picture before
  /// [entriesOn] answers; empty when the entries are known to be records or
  /// nobody asked yet.
  List<DailyFinanceEntry> listEntriesByDate(DateTime date) {
    if (!isReady || _money != null && _held != false) return [];
    final owner = FinanceOwner.tryCapture();
    if (owner == null) return [];
    final ownerRef = owner.ref;
    final bucket = DateTime(date.year, date.month, date.day);
    final results = <DailyFinanceEntry>[];
    for (final key in _entries.keys) {
      final raw = _entries.get(key);
      if (raw == null || !FinanceOwnerEnvelope.owns(raw, ownerRef)) continue;
      try {
        final map = Map<String, dynamic>.from(raw);
        final d = DateTime.parse(map['date'] as String);
        if (d.year == bucket.year &&
            d.month == bucket.month &&
            d.day == bucket.day) {
          results.add(DailyFinanceEntry.fromJson(map));
        }
      } catch (_) {
        debugPrint('FinanceRepo: Skipped corrupt entry');
      }
    }
    return results;
  }

  Future<void> deleteEntry(String id) => _deleteEntry(id, null);

  /// L2-043: [deleteEntry] under an owner captured once by the caller.
  Future<void> deleteEntryAs(String id, FinanceOwner owner) =>
      _deleteEntry(id, owner);

  Future<void> _deleteEntry(
    String id,
    FinanceOwner? owner, {
    bool old = false,
  }) => _entryWrite(id, owner: owner, (token, owner) async {
    if (await _holds(owner.ref) != old) return;
    if (old) await _money!.eraseOldRow(owner.ref, id);
    token.check(id);
    // Missing, legacy and foreign IDs: the same no-op; nothing is deleted.
    // Yarım kalmış bir silme satırı bellekten kaldırmış ama basmamış olabilir.
    if (_ownedOrNull(id, owner) == null) return _entries.flush();
    await _cancelManualLocked(id, token, owner);
    token.check(id);
    owner.check();
    await RecordErasureHook.left('hive/${_entries.name}', id, owner.ref);
    token.check(id);
    owner.check();
    await _entries.delete(id);
    // L2-021: silinen satır, silme niyetinden önce kalıcı olmalı.
    await _entries.flush();
  });

  /// Takes what the entry [id] of a handed-over owner left in the old stores.
  /// Only for an erasure for good; for every other owner nothing happens.
  Future<void> eraseOldEntry(String id) => _deleteEntry(id, null, old: true);

  // ── PORTFOLIO ASSETS ───────────────────────────────────────────

  List<PortfolioAsset> listAssets() {
    if (!isReady) return [];
    final owner = FinanceOwner.tryCapture();
    if (owner == null) return [];
    final ownerRef = owner.ref;
    final results = <PortfolioAsset>[];
    for (final key in _assets.keys) {
      final raw = _assets.get(key);
      if (raw == null || !FinanceOwnerEnvelope.owns(raw, ownerRef)) continue;
      try {
        results.add(PortfolioAsset.fromJson(Map<String, dynamic>.from(raw)));
      } catch (_) {
        debugPrint('FinanceRepo: Skipped corrupt asset');
      }
    }
    return results;
  }

  Future<PortfolioAsset> saveAsset(PortfolioAsset asset) {
    final FinanceOwner owner;
    try {
      owner = _owner();
    } catch (error, stack) {
      return Future<PortfolioAsset>.error(error, stack);
    }
    return _write(() async {
      final previous = _assets.get(asset.id);
      if (previous != null && !FinanceOwnerEnvelope.owns(previous, owner.ref)) {
        throw const FinanceOwnerMutationDenied();
      }
      await _assets.put(
        asset.id,
        FinanceOwnerEnvelope.stamp(asset.toJson(), owner.ref),
      );
      return asset;
    }, owner: owner);
  }

  Future<void> increaseAssetValue(String assetId, double amount) {
    final FinanceOwner owner;
    try {
      owner = _owner();
    } catch (error, stack) {
      return Future<void>.error(error, stack);
    }
    return _write(() async {
      final raw = _assets.get(assetId);
      // Missing, legacy and foreign assets: the same no-op.
      if (raw == null || !FinanceOwnerEnvelope.owns(raw, owner.ref)) return;
      final asset = PortfolioAsset.fromJson(Map<String, dynamic>.from(raw));
      final updated = asset.copyWith(
        currentValue: asset.currentValue + amount,
        lastUpdated: DateTime.now(),
      );
      await _assets.put(
        assetId,
        FinanceOwnerEnvelope.stamp(updated.toJson(), owner.ref),
      );
      debugPrint('FinanceRepo: Updated asset value');
    }, owner: owner);
  }

  double totalPortfolioValue() {
    final assets = listAssets();
    double total = 0;
    for (final a in assets) {
      total += a.currentValue;
    }
    return total;
  }

  // ── PORTFOLIO SNAPSHOTS ────────────────────────────────────────

  /// Owner-qualified physical key; legacy day-only keys never match it, so
  /// a same-day snapshot of another owner or of the archive is never read.
  static String _snapshotKey(String ownerRef, DateTime date) =>
      FinanceOwnerEnvelope.qualifiedKey(
        ownerRef,
        DateTime(date.year, date.month, date.day).toIso8601String(),
      );

  PortfolioSnapshot? getSnapshot(DateTime date) {
    if (!isReady) return null;
    final owner = FinanceOwner.tryCapture();
    if (owner == null) return null;
    final raw = _snapshots.get(_snapshotKey(owner.ref, date));
    if (raw == null || !FinanceOwnerEnvelope.owns(raw, owner.ref)) return null;
    return PortfolioSnapshot.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> saveSnapshot(PortfolioSnapshot snapshot) {
    final FinanceOwner owner;
    try {
      owner = _owner();
    } catch (error, stack) {
      return Future<void>.error(error, stack);
    }
    return _write(() async {
      await _snapshots.put(
        _snapshotKey(owner.ref, snapshot.date),
        FinanceOwnerEnvelope.stamp(snapshot.toJson(), owner.ref),
      );
    }, owner: owner);
  }

  /// Ensures yesterday's snapshot exists for daily gain computation.
  Future<void> ensureYesterdaySnapshot() {
    final FinanceOwner owner;
    try {
      owner = _owner();
    } catch (error, stack) {
      return Future<void>.error(error, stack);
    }
    return _write(() async {
      _lifetime.checkCurrent();
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final existing = getSnapshot(yesterday);
      if (existing != null) return;
      final total = totalPortfolioValue();
      owner.check();
      await _snapshots.put(
        _snapshotKey(owner.ref, yesterday),
        FinanceOwnerEnvelope.stamp(
          PortfolioSnapshot(date: yesterday, totalValue: total).toJson(),
          owner.ref,
        ),
      );
      debugPrint('FinanceRepo: Created yesterday snapshot');
    }, owner: owner);
  }
}
