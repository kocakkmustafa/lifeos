import 'package:flutter/foundation.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/data/models/education_tracker_model.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/owned_view.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

/// CRUD for education trackers. Uses Hive box education_trackers.
class EducationTrackerRepository {
  final _lifetime = PrivateDataLifetime();
  static const String boxName = OwnedRecordStores.educationTrackersBox;

  /// The records of the account this repository was made for.
  final _view = OwnedRecordStores.educationTrackers.view(
    ScopeService.currentScope(),
  );

  Future<OwnedView<Map>> ensureBoxOpen() => _lifetime.run(_ensureBoxOpen);

  Future<OwnedView<Map>> _ensureBoxOpen() async {
    _lifetime.checkCurrent();
    await _view.open();
    _lifetime.checkCurrent();
    return _view;
  }

  bool get isReady => _lifetime.isCurrent && _view.isOpen;

  OwnedView<Map> get _box {
    _lifetime.checkCurrent();
    return _view;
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
