import 'package:flutter/foundation.dart';
import 'package:lifeos/features/education/domain/entities/education_task_entity.dart';
import 'package:lifeos/features/education/data/models/education_task_entity_model.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/owned_view.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

/// CRUD for dashboard assignments/tasks (EducationTaskEntity).
/// Uses Hive box education_task_entities.
class EducationTaskEntityRepository {
  final _lifetime = PrivateDataLifetime();
  static const String boxName = OwnedRecordStores.educationAssignmentsBox;

  /// The records of the account this repository was made for.
  final _view = OwnedRecordStores.educationAssignments.view(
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

  Future<EducationTaskEntity> add(EducationTaskEntity task) =>
      _lifetime.run(() async {
        final box = await _ensureBoxOpen();
        await box.put(task.id, taskEntityToJson(task));
        return task;
      });

  Future<EducationTaskEntity> update(EducationTaskEntity task) =>
      _lifetime.run(() async {
        final box = await _ensureBoxOpen();
        await box.put(task.id, taskEntityToJson(task));
        return task;
      });

  Future<void> delete(String id) => _lifetime.run(() async {
    final box = await _ensureBoxOpen();
    await box.delete(id);
  });

  List<EducationTaskEntity> listAll() {
    if (!isReady) return [];
    final list = <EducationTaskEntity>[];
    for (final key in _box.keys) {
      final raw = _box.get(key);
      if (raw == null) continue;
      try {
        list.add(taskEntityFromJson(Map<String, dynamic>.from(raw)));
      } catch (e) {
        debugPrint('EducationTaskEntityRepo: corrupt $key: $e');
      }
    }
    return list;
  }

  List<EducationTaskEntity> listIncomplete() =>
      listAll().where((t) => t.status != EducationTaskStatus.done).toList();

  EducationTaskEntity? get(String id) {
    if (!isReady) return null;
    final raw = _box.get(id);
    if (raw == null) return null;
    try {
      return taskEntityFromJson(Map<String, dynamic>.from(raw));
    } catch (_) {
      return null;
    }
  }
}
