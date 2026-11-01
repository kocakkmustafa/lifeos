import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/domain/models/education/daily_task_progress.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

/// Offline-first repository for DailyTaskProgress records.
/// Supports multiple entries per task per day with proper aggregation.
class DailyTaskProgressRepository {
  final _lifetime = PrivateDataLifetime();
  static const String boxName = 'education_daily_progress';
  static const String _completionBoxName = 'education_daily_completion';

  Box<Map>? _boxCache;
  Box<Map>? _completionBoxCache;

  DailyTaskProgressRepository();

  // ── Box accessors ─────────────────────────────────────────────

  Box<Map> get _box {
    _lifetime.checkCurrent();
    if (_boxCache != null && _boxCache!.isOpen) return _boxCache!;
    if (Hive.isBoxOpen(boxName)) {
      _boxCache = Hive.box<Map>(boxName);
      return _boxCache!;
    }
    throw HiveError('Box $boxName not open. Call ensureBoxOpen() first.');
  }

  Box<Map> get _completionBox {
    _lifetime.checkCurrent();
    if (_completionBoxCache != null && _completionBoxCache!.isOpen) {
      return _completionBoxCache!;
    }
    if (Hive.isBoxOpen(_completionBoxName)) {
      _completionBoxCache = Hive.box<Map>(_completionBoxName);
      return _completionBoxCache!;
    }
    throw HiveError(
      'Box $_completionBoxName not open. Call ensureBoxOpen() first.',
    );
  }

  Future<void> ensureBoxOpen() => _lifetime.run(_ensureBoxOpen);

  Future<void> _ensureBoxOpen() async {
    _lifetime.checkCurrent();
    if (_boxCache == null || !_boxCache!.isOpen) {
      if (Hive.isBoxOpen(boxName)) {
        _boxCache = Hive.box<Map>(boxName);
      } else {
        _boxCache = await EncryptedBoxOpener.open<Map>(boxName);
        _lifetime.checkCurrent();
        debugPrint('DailyTaskProgressRepo: Opened box $boxName on demand');
      }
    }
    if (_completionBoxCache == null || !_completionBoxCache!.isOpen) {
      if (Hive.isBoxOpen(_completionBoxName)) {
        _completionBoxCache = Hive.box<Map>(_completionBoxName);
      } else {
        _completionBoxCache = await EncryptedBoxOpener.open<Map>(
          _completionBoxName,
        );
        _lifetime.checkCurrent();
        debugPrint(
          'DailyTaskProgressRepo: Opened box $_completionBoxName on demand',
        );
      }
    }
  }

  bool get isReady {
    if (!_lifetime.isCurrent) return false;
    final mainReady =
        (_boxCache != null && _boxCache!.isOpen) || Hive.isBoxOpen(boxName);
    final compReady =
        (_completionBoxCache != null && _completionBoxCache!.isOpen) ||
        Hive.isBoxOpen(_completionBoxName);
    return mainReady && compReady;
  }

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
