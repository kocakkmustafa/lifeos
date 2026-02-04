import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../services/device_id_service.dart';
import '../services/scope_service.dart';

class HiveService {
  static bool _initialized = false;
  static void Function()? _onDataChanged;
  static const String _legacyBoxName = 'lifeos_daily';
  static const String _categoriesBoxName = 'lifeos_categories';
  static const String _entriesBoxName = 'lifeos_category_entries';
  static const String _plansBoxName = 'lifeos_category_plans';
  static const String _dailyNotesBoxName = 'lifeos_daily_notes';
  static const String _tombstonesBoxName = 'lifeos_tombstones';
  static const String _metaBoxName = 'app_meta';
  static const String _appHealthLogsBoxName = 'app_health_logs';
  static const String _appHealthLogsKey = 'logs';
  static const int _appHealthLogsMax = 200;

  static Box<dynamic>? _appHealthLogsBox;

  static Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    await _openAllBoxes();
    await _migrateUnscopedToGuest();
    _initialized = true;
  }

  static Future<void> initForTesting(String path) async {
    if (_initialized) {
      await Hive.close();
      _initialized = false;
    }
    Hive.init(path);
    await _openAllBoxes();
    await _migrateUnscopedToGuest();
    _initialized = true;
  }

  static Future<void> _openAllBoxes() async {
    await Hive.openBox<Map>(_categoriesBoxName);
    await Hive.openBox<Map>(_entriesBoxName);
    await Hive.openBox<Map>(_plansBoxName);
    await Hive.openBox<Map>(_dailyNotesBoxName);
    await Hive.openBox<Map>(_tombstonesBoxName);
    await Hive.openBox<Map>(_metaBoxName);
    await _openAppHealthLogsBox();
  }

  static Future<void> _openAppHealthLogsBox() async {
    try {
      _appHealthLogsBox = await Hive.openBox(_appHealthLogsBoxName);
    } catch (error, stackTrace) {
      debugPrint('Failed to open app health logs box: $error');
      debugPrint(stackTrace.toString());
      _appHealthLogsBox = null;
    }
  }

  static Future<void> _migrateUnscopedToGuest() async {
    await _migrateBoxToGuest(_categoriesBox);
    await _migrateBoxToGuest(_entriesBox);
    await _migrateBoxToGuest(_plansBox);
    await _migrateBoxToGuest(_dailyNotesBox);
    await _migrateBoxToGuest(_tombstonesBox);
  }

  static Future<void> _migrateBoxToGuest(Box<Map> box) async {
    final keys = box.keys.toList();
    for (final key in keys) {
      final keyStr = key.toString();
      if (!keyStr.contains('::')) {
        final value = box.get(key);
        if (value != null) {
          await box.delete(key);
          await box.put(_scopedKey(ScopeService.guestScope, keyStr), value);
        }
      }
    }
  }

  static void setOnDataChanged(void Function() callback) {
    _onDataChanged ??= callback;
  }

  static void _notifyDataChanged() {
    if (_onDataChanged == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onDataChanged?.call();
    });
  }

  static Box<Map> get _categoriesBox => Hive.box<Map>(_categoriesBoxName);
  static Box<Map> get _entriesBox => Hive.box<Map>(_entriesBoxName);
  static Box<Map> get _plansBox => Hive.box<Map>(_plansBoxName);
  static Box<Map> get _dailyNotesBox => Hive.box<Map>(_dailyNotesBoxName);
  static Box<Map> get _tombstonesBox => Hive.box<Map>(_tombstonesBoxName);
  static Box<Map> get _metaBox => Hive.box<Map>(_metaBoxName);

  static String _scope() => ScopeService.currentScope();
  static String _scopedKey(String scope, String id) => '$scope::$id';
  static bool _isScopedKey(Object? key, String scope) =>
      key.toString().startsWith('$scope::');
  static String _stripScope(String key) => key.split('::').last;

  static Iterable<dynamic> _scopedKeys(Box<Map> box, String scope) {
    return box.keys.where((k) => _isScopedKey(k, scope));
  }

  static List<Map<String, dynamic>> _scopedValues(Box<Map> box, String scope) {
    final out = <Map<String, dynamic>>[];
    for (final key in _scopedKeys(box, scope)) {
      final value = box.get(key);
      if (value is Map) {
        out.add(Map<String, dynamic>.from(value));
      }
    }
    return out;
  }

  static Future<Box<Map>> openLegacyDailyBox() async {
    if (Hive.isBoxOpen(_legacyBoxName)) {
      return Hive.box<Map>(_legacyBoxName);
    }
    return Hive.openBox<Map>(_legacyBoxName);
  }

  @Deprecated('Legacy daily box read, use category entries instead.')
  static Map<String, dynamic>? readDay(String dayKey) {
    final box = Hive.box<Map>(_legacyBoxName);
    final value = box.get(dayKey);
    return value == null ? null : Map<String, dynamic>.from(value);
  }

  @Deprecated('Legacy daily box write, use category entries instead.')
  static Future<void> writeDay(String dayKey, Map<String, dynamic> data) async {
    final box = Hive.box<Map>(_legacyBoxName);
    await box.put(dayKey, data);
  }

  static List<String> trackerIds() {
    final scope = _scope();
    return _scopedKeys(_categoriesBox, scope)
        .map((e) => _stripScope(e.toString()))
        .toList();
  }

  static Map<String, dynamic>? readTracker(String id) {
    final value = _categoriesBox.get(_scopedKey(_scope(), id));
    return value == null ? null : Map<String, dynamic>.from(value);
  }

  static List<Map<String, dynamic>> readTrackers() {
    return _scopedValues(_categoriesBox, _scope());
  }

  static Future<void> writeTracker(String id, Map<String, dynamic> data) async {
    await _categoriesBox.put(_scopedKey(_scope(), id), data);
    _notifyDataChanged();
  }

  static Future<void> deleteTracker(String id) async {
    await _categoriesBox.delete(_scopedKey(_scope(), id));
    _notifyDataChanged();
  }

  static List<String> categoryIds() => trackerIds();
  static Map<String, dynamic>? readCategory(String id) => readTracker(id);
  static List<Map<String, dynamic>> readCategories() => readTrackers();
  static Future<void> writeCategory(String id, Map<String, dynamic> data) =>
      writeTracker(id, data);
  static Future<void> deleteCategory(String id) => deleteTracker(id);

  static List<String> entryIds() {
    final scope = _scope();
    return _scopedKeys(_entriesBox, scope)
        .map((e) => _stripScope(e.toString()))
        .toList();
  }

  static Map<String, dynamic>? readEntry(String id) {
    final value = _entriesBox.get(_scopedKey(_scope(), id));
    return value == null ? null : Map<String, dynamic>.from(value);
  }

  static List<Map<String, dynamic>> readTrackerEntries() {
    return _scopedValues(_entriesBox, _scope());
  }

  static Future<void> writeTrackerEntry(String id, Map<String, dynamic> data) async {
    await _entriesBox.put(_scopedKey(_scope(), id), data);
    _notifyDataChanged();
  }

  static Future<void> deleteTrackerEntry(String id) async {
    await _entriesBox.delete(_scopedKey(_scope(), id));
    _notifyDataChanged();
  }

  static Future<void> deleteEntriesByTrackerId(String trackerId) async {
    final scope = _scope();
    final keysToDelete = <dynamic>[];
    for (final key in _scopedKeys(_entriesBox, scope)) {
      final raw = _entriesBox.get(key);
      if (raw is Map && raw['trackerId'] == trackerId) {
        keysToDelete.add(key);
      }
    }
    for (final key in keysToDelete) {
      await _entriesBox.delete(key);
    }
    if (keysToDelete.isNotEmpty) {
      _notifyDataChanged();
    }
  }

  static List<Map<String, dynamic>> readCategoryEntries() => readTrackerEntries();
  static Future<void> writeCategoryEntry(String id, Map<String, dynamic> data) =>
      writeTrackerEntry(id, data);
  static Future<void> deleteCategoryEntry(String id) => deleteTrackerEntry(id);
  static Future<void> deleteEntriesByCategoryId(String categoryId) =>
      deleteEntriesByTrackerId(categoryId);

  static Future<void> deleteEntriesByDateAndTracker({
    required DateTime entryDate,
    required String trackerId,
  }) async {
    final scope = _scope();
    final keysToDelete = <dynamic>[];
    final entryDateMs =
        DateTime(entryDate.year, entryDate.month, entryDate.day).millisecondsSinceEpoch;
    for (final key in _scopedKeys(_entriesBox, scope)) {
      final raw = _entriesBox.get(key);
      if (raw is Map &&
          raw['trackerId'] == trackerId &&
          raw['entryDateEpochMs'] == entryDateMs) {
        keysToDelete.add(key);
      }
    }
    for (final key in keysToDelete) {
      await _entriesBox.delete(key);
    }
    if (keysToDelete.isNotEmpty) {
      _notifyDataChanged();
    }
  }

  static List<Map<String, dynamic>> readTrackerPlans() {
    return _scopedValues(_plansBox, _scope());
  }

  static Future<void> writeTrackerPlan(String id, Map<String, dynamic> data) async {
    await _plansBox.put(_scopedKey(_scope(), id), data);
    _notifyDataChanged();
  }

  static Future<void> deleteTrackerPlan(String id) async {
    await _plansBox.delete(_scopedKey(_scope(), id));
    _notifyDataChanged();
  }

  static Future<void> deletePlansByTrackerId(String trackerId) async {
    final scope = _scope();
    final keysToDelete = <dynamic>[];
    for (final key in _scopedKeys(_plansBox, scope)) {
      final raw = _plansBox.get(key);
      if (raw is Map && raw['trackerId'] == trackerId) {
        keysToDelete.add(key);
      }
    }
    for (final key in keysToDelete) {
      await _plansBox.delete(key);
    }
    if (keysToDelete.isNotEmpty) {
      _notifyDataChanged();
    }
  }

  static List<Map<String, dynamic>> readCategoryPlans() => readTrackerPlans();
  static Future<void> writeCategoryPlan(String id, Map<String, dynamic> data) =>
      writeTrackerPlan(id, data);
  static Future<void> deleteCategoryPlan(String id) => deleteTrackerPlan(id);
  static Future<void> deletePlansByCategoryId(String categoryId) =>
      deletePlansByTrackerId(categoryId);

  static String? readDailyNote(String dateKey) {
    final raw = _dailyNotesBox.get(_scopedKey(_scope(), dateKey));
    if (raw is Map && raw['note'] is String) {
      return raw['note'] as String;
    }
    return null;
  }

  static Future<void> writeDailyNote(String dateKey, String note) async {
    final deviceId = await getOrCreateDeviceId();
    await _dailyNotesBox.put(_scopedKey(_scope(), dateKey), {
      'note': note,
      'deviceId': deviceId,
      'updatedAtEpochMs': DateTime.now().millisecondsSinceEpoch,
    });
  }

  static Future<void> writeDailyNoteRaw({
    required String dateKey,
    required String note,
    required int updatedAtEpochMs,
    String? deviceId,
  }) async {
    await _dailyNotesBox.put(_scopedKey(_scope(), dateKey), {
      'note': note,
      'deviceId': deviceId,
      'updatedAtEpochMs': updatedAtEpochMs,
    });
  }

  static List<Map<String, dynamic>> readDailyNotes() {
    final scope = _scope();
    final out = <Map<String, dynamic>>[];
    for (final key in _scopedKeys(_dailyNotesBox, scope)) {
      final raw = _dailyNotesBox.get(key);
      if (raw is Map) {
        out.add({
          'dateKey': _stripScope(key.toString()),
          ...Map<String, dynamic>.from(raw),
        });
      }
    }
    return out;
  }

  static Future<String> getOrCreateDeviceId() async {
    return DeviceIdService.getOrCreateDeviceId();
  }

  static List<Map<String, dynamic>> readTombstones() {
    return _scopedValues(_tombstonesBox, _scope());
  }

  static Future<void> writeTombstone({
    required String id,
    required String entityType,
    required String deviceId,
  }) async {
    await _tombstonesBox.put(_scopedKey(_scope(), id), {
      'id': id,
      'entityType': entityType,
      'deletedAtEpochMs': DateTime.now().millisecondsSinceEpoch,
      'deviceId': deviceId,
    });
  }

  static Map<String, dynamic>? readAppMeta() {
    final value = _metaBox.get('meta');
    return value == null ? null : Map<String, dynamic>.from(value);
  }

  static Future<void> writeAppMeta(Map<String, dynamic> data) async {
    await _metaBox.put('meta', data);
  }

  static int readSchemaVersion() {
    final meta = readAppMeta();
    final raw = meta?['schemaVersion'] ?? meta?['migrationVersion'];
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return 0;
  }

  static Future<void> writeSchemaVersion(int v) async {
    final meta = readAppMeta() ?? {};
    await writeAppMeta({
      ...meta,
      'schemaVersion': v,
    });
  }

  static Map<String, dynamic> readScopedMeta() {
    final meta = readAppMeta() ?? {};
    final scopes = (meta['scopes'] as Map?) ?? {};
    final scope = _scope();
    return Map<String, dynamic>.from(scopes[scope] ?? {});
  }

  static Future<void> writeScopedMeta(Map<String, dynamic> data) async {
    final meta = readAppMeta() ?? {};
    final scopes = Map<String, dynamic>.from((meta['scopes'] as Map?) ?? {});
    scopes[_scope()] = data;
    await writeAppMeta({
      ...meta,
      'scopes': scopes,
    });
  }

  static Future<void> updateScopedMeta(Map<String, dynamic> data) async {
    final current = readScopedMeta();
    await writeScopedMeta({...current, ...data});
  }

  static Future<void> appendLog(Map<String, dynamic> entry) async {
    final box = _appHealthLogsBox;
    if (box == null) return;
    try {
      final logs = _readAppHealthLogs(box);
      logs.insert(0, Map<String, dynamic>.from(entry));
      if (logs.length > _appHealthLogsMax) {
        logs.removeRange(_appHealthLogsMax, logs.length);
      }
      await box.put(_appHealthLogsKey, logs);
    } catch (error, stackTrace) {
      debugPrint('Failed to append app health log: $error');
      debugPrint(stackTrace.toString());
    }
  }

  static List<Map<String, dynamic>> getRecentLogs(int limit) {
    if (limit <= 0) return const [];
    final box = _appHealthLogsBox;
    if (box == null) return const [];
    try {
      final logs = _readAppHealthLogs(box);
      if (logs.length <= limit) return logs;
      return logs.take(limit).toList();
    } catch (error, stackTrace) {
      debugPrint('Failed to read app health logs: $error');
      debugPrint(stackTrace.toString());
      return const [];
    }
  }

  static List<String> getRecentHealthLogJson({int limit = 50}) {
    if (limit <= 0) return const [];
    final box = _appHealthLogsBox;
    if (box == null) return const [];
    try {
      final logs = _readAppHealthLogs(box);
      final items = logs.length <= limit ? logs : logs.take(limit).toList();
      return items.map((e) => jsonEncode(e)).toList();
    } catch (error, stackTrace) {
      debugPrint('Failed to read app health log json: $error');
      debugPrint(stackTrace.toString());
      return const [];
    }
  }

  static Future<void> clearLogs() async {
    final box = _appHealthLogsBox;
    if (box == null) return;
    try {
      await box.delete(_appHealthLogsKey);
    } catch (error, stackTrace) {
      debugPrint('Failed to clear app health logs: $error');
      debugPrint(stackTrace.toString());
    }
  }

  static List<Map<String, dynamic>> _readAppHealthLogs(Box<dynamic> box) {
    final raw = box.get(_appHealthLogsKey);
    if (raw is List) {
      final out = <Map<String, dynamic>>[];
      for (final item in raw) {
        if (item is Map) {
          out.add(Map<String, dynamic>.from(item));
        }
      }
      return out;
    }
    return const [];
  }

  static List<Map<String, dynamic>> readSyncLogs() {
    final meta = readScopedMeta();
    final logs = meta['syncLogs'];
    if (logs is List) {
      return logs.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return const [];
  }

  static Future<void> clearLocalCache() async {
    final scope = _scope();
    for (final key in _scopedKeys(_categoriesBox, scope)) {
      await _categoriesBox.delete(key);
    }
    for (final key in _scopedKeys(_entriesBox, scope)) {
      await _entriesBox.delete(key);
    }
    for (final key in _scopedKeys(_plansBox, scope)) {
      await _plansBox.delete(key);
    }
    for (final key in _scopedKeys(_dailyNotesBox, scope)) {
      await _dailyNotesBox.delete(key);
    }
    for (final key in _scopedKeys(_tombstonesBox, scope)) {
      await _tombstonesBox.delete(key);
    }
    _notifyDataChanged();
  }

  static Future<void> appendSyncLog(Map<String, dynamic> log) async {
    final meta = readScopedMeta();
    final logs = <Map<String, dynamic>>[];
    final existing = meta['syncLogs'];
    if (existing is List) {
      for (final item in existing) {
        if (item is Map) logs.add(Map<String, dynamic>.from(item));
      }
    }
    logs.insert(0, log);
    if (logs.length > 50) logs.removeRange(50, logs.length);
    await writeScopedMeta({
      ...meta,
      'syncLogs': logs,
    });
  }

  static Map<String, Map<String, dynamic>> exportAll() {
    final out = <String, Map<String, dynamic>>{};
    out['trackers'] = {
      for (final k in _categoriesBox.keys)
        k.toString(): Map<String, dynamic>.from(_categoriesBox.get(k) as Map),
    };
    out['tracker_entries'] = {
      for (final k in _entriesBox.keys)
        k.toString(): Map<String, dynamic>.from(_entriesBox.get(k) as Map),
    };
    out['tracker_plans'] = {
      for (final k in _plansBox.keys)
        k.toString(): Map<String, dynamic>.from(_plansBox.get(k) as Map),
    };
    out['daily_notes'] = {
      for (final k in _dailyNotesBox.keys)
        k.toString(): Map<String, dynamic>.from(_dailyNotesBox.get(k) as Map),
    };
    out['tombstones'] = {
      for (final k in _tombstonesBox.keys)
        k.toString(): Map<String, dynamic>.from(_tombstonesBox.get(k) as Map),
    };
    out['app_meta'] = {
      for (final k in _metaBox.keys)
        k.toString(): Map<String, dynamic>.from(_metaBox.get(k) as Map),
    };
    return out;
  }
}
