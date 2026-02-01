import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

class HiveService {
  static const String _legacyBoxName = 'lifeos_daily';
  static const String _categoriesBoxName = 'lifeos_categories';
  static const String _entriesBoxName = 'lifeos_category_entries';
  static const String _plansBoxName = 'lifeos_category_plans';
  static const String _dailyNotesBoxName = 'lifeos_daily_notes';
  static const String _tombstonesBoxName = 'lifeos_tombstones';
  static const String _metaBoxName = 'app_meta';
  static const _uuid = Uuid();

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<Map>(_categoriesBoxName);
    await Hive.openBox<Map>(_entriesBoxName);
    await Hive.openBox<Map>(_plansBoxName);
    await Hive.openBox<Map>(_dailyNotesBoxName);
    await Hive.openBox<Map>(_tombstonesBoxName);
    await Hive.openBox<Map>(_metaBoxName);
  }

  static Box<Map> get _categoriesBox => Hive.box<Map>(_categoriesBoxName);
  static Box<Map> get _entriesBox => Hive.box<Map>(_entriesBoxName);
  static Box<Map> get _plansBox => Hive.box<Map>(_plansBoxName);
  static Box<Map> get _dailyNotesBox => Hive.box<Map>(_dailyNotesBoxName);
  static Box<Map> get _tombstonesBox => Hive.box<Map>(_tombstonesBoxName);
  static Box<Map> get _metaBox => Hive.box<Map>(_metaBoxName);

  static ValueListenable<Box> categoriesListenable() =>
      _categoriesBox.listenable();

  static ValueListenable<Box> entriesListenable() => _entriesBox.listenable();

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

  static List<String> categoryIds() =>
      _categoriesBox.keys.map((e) => e.toString()).toList();

  static Map<String, dynamic>? readCategory(String id) {
    final value = _categoriesBox.get(id);
    return value == null ? null : Map<String, dynamic>.from(value);
  }

  static List<Map<String, dynamic>> readCategories() {
    return _categoriesBox.values
        .map((v) => Map<String, dynamic>.from(v))
        .toList();
  }

  static Future<void> writeCategory(String id, Map<String, dynamic> data) async {
    await _categoriesBox.put(id, data);
  }

  static Future<void> deleteCategory(String id) async {
    await _categoriesBox.delete(id);
  }

  static List<String> entryIds() =>
      _entriesBox.keys.map((e) => e.toString()).toList();

  static Map<String, dynamic>? readEntry(String id) {
    final value = _entriesBox.get(id);
    return value == null ? null : Map<String, dynamic>.from(value);
  }

  static List<Map<String, dynamic>> readCategoryEntries() {
    return _entriesBox.values
        .map((v) => Map<String, dynamic>.from(v))
        .toList();
  }

  static Future<void> writeCategoryEntry(String id, Map<String, dynamic> data) async {
    await _entriesBox.put(id, data);
  }

  static Future<void> deleteCategoryEntry(String id) async {
    await _entriesBox.delete(id);
  }

  static Future<void> deleteEntriesByCategoryId(String categoryId) async {
    final keysToDelete = <dynamic>[];
    for (final key in _entriesBox.keys) {
      final raw = _entriesBox.get(key);
      if (raw is Map && raw['categoryId'] == categoryId) {
        keysToDelete.add(key);
      }
    }
    for (final key in keysToDelete) {
      await _entriesBox.delete(key);
    }
  }

  static Future<void> deleteEntriesByDateAndCategory({
    required String dateKey,
    required String categoryId,
  }) async {
    final keysToDelete = <dynamic>[];
    for (final key in _entriesBox.keys) {
      final raw = _entriesBox.get(key);
      if (raw is Map &&
          raw['categoryId'] == categoryId &&
          raw['dateKey'] == dateKey) {
        keysToDelete.add(key);
      }
    }
    for (final key in keysToDelete) {
      await _entriesBox.delete(key);
    }
  }

  static List<Map<String, dynamic>> readCategoryPlans() {
    return _plansBox.values
        .map((v) => Map<String, dynamic>.from(v))
        .toList();
  }

  static Future<void> writeCategoryPlan(String id, Map<String, dynamic> data) async {
    await _plansBox.put(id, data);
  }

  static Future<void> deleteCategoryPlan(String id) async {
    await _plansBox.delete(id);
  }

  static Future<void> deletePlansByCategoryId(String categoryId) async {
    final keysToDelete = <dynamic>[];
    for (final key in _plansBox.keys) {
      final raw = _plansBox.get(key);
      if (raw is Map && raw['categoryId'] == categoryId) {
        keysToDelete.add(key);
      }
    }
    for (final key in keysToDelete) {
      await _plansBox.delete(key);
    }
  }

  static String? readDailyNote(String dateKey) {
    final raw = _dailyNotesBox.get(dateKey);
    if (raw is Map && raw['note'] is String) {
      return raw['note'] as String;
    }
    return null;
  }

  static Future<void> writeDailyNote(String dateKey, String note) async {
    final deviceId = await getOrCreateDeviceId();
    await _dailyNotesBox.put(dateKey, {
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
    await _dailyNotesBox.put(dateKey, {
      'note': note,
      'deviceId': deviceId,
      'updatedAtEpochMs': updatedAtEpochMs,
    });
  }

  static List<Map<String, dynamic>> readDailyNotes() {
    final out = <Map<String, dynamic>>[];
    for (final key in _dailyNotesBox.keys) {
      final raw = _dailyNotesBox.get(key);
      if (raw is Map) {
        out.add({
          'dateKey': key.toString(),
          ...Map<String, dynamic>.from(raw),
        });
      }
    }
    return out;
  }

  static Future<String> getOrCreateDeviceId() async {
    final meta = readAppMeta() ?? {};
    final existing = meta['deviceId'];
    if (existing is String && existing.isNotEmpty) return existing;
    final deviceId = _uuid.v4();
    await writeAppMeta({
      ...meta,
      'deviceId': deviceId,
    });
    return deviceId;
  }

  static List<Map<String, dynamic>> readTombstones() {
    return _tombstonesBox.values
        .map((v) => Map<String, dynamic>.from(v))
        .toList();
  }

  static Future<void> writeTombstone({
    required String id,
    required String entityType,
    required String deviceId,
  }) async {
    await _tombstonesBox.put(id, {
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

  static List<Map<String, dynamic>> readSyncLogs() {
    final meta = readAppMeta() ?? {};
    final logs = meta['syncLogs'];
    if (logs is List) {
      return logs.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return const [];
  }

  static Future<void> appendSyncLog(Map<String, dynamic> log) async {
    final meta = readAppMeta() ?? {};
    final logs = <Map<String, dynamic>>[];
    final existing = meta['syncLogs'];
    if (existing is List) {
      for (final item in existing) {
        if (item is Map) logs.add(Map<String, dynamic>.from(item));
      }
    }
    logs.insert(0, log);
    if (logs.length > 50) logs.removeRange(50, logs.length);
    await writeAppMeta({
      ...meta,
      'syncLogs': logs,
    });
  }

  static Map<String, Map<String, dynamic>> exportAll() {
    final out = <String, Map<String, dynamic>>{};
    out['categories'] = {
      for (final k in _categoriesBox.keys)
        k.toString(): Map<String, dynamic>.from(_categoriesBox.get(k) as Map),
    };
    out['category_entries'] = {
      for (final k in _entriesBox.keys)
        k.toString(): Map<String, dynamic>.from(_entriesBox.get(k) as Map),
    };
    out['category_plans'] = {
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
