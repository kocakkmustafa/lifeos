import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/data/models/education_tracker_model.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

/// CRUD for education trackers. Uses Hive box education_trackers.
class EducationTrackerRepository {
  final _lifetime = PrivateDataLifetime();
  static const String boxName = 'education_trackers';
  Box<Map>? _boxCache;

  Future<Box<Map>> ensureBoxOpen() => _lifetime.run(_ensureBoxOpen);

  Future<Box<Map>> _ensureBoxOpen() async {
    _lifetime.checkCurrent();
    if (_boxCache != null && _boxCache!.isOpen) return _boxCache!;
    if (Hive.isBoxOpen(boxName)) {
      _boxCache = Hive.box<Map>(boxName);
    } else {
      _boxCache = await EncryptedBoxOpener.open<Map>(boxName);
      _lifetime.checkCurrent();
    }
    return _boxCache!;
  }

  bool get isReady =>
      _lifetime.isCurrent &&
      ((_boxCache != null && _boxCache!.isOpen) || Hive.isBoxOpen(boxName));

  Box<Map> get _box {
    _lifetime.checkCurrent();
    if (_boxCache != null && _boxCache!.isOpen) return _boxCache!;
    if (Hive.isBoxOpen(boxName)) return Hive.box<Map>(boxName);
    throw HiveError('Box $boxName not open. Call ensureBoxOpen() first.');
  }

  Future<EducationTracker> add(EducationTracker tracker) =>
      _lifetime.run(() async {
        final box = await _ensureBoxOpen();
        await box.put(tracker.id, trackerToJson(tracker));
        return tracker;
      });

  Future<EducationTracker> update(EducationTracker tracker) =>
      _lifetime.run(() async {
        final box = await _ensureBoxOpen();
        await box.put(tracker.id, trackerToJson(tracker));
        return tracker;
      });

  Future<void> delete(String id) => _lifetime.run(() async {
    final box = await _ensureBoxOpen();
    await box.delete(id);
  });

  List<EducationTracker> listAll() {
    if (!isReady) return [];
    final list = <EducationTracker>[];
    for (final key in _box.keys) {
      final raw = _box.get(key);
      if (raw == null) continue;
      try {
        list.add(trackerFromJson(Map<String, dynamic>.from(raw)));
      } catch (e) {
        debugPrint('EducationTrackerRepo: corrupt $key: $e');
      }
    }
    return list;
  }

  List<EducationTracker> listActive() =>
      listAll().where((t) => t.isActive && t.archivedAt == null).toList();

  Future<void> archive(String id) async {
    final t = get(id);
    if (t == null) return;
    await update(t.copyWith(archivedAt: DateTime.now()));
  }

  Future<void> activate(String id) async {
    final t = get(id);
    if (t == null) return;
    await update(t.copyWith(archivedAt: null));
  }

  EducationTracker? get(String id) {
    if (!isReady) return null;
    final raw = _box.get(id);
    if (raw == null) return null;
    try {
      return trackerFromJson(Map<String, dynamic>.from(raw));
    } catch (e) {
      return null;
    }
  }
}
