import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:uuid/uuid.dart';

/// L2-044: the gate refused a health entry write (another owner, a missing
/// entry, a failed step); nothing of it was stored.
final class HealthEntryWriteRefused implements Exception {
  const HealthEntryWriteRefused(this.result);
  final WriteResult result;
  @override
  String toString() => 'Health entry not stored (${result.error})';
}

/// Offline-first repository for DailyEntry records.
/// Stores entries as JSON maps in a dedicated Hive box.
/// Supports multiple entries per day per trackerType and safe aggregation.
class DailyEntryRepository {
  DailyEntryRepository({HealthEntryWrites? writes})
    : _writes = writes ?? HealthEntryWrites();

  /// L2-044: with a bound gate every add, change and delete is ONE journaled
  /// write ([HealthEntryWrites]); without one (tests, very early start) the
  /// box is written the old way.
  final HealthEntryWrites _writes;
  static const _uuid = Uuid();
  final _lifetime = PrivateDataLifetime();
  static const String boxName = 'health_daily_entries';

  /// LIFE-246: kayıtlar `<scope>::<id>` anahtarıyla, yalnız geçerli hesapta.
  String get _scope => ScopeService.currentScope();

  Box<Map>? _boxCache;

  /// Safe box accessor — opens the box if it isn't already open.
  Box<Map> get _box {
    _lifetime.checkCurrent();
    if (_boxCache != null && _boxCache!.isOpen) return _boxCache!;
    if (Hive.isBoxOpen(boxName)) {
      _boxCache = Hive.box<Map>(boxName);
      return _boxCache!;
    }
    // Box not open yet — this happens when the app hot-reloaded
    // without a full restart. Return a fallback that will be populated
    // once ensureBoxOpen() completes.
    throw HiveError('Box $boxName not open. Call ensureBoxOpen() first.');
  }

  /// Call this once before first use if the box might not be open.
  Future<Box<Map>> ensureBoxOpen() => _lifetime.run(_ensureBoxOpen);

  Future<Box<Map>> _ensureBoxOpen() async {
    if (_boxCache != null && _boxCache!.isOpen) return _boxCache!;
    if (Hive.isBoxOpen(boxName)) {
      _boxCache = Hive.box<Map>(boxName);
    } else {
      _boxCache = await EncryptedBoxOpener.open<Map>(boxName);
      debugPrint('DailyEntryRepo: Opened box $boxName on demand');
    }
    return _boxCache!;
  }

  /// Whether the box is ready for synchronous access.
  bool get isReady {
    if (!_lifetime.isCurrent) return false;
    if (_boxCache != null && _boxCache!.isOpen) return true;
    return Hive.isBoxOpen(boxName);
  }

  // ── CREATE ─────────────────────────────────────────────────────

  // LIFE-246: yazma/güncelleme/silmede hesap kapsamı çağrı anında, kutu
  // açılışı BEKLENMEDEN yakalanır. `_lifetime` yalnız silme (wipe) için
  // denetler; hesap değişimi işlemi ancak SONUNDA iptal sayar, yani kapsam
  // beklemeden sonra okunursa kayıt yeni hesabın anahtarına düşerdi.
  Future<DailyEntry> addEntry(DailyEntry entry) {
    final scope = _scope;
    return HealthValueConsent.guard(
      () => _lifetime.run(() async {
        final box = await _ensureBoxOpen();
        _lifetime.checkCurrent();
        if (await _gate(scope, WriteOp.create, entry.id, entry.toJson())) {
          return entry;
        }
        await box.put(HealthEntryStore.key(scope, entry.id), entry.toJson());
        debugPrint('DailyEntryRepo: Added entry');
        return entry;
      }),
      scope,
    );
  }

  // ── READ ───────────────────────────────────────────────────────

  /// All entries for a date in a module.
  List<DailyEntry> listEntriesByDate(
    DateTime date, {
    String module = 'health',
  }) {
    if (!isReady) return [];
    final box = _box;
    final bucket = DateTime(date.year, date.month, date.day);
    final results = <DailyEntry>[];
    for (final key in HealthEntryStore.keysOf(box, _scope)) {
      final raw = box.get(key);
      if (raw == null) continue;
      try {
        final map = Map<String, dynamic>.from(raw);
        final entryDate = DateTime.parse(map['date'] as String);
        if (entryDate.year == bucket.year &&
            entryDate.month == bucket.month &&
            entryDate.day == bucket.day &&
            map['module'] == module) {
          results.add(DailyEntry.fromJson(map));
        }
      } catch (_) {
        debugPrint('DailyEntryRepo: Skipped corrupt entry');
      }
    }
    return results;
  }

  /// All entries for a date + specific trackerType.
  List<DailyEntry> listEntriesByDateAndType(DateTime date, String trackerType) {
    if (!isReady) return [];
    final box = _box;
    final bucket = DateTime(date.year, date.month, date.day);
    final results = <DailyEntry>[];
    for (final key in HealthEntryStore.keysOf(box, _scope)) {
      final raw = box.get(key);
      if (raw == null) continue;
      try {
        final map = Map<String, dynamic>.from(raw);
        final entryDate = DateTime.parse(map['date'] as String);
        if (entryDate.year == bucket.year &&
            entryDate.month == bucket.month &&
            entryDate.day == bucket.day &&
            map['trackerType'] == trackerType) {
          results.add(DailyEntry.fromJson(map));
        }
      } catch (_) {
        debugPrint('DailyEntryRepo: Skipped corrupt entry');
      }
    }
    return results;
  }

  /// Sum values for a date + trackerType. Optionally exclude a source.
  double sumByDateAndType(
    DateTime date,
    String trackerType, {
    String? excludeSource,
  }) {
    final entries = listEntriesByDateAndType(date, trackerType);
    double total = 0;
    for (final entry in entries) {
      if (excludeSource != null && entry.source == excludeSource) continue;
      total += entry.value;
    }
    return total;
  }

  /// Count entries for a date + trackerType.
  int countByDateAndType(DateTime date, String trackerType) {
    return listEntriesByDateAndType(date, trackerType).length;
  }

  /// Most recent entry for a date + trackerType (for undo / latest).
  DailyEntry? getLastEntry(DateTime date, String trackerType) {
    final entries = listEntriesByDateAndType(date, trackerType);
    if (entries.isEmpty) return null;
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries.first;
  }

  /// Entries for a date range (for trend charts).
  List<DailyEntry> listEntriesByDateRange(
    DateTime start,
    DateTime end,
    String trackerType,
  ) {
    if (!isReady) return [];
    final box = _box;
    final startBucket = DateTime(start.year, start.month, start.day);
    final endBucket = DateTime(
      end.year,
      end.month,
      end.day,
    ).add(const Duration(days: 1));
    final results = <DailyEntry>[];
    for (final key in HealthEntryStore.keysOf(box, _scope)) {
      final raw = box.get(key);
      if (raw == null) continue;
      try {
        final map = Map<String, dynamic>.from(raw);
        if (map['trackerType'] != trackerType) continue;
        final entryDate = DateTime.parse(map['date'] as String);
        if (!entryDate.isBefore(startBucket) && entryDate.isBefore(endBucket)) {
          results.add(DailyEntry.fromJson(map));
        }
      } catch (_) {
        debugPrint('DailyEntryRepo: Skipped corrupt entry');
      }
    }
    return results;
  }

  // ── UPDATE ─────────────────────────────────────────────────────

  Future<DailyEntry> updateEntry(
    String id, {
    double? value,
    Map<String, dynamic>? meta,
  }) {
    final scope = _scope;
    return HealthValueConsent.guard(
      () => _lifetime.run(() async {
        final box = await _ensureBoxOpen();
        _lifetime.checkCurrent();
        final raw = box.get(HealthEntryStore.key(scope, id));
        if (raw == null) throw Exception('Entry not found: $id');
        final entry = DailyEntry.fromJson(Map<String, dynamic>.from(raw));
        final updated = entry.copyWith(value: value, meta: meta);
        if (await _gate(scope, WriteOp.update, id, updated.toJson())) {
          return updated;
        }
        await box.put(HealthEntryStore.key(scope, id), updated.toJson());
        debugPrint('DailyEntryRepo: Updated entry');
        return updated;
      }),
      scope,
    );
  }

  // ── DELETE ─────────────────────────────────────────────────────

  Future<void> deleteEntry(String id) {
    final scope = _scope;
    return _lifetime.run(() async {
      final box = await _ensureBoxOpen();
      _lifetime.checkCurrent();
      if (await _gate(scope, WriteOp.delete, id, null)) return;
      await box.delete(HealthEntryStore.key(scope, id));
      debugPrint('DailyEntryRepo: Deleted entry');
    });
  }

  /// One journaled write of [scope]'s entry [id]: true when the gate stored
  /// it (or the same write was stored before); false when no gate is bound
  /// (the caller writes the old way); a refusal throws, nothing stored.
  Future<bool> _gate(
    String scope,
    WriteOp op,
    String id,
    Map<String, dynamic>? entry,
  ) async {
    final r = await _writes.write(
      HealthEntryWrite(
        ownerRef: ownerRefForScope(scope),
        idempotencyKey: 'health-entry-${_uuid.v4()}',
        op: op,
        recordId: id,
        source: WriteSource.ui,
        occurredAt: DateTime.now(),
        entry: entry,
      ),
    );
    if (r.ok) return true;
    if (r.error == kHealthEntryNoGate) return false;
    throw HealthEntryWriteRefused(r);
  }
}
