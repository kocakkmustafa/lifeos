import 'package:flutter/foundation.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/models/education/education_task_item.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/owned_view.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

/// Offline-first repository for EducationTaskItem records.
/// Stores tasks as JSON maps in a dedicated Hive box.
class EducationTaskRepository {
  final _lifetime = PrivateDataLifetime();
  static const String boxName = OwnedRecordStores.educationTasksBox;

  /// The records of the account this repository was made for.
  final _view = OwnedRecordStores.educationTasks.view(
    ScopeService.currentScope(),
  );

  /// [clock] is accepted for DI parity with other repositories; it is not
  /// currently used since mock seeding was removed.
  EducationTaskRepository(Clock clock);

  OwnedView<Map> get _box {
    _lifetime.checkCurrent();
    return _view;
  }

  Future<OwnedView<Map>> ensureBoxOpen() => _lifetime.run(_ensureBoxOpen);

  Future<OwnedView<Map>> _ensureBoxOpen() async {
    _lifetime.checkCurrent();
    await _view.open();
    _lifetime.checkCurrent();
    return _view;
  }

  bool get isReady => _lifetime.isCurrent && _view.isOpen;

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
