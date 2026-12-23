import 'package:flutter/foundation.dart';
import 'package:lifeos/features/lifecenter/data/models/lifecenter_models.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/owned_view.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

/// Offline-first repository for LifeCenter entries and alignment snapshots.
class LifeCenterRepository {
  final _lifetime = PrivateDataLifetime();
  static const String entriesBoxName = OwnedRecordStores.lifeCenterEntriesBox;
  static const String snapshotsBoxName =
      OwnedRecordStores.alignmentSnapshotsBox;

  /// The records of the account this repository was made for.
  final OwnedView<Map> _entriesView;
  final OwnedView<Map> _snapshotsView;

  LifeCenterRepository._(String scope)
    : _entriesView = OwnedRecordStores.lifeCenterEntries.view(scope),
      _snapshotsView = OwnedRecordStores.alignmentSnapshots.view(scope);

  LifeCenterRepository() : this._(ScopeService.currentScope());

  Future<void> ensureBoxOpen() => _lifetime.run(_ensureBoxOpen);

  Future<void> _ensureBoxOpen() async {
    for (final box in [_entriesView, _snapshotsView]) {
      _lifetime.checkCurrent();
      await box.open();
    }
  }

  bool get isReady =>
      _lifetime.isCurrent && _entriesView.isOpen && _snapshotsView.isOpen;

  OwnedView<Map> get _entries {
    _lifetime.checkCurrent();
    return _entriesView;
  }

  OwnedView<Map> get _snapshots {
    _lifetime.checkCurrent();
    return _snapshotsView;
  }

  // ── ENTRIES ────────────────────────────────────────────────────

  Future<LifeCenterEntry> addEntry(LifeCenterEntry entry) =>
      _lifetime.run(() async {
        await _ensureBoxOpen();
        await _entries.put(entry.id, entry.toJson());
        debugPrint('LifeCenterRepo: Added entry');
        return entry;
      });

  List<LifeCenterEntry> listEntriesByDate(DateTime date) {
    if (!isReady) return [];
    final bucket = DateTime(date.year, date.month, date.day);
    final results = <LifeCenterEntry>[];
    for (final raw in _entries.values) {
      try {
        final map = Map<String, dynamic>.from(raw);
        final d = DateTime.parse(map['date'] as String);
        if (d.year == bucket.year &&
            d.month == bucket.month &&
            d.day == bucket.day) {
          results.add(LifeCenterEntry.fromJson(map));
        }
      } catch (_) {
        debugPrint('LifeCenterRepo: Skipped corrupt entry');
      }
    }
    results.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return results;
  }

  Future<void> deleteEntry(String id) => _lifetime.run(() async {
    await _ensureBoxOpen();
    await _entries.delete(id);
  });

  // ── ALIGNMENT SNAPSHOTS ────────────────────────────────────────

  String _snapshotKey(DateTime date) =>
      DateTime(date.year, date.month, date.day).toIso8601String();

  DailyAlignmentSnapshot? getSnapshot(DateTime date) {
    if (!isReady) return null;
    final raw = _snapshots.get(_snapshotKey(date));
    if (raw == null) return null;
    return DailyAlignmentSnapshot.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> saveSnapshot(DailyAlignmentSnapshot snapshot) =>
      _lifetime.run(() async {
        await _ensureBoxOpen();
        await _snapshots.put(_snapshotKey(snapshot.date), snapshot.toJson());
      });
}
