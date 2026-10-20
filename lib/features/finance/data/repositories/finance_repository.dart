import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:flutter/foundation.dart';
import 'package:lifeos/core/storage/finance_entry_write_lock.dart';
import 'package:lifeos/features/finance/domain/manual_finance_intent.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// Offline-first repository for Finance data.
/// Three Hive boxes: entries, portfolio assets, portfolio snapshots.
class FinanceRepository {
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
  Future<T> _write<T>(Future<T> Function() action) => _lifetime.run(() async {
    final revision = BackupLifecycle.revision;
    await _ensureBoxOpen();
    if (BackupLifecycle.isWiping || revision != BackupLifecycle.revision) {
      throw const BackupOperationCancelled();
    }
    return await action();
  });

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
  }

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
    Future<T> Function(FinanceEntryWriteToken token) action, {
    FinanceEntryWriteToken? token,
  }) {
    if (token == null) {
      return FinanceEntryWriteLock.run(
        id,
        (held) => _entryWrite(id, action, token: held),
      );
    }
    final held = token;
    held.check(id);
    return _write(() async {
      held.check(id);
      return action(held);
    });
  }

  Future<DailyFinanceEntry> addEntry(DailyFinanceEntry entry) =>
      _entryWrite(entry.id, (token) async {
        final previous = _entries.get(entry.id);
        final row = entry.toJson();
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
  ) => _entryWrite(intent.id, (held) async {
        intent.checkCurrent();
        final previous = _entries.get(intent.id);
        if (previous != null) {
          final existing = ManualFinanceIntent.decode(previous, held.scope);
          if (existing.payload != intent.payload ||
              const {'cancelled', 'superseded'}.contains(
                  ManualFinanceIntent.state(previous)) ||
              ManualFinanceIntent.rowPayload(previous) != intent.payload) {
            throw const ManualFinanceConflict();
          }
          return;
        }
        final row = intent.entry.toJson()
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
  ) => _entryWrite(id, (held) async {
        final row = _entries.get(id);
        if (row == null) throw const ManualFinanceConflict();
        ManualFinanceIntent.decode(row, held.scope);
        return Map<dynamic, dynamic>.from(row);
      }, token: token);

  Future<void> flushManual(String id, FinanceEntryWriteToken token) =>
      _entryWrite(id, (held) async {
        final row = _entries.get(id);
        if (row == null) throw const ManualFinanceConflict();
        ManualFinanceIntent.decode(row, held.scope);
        held.check(id);
        await _entries.flush();
        held.check(id);
      }, token: token);

  Future<void> acknowledgeManual(
    ManualFinanceIntent intent,
    FinanceEntryWriteToken token,
  ) => _entryWrite(intent.id, (held) async {
        final previous = _entries.get(intent.id);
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
  ) => _entryWrite(tx.id, (held) async {
        final raw = _entries.get(tx.id);
        if (raw == null || !raw.containsKey(ManualFinanceIntent.metadataKey)) {
          return false;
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
        final same = tx.deletedAt == null &&
            tx.date == expected.date && tx.type == expected.type &&
            tx.amount == expected.amount && tx.category == expected.category &&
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
  ) => _entryWrite(id, (held) => _cancelManualLocked(id, held), token: token);

  Future<void> _cancelManualLocked(
    String id,
    FinanceEntryWriteToken token,
  ) async {
    final previous = _entries.get(id);
    if (previous == null ||
        !previous.containsKey(ManualFinanceIntent.metadataKey)) return;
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
        final pending = <ManualFinanceIntent>[];
        for (final raw in _entries.values) {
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

  List<DailyFinanceEntry> listEntriesByDate(DateTime date) {
    if (!isReady) return [];
    final bucket = DateTime(date.year, date.month, date.day);
    final results = <DailyFinanceEntry>[];
    for (final key in _entries.keys) {
      final raw = _entries.get(key);
      if (raw == null) continue;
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

  Future<void> deleteEntry(String id) => _entryWrite(id, (token) async {
    await _cancelManualLocked(id, token);
    token.check(id);
    await _entries.delete(id);
  });

  // ── PORTFOLIO ASSETS ───────────────────────────────────────────

  List<PortfolioAsset> listAssets() {
    if (!isReady) return [];
    final results = <PortfolioAsset>[];
    for (final key in _assets.keys) {
      final raw = _assets.get(key);
      if (raw == null) continue;
      try {
        results.add(PortfolioAsset.fromJson(Map<String, dynamic>.from(raw)));
      } catch (_) {
        debugPrint('FinanceRepo: Skipped corrupt asset');
      }
    }
    return results;
  }

  Future<PortfolioAsset> saveAsset(PortfolioAsset asset) => _write(() async {
    await _assets.put(asset.id, asset.toJson());
    return asset;
  });

  Future<void> increaseAssetValue(String assetId, double amount) =>
      _write(() async {
        final raw = _assets.get(assetId);
        if (raw == null) return;
        final asset = PortfolioAsset.fromJson(Map<String, dynamic>.from(raw));
        final updated = asset.copyWith(
          currentValue: asset.currentValue + amount,
          lastUpdated: DateTime.now(),
        );
        await _assets.put(assetId, updated.toJson());
        debugPrint('FinanceRepo: Updated asset value');
      });

  double totalPortfolioValue() {
    final assets = listAssets();
    double total = 0;
    for (final a in assets) {
      total += a.currentValue;
    }
    return total;
  }

  // ── PORTFOLIO SNAPSHOTS ────────────────────────────────────────

  String _snapshotKey(DateTime date) =>
      DateTime(date.year, date.month, date.day).toIso8601String();

  PortfolioSnapshot? getSnapshot(DateTime date) {
    if (!isReady) return null;
    final raw = _snapshots.get(_snapshotKey(date));
    if (raw == null) return null;
    return PortfolioSnapshot.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> saveSnapshot(PortfolioSnapshot snapshot) => _write(() async {
    await _snapshots.put(_snapshotKey(snapshot.date), snapshot.toJson());
  });

  /// Ensures yesterday's snapshot exists for daily gain computation.
  Future<void> ensureYesterdaySnapshot() => _write(() async {
    _lifetime.checkCurrent();
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final existing = getSnapshot(yesterday);
    if (existing != null) return;
    final total = totalPortfolioValue();
    await _snapshots.put(
      _snapshotKey(yesterday),
      PortfolioSnapshot(date: yesterday, totalValue: total).toJson(),
    );
    debugPrint('FinanceRepo: Created yesterday snapshot');
  });
}
