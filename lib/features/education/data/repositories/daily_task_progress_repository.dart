import 'package:flutter/foundation.dart';
import 'package:lifeos/domain/models/education/daily_task_progress.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/owned_view.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

/// Offline-first repository for DailyTaskProgress records.
/// Supports multiple entries per task per day with proper aggregation.
class DailyTaskProgressRepository {
  final _lifetime = PrivateDataLifetime();
  static const String boxName = OwnedRecordStores.educationProgressBox;

  /// The records of the account this repository was made for.
  final OwnedView<Map> _progress;
  final OwnedView<Map> _completions;

  DailyTaskProgressRepository._(String scope)
    : _progress = OwnedRecordStores.educationProgress.view(scope),
      _completions = OwnedRecordStores.educationCompletion.view(scope);

  DailyTaskProgressRepository() : this._(ScopeService.currentScope());

  // ── Box accessors ─────────────────────────────────────────────

  OwnedView<Map> get _box {
    _lifetime.checkCurrent();
    return _progress;
  }

  OwnedView<Map> get _completionBox {
    _lifetime.checkCurrent();
    return _completions;
  }

  Future<void> ensureBoxOpen() => _lifetime.run(_ensureBoxOpen);

  Future<void> _ensureBoxOpen() async {
    for (final box in [_progress, _completions]) {
      _lifetime.checkCurrent();
      await box.open();
    }
    _lifetime.checkCurrent();
  }

  bool get isReady =>
      _lifetime.isCurrent && _progress.isOpen && _completions.isOpen;

  // ── CREATE ─────────────────────────────────────────────────────

  Future<DailyTaskProgress> addProgress(DailyTaskProgress entry) =>
      _lifetime.run(() async {
        await _ensureBoxOpen();
        await _box.put(entry.id, entry.toJson());
        debugPrint(
          'DailyTaskProgressRepo: Added progress for task ${entry.taskId} '
          '(${entry.progressPercent}%, ${entry.minutesWorked}min)',
        );
        return entry;
      });

  // ── READ ───────────────────────────────────────────────────────

  /// All progress entries for a date.
  List<DailyTaskProgress> listByDate(DateTime date) {
    if (!isReady) return [];
    final bucket = DateTime(date.year, date.month, date.day);
    final results = <DailyTaskProgress>[];
    for (final key in _box.keys) {
      final raw = _box.get(key);
      if (raw == null) continue;
      try {
        final map = Map<String, dynamic>.from(raw);
        final entryDate = DateTime.parse(map['date'] as String);
        if (entryDate.year == bucket.year &&
            entryDate.month == bucket.month &&
            entryDate.day == bucket.day) {
          results.add(DailyTaskProgress.fromJson(map));
        }
      } catch (e) {
        debugPrint('DailyTaskProgressRepo: corrupt entry $key: $e');
      }
    }
    return results;
  }

  /// All progress entries for a specific task on a specific date.
  List<DailyTaskProgress> listByTaskAndDate(String taskId, DateTime date) {
    return listByDate(date).where((e) => e.taskId == taskId).toList();
  }

  /// Aggregated progress percent for a task on a date (max of all entries).
  double aggregatedProgress(String taskId, DateTime date) {
    final entries = listByTaskAndDate(taskId, date);
    if (entries.isEmpty) return 0;
    double maxProgress = 0;
    for (final e in entries) {
      if (e.progressPercent > maxProgress) maxProgress = e.progressPercent;
    }
    return maxProgress;
  }

  /// Aggregated minutes for a task on a date (sum of all entries).
  int aggregatedMinutes(String taskId, DateTime date) {
    final entries = listByTaskAndDate(taskId, date);
    int total = 0;
    for (final e in entries) {
      total += e.minutesWorked;
    }
    return total;
  }

  /// Whether a task is completed on a date.
  bool isTaskCompleted(String taskId, DateTime date) {
    final entries = listByTaskAndDate(taskId, date);
    for (final e in entries) {
      if (e.completed || e.progressPercent >= 100) return true;
    }
    return false;
  }

  // ── UPDATE ─────────────────────────────────────────────────────

  Future<DailyTaskProgress> updateProgress(DailyTaskProgress entry) =>
      _lifetime.run(() async {
        await _ensureBoxOpen();
        await _box.put(entry.id, entry.toJson());
        debugPrint('DailyTaskProgressRepo: Updated ${entry.id}');
        return entry;
      });

  // ── DELETE ─────────────────────────────────────────────────────

  Future<void> deleteProgress(String id) => _lifetime.run(() async {
    await _ensureBoxOpen();
    await _box.delete(id);
    debugPrint('DailyTaskProgressRepo: Deleted $id');
  });

  // ── DAILY COMPLETION TRACKING ─────────────────────────────────

  String _completionKey(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    return d.toIso8601String();
  }

  DailyEducationCompletion? getCompletion(DateTime date) {
    if (!isReady) return null;
    final raw = _completionBox.get(_completionKey(date));
    if (raw == null) return null;
    return DailyEducationCompletion.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> markNotified(DateTime date) => _lifetime.run(() async {
    await _ensureBoxOpen();
    final key = _completionKey(date);
    final completion = DailyEducationCompletion(date: date, notified: true);
    await _completionBox.put(key, completion.toJson());
    debugPrint('DailyTaskProgressRepo: Marked notified for $key');
  });

  bool wasNotifiedToday(DateTime date) {
    final completion = getCompletion(date);
    return completion?.notified ?? false;
  }
}
