import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/models/education/education_task_item.dart';

/// Offline-first repository for EducationTaskItem records.
/// Stores tasks as JSON maps in a dedicated Hive box.
class EducationTaskRepository {
  static const String boxName = 'education_tasks';
  final Clock _clock;

  Box<Map>? _boxCache;

  EducationTaskRepository(this._clock);

  Box<Map> get _box {
    if (_boxCache != null && _boxCache!.isOpen) return _boxCache!;
    if (Hive.isBoxOpen(boxName)) {
      _boxCache = Hive.box<Map>(boxName);
      return _boxCache!;
    }
    throw HiveError('Box $boxName not open. Call ensureBoxOpen() first.');
  }

  Future<Box<Map>> ensureBoxOpen() async {
    if (_boxCache != null && _boxCache!.isOpen) return _boxCache!;
    if (Hive.isBoxOpen(boxName)) {
      _boxCache = Hive.box<Map>(boxName);
    } else {
      _boxCache = await Hive.openBox<Map>(boxName);
      debugPrint('EducationTaskRepo: Opened box $boxName on demand');
    }
    return _boxCache!;
  }

  bool get isReady {
    if (_boxCache != null && _boxCache!.isOpen) return true;
    return Hive.isBoxOpen(boxName);
  }

  // ── CREATE ─────────────────────────────────────────────────────

  Future<EducationTaskItem> addTask(EducationTaskItem task) async {
    final box = await ensureBoxOpen();
    await box.put(task.id, task.toJson());
    debugPrint('EducationTaskRepo: Added task "${task.title}"');
    return task;
  }

  // ── READ ───────────────────────────────────────────────────────

  List<EducationTaskItem> listAllTasks() {
    if (!isReady) return [];
    final results = <EducationTaskItem>[];
    for (final key in _box.keys) {
      final raw = _box.get(key);
      if (raw == null) continue;
      try {
        results.add(EducationTaskItem.fromJson(Map<String, dynamic>.from(raw)));
      } catch (e) {
        debugPrint('EducationTaskRepo: corrupt task $key: $e');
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

  Future<EducationTaskItem> updateTask(EducationTaskItem task) async {
    final box = await ensureBoxOpen();
    await box.put(task.id, task.toJson());
    debugPrint('EducationTaskRepo: Updated task "${task.title}"');
    return task;
  }

  // ── DELETE ─────────────────────────────────────────────────────

  Future<void> deleteTask(String id) async {
    final box = await ensureBoxOpen();
    await box.delete(id);
    debugPrint('EducationTaskRepo: Deleted task $id');
  }

  // ── SEED (MVP mock data) ──────────────────────────────────────

  Future<void> seedIfEmpty() async {
    final box = await ensureBoxOpen();
    if (box.isNotEmpty) return;

    final now = _clock.now();
    final today = DateTime(now.year, now.month, now.day, 23, 59);

    final tasks = [
      EducationTaskItem(
        title: 'Implement Riverpod Provider Architecture',
        description:
            'Build a clean provider architecture using Riverpod for state management.',
        estimatedDurationMin: 90,
        targetProgress: 100,
        dueDate: today,
        createdAt: now,
      ),
      EducationTaskItem(
        title: 'Read Chapter 4: Sharding & Partitioning',
        description:
            'System Design Interview Prep — distributed data storage strategies.',
        estimatedDurationMin: 60,
        targetProgress: 100,
        dueDate: today,
        createdAt: now,
      ),
      EducationTaskItem(
        title: 'Spanish Vocabulary: 50 New Words',
        description: 'Anki flashcard session for conversational Spanish.',
        estimatedDurationMin: 30,
        targetProgress: 100,
        dueDate: today,
        createdAt: now,
      ),
      EducationTaskItem(
        title: 'Flutter Widget Testing Lab',
        description: 'Write widget tests for the authentication flow screens.',
        estimatedDurationMin: 45,
        targetProgress: 100,
        dueDate: today,
        createdAt: now,
      ),
      EducationTaskItem(
        title: 'Review Pull Requests',
        description: 'Code review for 3 open PRs on the main project repo.',
        estimatedDurationMin: 40,
        targetProgress: 100,
        dueDate: today,
        createdAt: now,
      ),
    ];

    for (final task in tasks) {
      await box.put(task.id, task.toJson());
    }
    debugPrint('EducationTaskRepo: Seeded ${tasks.length} mock tasks');
  }
}
