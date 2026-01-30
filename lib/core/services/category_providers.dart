import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../domain/category_models.dart';
import '../storage/hive_service.dart';
import 'sync_service.dart';
import '../utils/date_keys.dart';
import 'app_refresh.dart';

final categoriesProvider = Provider<List<Category>>((ref) {
  ref.watch(appRefreshProvider);
  final raw = HiveService.readCategories();
  final items = raw
      .map(Category.fromMap)
      .where((c) => c.isActive && !c.isDeleted)
      .toList();
  items.sort((a, b) => a.title.compareTo(b.title));
  return items;
});

final allCategoriesProvider = Provider<List<Category>>((ref) {
  ref.watch(appRefreshProvider);
  final raw = HiveService.readCategories();
  final items = raw.map(Category.fromMap).where((c) => !c.isDeleted).toList();
  items.sort((a, b) => a.title.compareTo(b.title));
  return items;
});

final categoryByIdProvider = Provider.family<Category?, String>((ref, id) {
  ref.watch(appRefreshProvider);
  final raw = HiveService.readCategory(id);
  return raw == null ? null : Category.fromMap(raw);
});

final builtInCategoryMapProvider = Provider<Map<String, String>>((ref) {
  ref.watch(appRefreshProvider);
  final meta = HiveService.readAppMeta() ?? {};
  final raw = meta['builtInCategoryMap'];
  if (raw is Map) {
    return raw.map((key, value) => MapEntry(key.toString(), value.toString()));
  }
  return {};
});

final categoryEntriesProvider = Provider<List<CategoryEntry>>((ref) {
  ref.watch(appRefreshProvider);
  final raw = HiveService.readCategoryEntries();
  return raw.map(CategoryEntry.fromMap).where((e) => !e.isDeleted).toList();
});

final categoryPlansProvider = Provider<List<CategoryPlan>>((ref) {
  ref.watch(appRefreshProvider);
  final raw = HiveService.readCategoryPlans();
  return raw.map(CategoryPlan.fromMap).toList();
});

final categoryEntriesByDateProvider =
    Provider.family<List<CategoryEntry>, String>((ref, dateKey) {
  final all = ref.watch(categoryEntriesProvider);
  return all.where((e) => e.dateKey == dateKey).toList();
});

final categoryEntriesByDateAndCategoryProvider =
    Provider.family<List<CategoryEntry>, ({String dateKey, String categoryId})>(
        (ref, key) {
  final entries = ref.watch(categoryEntriesByDateProvider(key.dateKey));
  return entries.where((e) => e.categoryId == key.categoryId).toList();
});

class CategoryEntryWriter {
  static const _uuid = Uuid();

  static Future<void> addEntry({
    required String categoryId,
    required DateTime date,
    required double value,
    String? note,
    String? source,
  }) async {
    final deviceId = await HiveService.getOrCreateDeviceId();
    final dateKey = dateKeyFromDate(date);
    final dateEpochMs =
        DateTime(date.year, date.month, date.day).millisecondsSinceEpoch;
    final now = DateTime.now().millisecondsSinceEpoch;
    final entry = CategoryEntry(
      id: _uuid.v4(),
      categoryId: categoryId,
      dateKey: dateKey,
      dateEpochMs: dateEpochMs,
      value: value,
      note: note,
      source: source,
      createdAtEpochMs: now,
      updatedAtEpochMs: now,
      deviceId: deviceId,
      isDeleted: false,
    );
    await HiveService.writeCategoryEntry(entry.id, entry.toMap());
    SyncService.scheduleSync();
  }

  static Future<void> updateEntry({
    required String id,
    required String categoryId,
    required DateTime date,
    required double value,
    String? note,
    String? source,
    int? createdAtEpochMs,
  }) async {
    final deviceId = await HiveService.getOrCreateDeviceId();
    final dateKey = dateKeyFromDate(date);
    final dateEpochMs =
        DateTime(date.year, date.month, date.day).millisecondsSinceEpoch;
    final updated = CategoryEntry(
      id: id,
      categoryId: categoryId,
      dateKey: dateKey,
      dateEpochMs: dateEpochMs,
      value: value,
      note: note,
      source: source,
      createdAtEpochMs: createdAtEpochMs ?? DateTime.now().millisecondsSinceEpoch,
      updatedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
      deviceId: deviceId,
      isDeleted: false,
    );
    await HiveService.writeCategoryEntry(id, updated.toMap());
    SyncService.scheduleSync();
  }

  static Future<void> deleteEntry({
    required String categoryId,
    required String dateKey,
  }) async {
    final deviceId = await HiveService.getOrCreateDeviceId();
    final toDelete = HiveService.readCategoryEntries()
        .map(CategoryEntry.fromMap)
        .where((e) => e.categoryId == categoryId && e.dateKey == dateKey)
        .toList();
    for (final entry in toDelete) {
      final updated = CategoryEntry(
        id: entry.id,
        categoryId: entry.categoryId,
        dateKey: entry.dateKey,
        dateEpochMs: entry.dateEpochMs,
        value: entry.value,
        note: entry.note,
        source: entry.source,
        createdAtEpochMs: entry.createdAtEpochMs,
        updatedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
        deviceId: deviceId,
        isDeleted: true,
      );
      await HiveService.writeCategoryEntry(entry.id, updated.toMap());
    }
    SyncService.scheduleSync();
  }
}

class CategoryWriter {
  static const _uuid = Uuid();

  static Future<String> createCategory({
    required String title,
    required String unit,
    String colorHex = '#5B8DEF',
    int iconCodePoint = 0xe3af,
    String iconFontFamily = 'MaterialIcons',
    CategoryValueType valueType = CategoryValueType.boolean,
    int orderIndex = 0,
  }) async {
    final deviceId = await HiveService.getOrCreateDeviceId();
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = _uuid.v4();
    final category = Category(
      id: id,
      title: title.trim(),
      unit: unit.trim(),
      colorHex: colorHex,
      iconCodePoint: iconCodePoint,
      iconFontFamily: iconFontFamily,
      valueType: valueType,
      isActive: true,
      isDeleted: false,
      orderIndex: orderIndex,
      deviceId: deviceId,
      createdAtEpochMs: now,
      updatedAtEpochMs: now,
    );
    await HiveService.writeCategory(id, category.toMap());
    SyncService.scheduleSync();
    return id;
  }

  static Future<void> updateCategory({
    required String id,
    required String title,
    required String unit,
    String? colorHex,
    int? iconCodePoint,
    String? iconFontFamily,
    CategoryValueType? valueType,
    bool? isActive,
    bool? isDeleted,
    int? orderIndex,
  }) async {
    final deviceId = await HiveService.getOrCreateDeviceId();
    final existingRaw = HiveService.readCategory(id);
    if (existingRaw == null) return;
    final existing = Category.fromMap(existingRaw);
    final updated = Category(
      id: existing.id,
      title: title.trim(),
      unit: unit.trim(),
      colorHex: colorHex ?? existing.colorHex,
      iconCodePoint: iconCodePoint ?? existing.iconCodePoint,
      iconFontFamily: iconFontFamily ?? existing.iconFontFamily,
      valueType: valueType ?? existing.valueType,
      isActive: isActive ?? existing.isActive,
      isDeleted: isDeleted ?? existing.isDeleted,
      orderIndex: orderIndex ?? existing.orderIndex,
      deviceId: deviceId,
      createdAtEpochMs: existing.createdAtEpochMs,
      updatedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await HiveService.writeCategory(id, updated.toMap());
    SyncService.scheduleSync();
  }

  static Future<void> deleteCategory(String id) async {
    final deviceId = await HiveService.getOrCreateDeviceId();
    final existingRaw = HiveService.readCategory(id);
    if (existingRaw == null) return;
    final existing = Category.fromMap(existingRaw);
    final entries = HiveService.readCategoryEntries()
        .map(CategoryEntry.fromMap)
        .where((e) => e.categoryId == id && !e.isDeleted)
        .toList();
    for (final entry in entries) {
      final updatedEntry = CategoryEntry(
        id: entry.id,
        categoryId: entry.categoryId,
        dateKey: entry.dateKey,
        dateEpochMs: entry.dateEpochMs,
        value: entry.value,
        note: entry.note,
        source: entry.source,
        createdAtEpochMs: entry.createdAtEpochMs,
        updatedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
        deviceId: deviceId,
        isDeleted: true,
      );
      await HiveService.writeCategoryEntry(entry.id, updatedEntry.toMap());
    }
    final updated = Category(
      id: existing.id,
      title: existing.title,
      unit: existing.unit,
      colorHex: existing.colorHex,
      iconCodePoint: existing.iconCodePoint,
      iconFontFamily: existing.iconFontFamily,
      valueType: existing.valueType,
      isActive: false,
      isDeleted: true,
      orderIndex: existing.orderIndex,
      deviceId: deviceId,
      createdAtEpochMs: existing.createdAtEpochMs,
      updatedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await HiveService.writeCategory(id, updated.toMap());
    SyncService.scheduleSync();
  }

  static Future<void> setCategoryActive(String id, bool active) async {
    final deviceId = await HiveService.getOrCreateDeviceId();
    final existingRaw = HiveService.readCategory(id);
    if (existingRaw == null) return;
    final existing = Category.fromMap(existingRaw);
    final updated = Category(
      id: existing.id,
      title: existing.title,
      unit: existing.unit,
      colorHex: existing.colorHex,
      iconCodePoint: existing.iconCodePoint,
      iconFontFamily: existing.iconFontFamily,
      valueType: existing.valueType,
      isActive: active,
      isDeleted: existing.isDeleted,
      orderIndex: existing.orderIndex,
      deviceId: deviceId,
      createdAtEpochMs: existing.createdAtEpochMs,
      updatedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await HiveService.writeCategory(id, updated.toMap());
    SyncService.scheduleSync();
  }
}

class CategoryPlanWriter {
  static const _uuid = Uuid();

  static Future<void> upsertPlan({
    String? id,
    required String categoryId,
    required PlanCadence cadence,
    required String title,
    String? body,
  }) async {
    final deviceId = await HiveService.getOrCreateDeviceId();
    final now = DateTime.now().millisecondsSinceEpoch;
    if (id != null) {
      final existingRaw = HiveService.readCategoryPlans()
          .map(CategoryPlan.fromMap)
          .where((p) => p.id == id)
          .toList();
      final createdAt = existingRaw.isEmpty
          ? now
          : existingRaw.first.createdAtEpochMs;
      final updated = CategoryPlan(
        id: id,
        categoryId: categoryId,
        cadence: cadence,
        title: title.trim(),
        body: body?.trim().isEmpty ?? true ? null : body?.trim(),
        deviceId: deviceId,
        createdAtEpochMs: createdAt,
        updatedAtEpochMs: now,
      );
      await HiveService.writeCategoryPlan(id, updated.toMap());
    SyncService.scheduleSync();
      return;
    }

    final newId = _uuid.v4();
    final plan = CategoryPlan(
      id: newId,
      categoryId: categoryId,
      cadence: cadence,
      title: title.trim(),
      body: body?.trim().isEmpty ?? true ? null : body?.trim(),
      deviceId: deviceId,
      createdAtEpochMs: now,
      updatedAtEpochMs: now,
    );
    await HiveService.writeCategoryPlan(newId, plan.toMap());
    SyncService.scheduleSync();
  }

  static Future<void> deletePlan(String id) async {
    await HiveService.deleteCategoryPlan(id);
    SyncService.scheduleSync();
  }
}
