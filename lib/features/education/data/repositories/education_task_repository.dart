import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/models/education/education_task_item.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

/// Offline-first repository for EducationTaskItem records.
/// Stores tasks as JSON maps in a dedicated Hive box.
class EducationTaskRepository {
  final _lifetime = PrivateDataLifetime();
  static const String boxName = 'education_tasks';

  Box<Map>? _boxCache;

  /// [clock] is accepted for DI parity with other repositories; it is not
  /// currently used since mock seeding was removed.
  EducationTaskRepository(Clock clock);

  Box<Map> get _box {
    _lifetime.checkCurrent();
    if (_boxCache != null && _boxCache!.isOpen) return _boxCache!;
    if (Hive.isBoxOpen(boxName)) {
      _boxCache = Hive.box<Map>(boxName);
      return _boxCache!;
    }
    throw HiveError('Box $boxName not open. Call ensureBoxOpen() first.');
  }

  Future<Box<Map>> ensureBoxOpen() => _lifetime.run(_ensureBoxOpen);

  Future<Box<Map>> _ensureBoxOpen() async {
    _lifetime.checkCurrent();
    if (_boxCache != null && _boxCache!.isOpen) return _boxCache!;
    if (Hive.isBoxOpen(boxName)) {
      _boxCache = Hive.box<Map>(boxName);
    } else {
      _boxCache = await EncryptedBoxOpener.open<Map>(boxName);
      debugPrint('EducationTaskRepo: Opened box $boxName on demand');
    }
    return _boxCache!;
  }

  bool get isReady {
    if (!_lifetime.isCurrent) return false;
    if (_boxCache != null && _boxCache!.isOpen) return true;
    return Hive.isBoxOpen(boxName);
  }

  // ── CREATE ─────────────────────────────────────────────────────

  Future<EducationTaskItem> addTask(EducationTaskItem task) =>
      _lifetime.run(() async {
        final box = await _ensureBoxOpen();
        _lifetime.checkCurrent();
        await box.put(task.id, task.toJson());
        debugPrint('EducationTaskRepo: Added task');
        return task;
      });

  // ── READ ───────────────────────────────────────────────────────

  List<EducationTaskItem> listAllTasks() {
    if (!isReady) return [];
    final results = <EducationTaskItem>[];
    for (final key in _box.keys) {
      final raw = _box.get(key);
      if (raw == null) continue;
      try {
        results.add(EducationTaskItem.fromJson(Map<String, dynamic>.from(raw)));
      } catch (_) {
        debugPrint('EducationTaskRepo: Skipped corrupt task');
      }
    }
    return results;
  }

  /// Tasks due today or earlier (overdue) + recurring tasks.
  List<EducationTaskItem> listTasksDueOn(DateTime date) {
    final all = listAllTasks();
    return all.where((t) => t.isDueOnOrBefore(date) || t.isRecurring).toList();
  }

  EducationTaskItem? getTask(String id) {
    if (!isReady) return null;
    final raw = _box.get(id);
    if (raw == null) return null;
    return EducationTaskItem.fromJson(Map<String, dynamic>.from(raw));
  }

  // ── UPDATE ─────────────────────────────────────────────────────

  Future<EducationTaskItem> updateTask(EducationTaskItem task) =>
      _lifetime.run(() async {
        final box = await _ensureBoxOpen();
        _lifetime.checkCurrent();
        await box.put(task.id, task.toJson());
        debugPrint('EducationTaskRepo: Updated task');
        return task;
      });

  // ── DELETE ─────────────────────────────────────────────────────

  Future<void> deleteTask(String id) => _lifetime.run(() async {
    final box = await _ensureBoxOpen();
    _lifetime.checkCurrent();
    await box.delete(id);
    debugPrint('EducationTaskRepo: Deleted task');
  });
}
