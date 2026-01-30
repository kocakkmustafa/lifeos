class Category {
  final String id;
  final String title;
  final String unit;
  final String colorHex; // e.g. #FF6B6B
  final int iconCodePoint; // Material icon codePoint
  final String iconFontFamily;
  final CategoryValueType valueType;
  final bool isActive;
  final bool isDeleted;
  final int orderIndex;
  final String? deviceId;
  final int createdAtEpochMs;
  final int updatedAtEpochMs;

  const Category({
    required this.id,
    required this.title,
    required this.unit,
    required this.colorHex,
    required this.iconCodePoint,
    required this.iconFontFamily,
    required this.valueType,
    required this.isActive,
    required this.isDeleted,
    required this.orderIndex,
    this.deviceId,
    required this.createdAtEpochMs,
    required this.updatedAtEpochMs,
  });

  factory Category.fromMap(Map<String, dynamic> map) {
    final valueTypeRaw = map['valueType']?.toString() ?? 'boolean';
    final valueType = CategoryValueType.values.firstWhere(
      (v) => v.name == valueTypeRaw,
      orElse: () => CategoryValueType.boolean,
    );
    return Category(
      id: map['id'] as String,
      title: map['title'] as String,
      unit: map['unit'] as String,
      colorHex: map['colorHex'] as String? ?? '#5B8DEF',
      iconCodePoint: map['iconCodePoint'] as int? ?? 0xe3af, // Icons.category
      iconFontFamily: map['iconFontFamily'] as String? ?? 'MaterialIcons',
      valueType: valueType,
      isActive: map['isActive'] as bool? ?? true,
      isDeleted: map['isDeleted'] as bool? ?? false,
      orderIndex: map['orderIndex'] as int? ?? 0,
      deviceId: map['deviceId'] as String?,
      createdAtEpochMs: map['createdAtEpochMs'] as int? ?? 0,
      updatedAtEpochMs: map['updatedAtEpochMs'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'unit': unit,
      'colorHex': colorHex,
      'iconCodePoint': iconCodePoint,
      'iconFontFamily': iconFontFamily,
      'valueType': valueType.name,
      'isActive': isActive,
      'isDeleted': isDeleted,
      'orderIndex': orderIndex,
      'deviceId': deviceId,
      'createdAtEpochMs': createdAtEpochMs,
      'updatedAtEpochMs': updatedAtEpochMs,
    };
  }
}

class CategoryEntry {
  final String id;
  final String categoryId;
  final String dateKey; // yyyy-MM-dd
  final int dateEpochMs;
  final double value;
  final String? note;
  final String? source;
  final int createdAtEpochMs;
  final int updatedAtEpochMs;
  final String? deviceId;
  final bool isDeleted;

  const CategoryEntry({
    required this.id,
    required this.categoryId,
    required this.dateKey,
    required this.dateEpochMs,
    required this.value,
    this.note,
    this.source,
    required this.createdAtEpochMs,
    required this.updatedAtEpochMs,
    this.deviceId,
    required this.isDeleted,
  });

  factory CategoryEntry.fromMap(Map<String, dynamic> map) {
    return CategoryEntry(
      id: map['id'] as String,
      categoryId: map['categoryId'] as String,
      dateKey: map['dateKey'] as String,
      dateEpochMs: map['dateEpochMs'] as int? ?? 0,
      value: (map['value'] as num?)?.toDouble() ?? 0,
      note: map['note'] as String?,
      source: map['source'] as String?,
      createdAtEpochMs: map['createdAtEpochMs'] as int? ?? 0,
      updatedAtEpochMs: map['updatedAtEpochMs'] as int? ?? map['createdAtEpochMs'] as int? ?? 0,
      deviceId: map['deviceId'] as String?,
      isDeleted: map['isDeleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'categoryId': categoryId,
      'dateKey': dateKey,
      'dateEpochMs': dateEpochMs,
      'value': value,
      'note': note,
      'source': source,
      'createdAtEpochMs': createdAtEpochMs,
      'updatedAtEpochMs': updatedAtEpochMs,
      'deviceId': deviceId,
      'isDeleted': isDeleted,
    };
  }
}

enum PlanCadence { daily, weekly, monthly, yearly }

enum CategoryValueType { numeric, boolean }

class CategoryPlan {
  final String id;
  final String categoryId;
  final PlanCadence cadence;
  final String title;
  final String? body;
  final String? deviceId;
  final int createdAtEpochMs;
  final int updatedAtEpochMs;

  const CategoryPlan({
    required this.id,
    required this.categoryId,
    required this.cadence,
    required this.title,
    this.body,
    this.deviceId,
    required this.createdAtEpochMs,
    required this.updatedAtEpochMs,
  });

  factory CategoryPlan.fromMap(Map<String, dynamic> map) {
    final cadenceRaw = map['cadence']?.toString() ?? 'daily';
    final cadence = PlanCadence.values.firstWhere(
      (c) => c.name == cadenceRaw,
      orElse: () => PlanCadence.daily,
    );
    return CategoryPlan(
      id: map['id'] as String,
      categoryId: map['categoryId'] as String,
      cadence: cadence,
      title: map['title'] as String,
      body: map['body'] as String?,
      deviceId: map['deviceId'] as String?,
      createdAtEpochMs: map['createdAtEpochMs'] as int? ?? 0,
      updatedAtEpochMs: map['updatedAtEpochMs'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'categoryId': categoryId,
      'cadence': cadence.name,
      'title': title,
      'body': body,
      'deviceId': deviceId,
      'createdAtEpochMs': createdAtEpochMs,
      'updatedAtEpochMs': updatedAtEpochMs,
    };
  }
}
