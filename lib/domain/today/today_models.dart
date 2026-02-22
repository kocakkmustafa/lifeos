enum Module { health, finance, education, life }
enum TrackerType { number, boolean, duration, scale, checklist, text, money }
enum Aggregation { sum, last, avg, max, min }

class UserPreferencesModel {
  final String id;
  final String weightUnit;
  final String waterUnit;
  final String currencyCode;
  UserPreferencesModel({
    required this.id,
    this.weightUnit = 'kg',
    this.waterUnit = 'ml',
    this.currencyCode = 'TRY',
  });
}

class TodaySection {
  final Module module;
  final List<TodayCard> cards;
  TodaySection({required this.module, required this.cards});
}

class TodayCard {
  final String routineId;
  final String title;
  final String? iconKey;
  final String? themeKey;
  final List<TodayTrackerItem> trackers;
  TodayCard({
    required this.routineId,
    required this.title,
    this.iconKey,
    this.themeKey,
    required this.trackers,
  });
}

class TodayTrackerItem {
  final String trackerKey;
  final TrackerType type;
  final Aggregation aggregation;
  final String? unit;
  final double? targetValue;
  final TodayProgress progress;
  TodayTrackerItem({
    required this.trackerKey,
    required this.type,
    required this.aggregation,
    this.unit,
    this.targetValue,
    required this.progress,
  });
}

class TodayProgress {
  final double? numericValue;
  final int? intValue;
  final bool? boolValue;
  final String? textValue;
  final double percent;
  TodayProgress({
    this.numericValue,
    this.intValue,
    this.boolValue,
    this.textValue,
    required this.percent,
  });
}
