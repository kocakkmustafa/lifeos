import 'package:uuid/uuid.dart';

import '../domain/category_models.dart';
import '../storage/hive_service.dart';
import '../utils/date_keys.dart';

class MigrationRunner {
  static const int currentVersion = 1;
  static final _uuid = const Uuid();

  static Future<void> run() async {
    final meta = HiveService.readAppMeta() ?? {};
    final version = meta['migrationVersion'] as int? ?? 0;

    if (version >= currentVersion) {
      await _ensureBuiltInCategories(meta);
      return;
    }

    if (version < 1) {
      await _migrationV1(meta);
    }
  }

  static Future<void> _ensureBuiltInCategories(Map<String, dynamic> meta) async {
    final existing = HiveService.readCategories().map(Category.fromMap).toList();
    final builtInMap = <String, String>{};
    final now = DateTime.now().millisecondsSinceEpoch;

    final defaults = [
      const CategorySeed(
        key: 'diet',
        title: 'Diet',
        unit: 'kcal',
        colorHex: '#FF8C42',
        iconCodePoint: 0xe56c,
        valueType: CategoryValueType.numeric,
      ),
      const CategorySeed(
        key: 'workout',
        title: 'Workout',
        unit: 'min',
        colorHex: '#4CAF50',
        iconCodePoint: 0xe3af,
        valueType: CategoryValueType.numeric,
      ),
      const CategorySeed(
        key: 'finance',
        title: 'Finance',
        unit: '₺',
        colorHex: '#2D9CDB',
        iconCodePoint: 0xe263,
        valueType: CategoryValueType.numeric,
      ),
      const CategorySeed(
        key: 'nutrition',
        title: 'Nutrition',
        unit: 'g',
        colorHex: '#9B51E0',
        iconCodePoint: 0xe56c,
        valueType: CategoryValueType.numeric,
      ),
    ];

    for (final seed in defaults) {
      final match = existing.firstWhere(
        (c) => c.title.toLowerCase() == seed.title.toLowerCase(),
        orElse: () => Category(
          id: '',
          title: '',
          unit: '',
          colorHex: '#000000',
          iconCodePoint: 0,
          iconFontFamily: 'MaterialIcons',
          valueType: CategoryValueType.boolean,
          isActive: true,
          isDeleted: false,
          orderIndex: 0,
          createdAtEpochMs: 0,
          updatedAtEpochMs: 0,
        ),
      );

      if (match.id.isNotEmpty) {
        builtInMap[seed.key] = match.id;
        if (match.valueType != seed.valueType || !match.isActive) {
          final updated = Category(
            id: match.id,
            title: match.title,
            unit: match.unit,
            colorHex: match.colorHex,
            iconCodePoint: match.iconCodePoint,
            iconFontFamily: match.iconFontFamily,
            valueType: seed.valueType,
            isActive: true,
            isDeleted: match.isDeleted,
            orderIndex: match.orderIndex,
            createdAtEpochMs: match.createdAtEpochMs,
            updatedAtEpochMs: now,
          );
          await HiveService.writeCategory(match.id, updated.toMap());
        }
        continue;
      }

      final id = _uuid.v4();
      builtInMap[seed.key] = id;
      final category = Category(
        id: id,
        title: seed.title,
        unit: seed.unit,
        colorHex: seed.colorHex,
        iconCodePoint: seed.iconCodePoint,
        iconFontFamily: 'MaterialIcons',
        valueType: seed.valueType,
        isActive: true,
        isDeleted: false,
        orderIndex: 0,
        createdAtEpochMs: now,
        updatedAtEpochMs: now,
      );
      await HiveService.writeCategory(id, category.toMap());
      existing.add(category);
    }

    await HiveService.writeAppMeta({
      ...meta,
      'builtInCategoryMap': builtInMap,
      'migrationVersion': meta['migrationVersion'] ?? 0,
    });
  }

  static Future<void> _migrationV1(Map<String, dynamic> meta) async {
    await _ensureBuiltInCategories(meta);
    final refreshedMeta = HiveService.readAppMeta() ?? meta;
    final builtInMap =
        Map<String, dynamic>.from(refreshedMeta['builtInCategoryMap'] ?? {});

    final legacyBox = await HiveService.openLegacyDailyBox();
    final deviceId = await HiveService.getOrCreateDeviceId();
    final entriesToWrite = <String, Map<String, dynamic>>{};
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    for (final key in legacyBox.keys) {
      final dateKey = key.toString();
      final raw = legacyBox.get(key);
      if (raw is! Map) continue;
      final day = Map<String, dynamic>.from(raw);
      final date = dateFromKey(dateKey);
      final dateEpochMs =
          DateTime(date.year, date.month, date.day).millisecondsSinceEpoch;

      final gym = (day['gym'] as bool?) ?? false;
      final diet = (day['diet'] as bool?) ?? false;
      final finance = (day['finance'] as bool?) ?? false;

      final mappings = <String, bool>{
        'workout': gym,
        'diet': diet,
        'finance': finance,
      };

      for (final entry in mappings.entries) {
        if (!entry.value) continue;
        final categoryId = builtInMap[entry.key]?.toString();
        if (categoryId == null) continue;

        final id = _uuid.v4();
        final model = CategoryEntry(
          id: id,
          categoryId: categoryId,
          dateKey: dateKey,
          dateEpochMs: dateEpochMs,
          value: 1.0,
          note: null,
          source: 'migration',
          createdAtEpochMs: nowMs,
          updatedAtEpochMs: nowMs,
          deviceId: deviceId,
          isDeleted: false,
        );
        entriesToWrite[id] = model.toMap();
      }
    }

    try {
      for (final entry in entriesToWrite.entries) {
        await HiveService.writeCategoryEntry(entry.key, entry.value);
      }
      await legacyBox.clear();
      await HiveService.writeAppMeta({
        ...refreshedMeta,
        'migrationVersion': 1,
      });
    } catch (e) {
      // Do not bump version if migration failed.
      rethrow;
    }
  }
}

class CategorySeed {
  final String key;
  final String title;
  final String unit;
  final String colorHex;
  final int iconCodePoint;
  final CategoryValueType valueType;

  const CategorySeed({
    required this.key,
    required this.title,
    required this.unit,
    required this.colorHex,
    required this.iconCodePoint,
    required this.valueType,
  });
}
