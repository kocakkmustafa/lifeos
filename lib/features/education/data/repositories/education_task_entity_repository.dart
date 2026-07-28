import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/features/education/domain/entities/education_task_entity.dart';
import 'package:lifeos/features/education/data/models/education_task_entity_model.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';

/// CRUD for dashboard assignments/tasks (EducationTaskEntity).
/// Uses Hive box education_task_entities.
class EducationTaskEntityRepository {
  static const String boxName = 'education_task_entities';
  Box<Map>? _boxCache;

  Future<Box<Map>> ensureBoxOpen() async {
    if (_boxCache != null && _boxCache!.isOpen) return _boxCache!;
    if (Hive.isBoxOpen(boxName)) {
      _boxCache = Hive.box<Map>(boxName);
    } else {
      _boxCache = await EncryptedBoxOpener.open<Map>(boxName);
    }
    return _boxCache!;
  }

  bool get isReady =>
      (_boxCache != null && _boxCache!.isOpen) || Hive.isBoxOpen(boxName);

  Box<Map> get _box {
    if (_boxCache != null && _boxCache!.isOpen) return _boxCache!;
    if (Hive.isBoxOpen(boxName)) return Hive.box<Map>(boxName);
    throw HiveError('Box $boxName not open. Call ensureBoxOpen() first.');
  }

  Future<EducationTaskEntity> add(EducationTaskEntity task) async {
    final box = await ensureBoxOpen();
    await box.put(task.id, taskEntityToJson(task));
    return task;
  }

  Future<EducationTaskEntity> update(EducationTaskEntity task) async {
    final box = await ensureBoxOpen();
    await box.put(task.id, taskEntityToJson(task));
    return task;
  }

  Future<void> delete(String id) async {
    final box = await ensureBoxOpen();
    await box.delete(id);
  }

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
