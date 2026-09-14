import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/features/lifecenter/data/models/lifecenter_models.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

/// Offline-first repository for LifeCenter entries and alignment snapshots.
class LifeCenterRepository {
  final _lifetime = PrivateDataLifetime();
  static const String entriesBoxName = 'lifecenter_entries';
  static const String snapshotsBoxName = 'lifecenter_alignment_snapshots';

  Box<Map>? _entriesBox;
  Box<Map>? _snapshotsBox;

  Future<void> ensureBoxOpen() => _lifetime.run(_ensureBoxOpen);

  Future<void> _ensureBoxOpen() async {
    _lifetime.checkCurrent();
    _entriesBox ??= Hive.isBoxOpen(entriesBoxName)
        ? Hive.box<Map>(entriesBoxName)
        : await EncryptedBoxOpener.open<Map>(entriesBoxName);
    _lifetime.checkCurrent();
    _snapshotsBox ??= Hive.isBoxOpen(snapshotsBoxName)
        ? Hive.box<Map>(snapshotsBoxName)
        : await EncryptedBoxOpener.open<Map>(snapshotsBoxName);
  }

  bool get isReady =>
      _lifetime.isCurrent &&
      (_entriesBox?.isOpen ?? false) &&
      (_snapshotsBox?.isOpen ?? false);

  Box<Map> get _entries {
    _lifetime.checkCurrent();
    if (_entriesBox == null) {
      throw StateError(
        'LifeCenterRepository: _entriesBox is null. '
        'Call ensureBoxOpen() before accessing entries.',
      );
    }
    return _entriesBox!;
  }

  Box<Map> get _snapshots {
    _lifetime.checkCurrent();
    if (_snapshotsBox == null) {
      throw StateError(
        'LifeCenterRepository: _snapshotsBox is null. '
        'Call ensureBoxOpen() before accessing snapshots.',
      );
    }
    return _snapshotsBox!;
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
    for (final key in _entries.keys) {
      final raw = _entries.get(key);
      if (raw == null) continue;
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
