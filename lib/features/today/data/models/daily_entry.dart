import 'package:uuid/uuid.dart';

// ─── DailyEntry: Unified daily entry for all health trackers ──────
class DailyEntry {
  final String id;
  final DateTime date; // local day bucket (midnight)
  final String module;
  final String trackerType;
  final double value;
  final String? unit;
  final Map<String, dynamic>? meta;
  final String source; // manual, device, ai_estimated
  final DateTime createdAt;

  DailyEntry({
    String? id,
    required this.date,
    this.module = 'health',
    required this.trackerType,
    required this.value,
    this.unit,
    this.meta,
    this.source = 'manual',
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  DateTime get dateBucket => DateTime(date.year, date.month, date.day);

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': dateBucket.toIso8601String(),
        'module': module,
        'trackerType': trackerType,
        'value': value,
        'unit': unit,
        'meta': meta,
        'source': source,
        'createdAt': createdAt.toIso8601String(),
      };

  factory DailyEntry.fromJson(Map<String, dynamic> json) => DailyEntry(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        module: json['module'] as String? ?? 'health',
        trackerType: json['trackerType'] as String,
        value: (json['value'] as num).toDouble(),
        unit: json['unit'] as String?,
        meta: json['meta'] != null
            ? Map<String, dynamic>.from(json['meta'] as Map)
            : null,
        source: json['source'] as String? ?? 'manual',
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
      );

  DailyEntry copyWith({
    double? value,
    String? unit,
    Map<String, dynamic>? meta,
    String? source,
  }) =>
      DailyEntry(
        id: id,
        date: date,
        module: module,
        trackerType: trackerType,
        value: value ?? this.value,
        unit: unit ?? this.unit,
        meta: meta ?? this.meta,
        source: source ?? this.source,
        createdAt: createdAt,
      );
}

// ─── Common tracker type constants ────────────────────────────────
class TrackerTypes {
  TrackerTypes._();

  // Programs
  static const workoutSetDone = 'workout_set_done';
  static const cardioMinutes = 'cardio_minutes';
  static const stretchMinutes = 'stretch_minutes';

  // Diet
  static const dietKcal = 'diet_kcal';

  // Hydration
  static const hydrationMl = 'hydration_ml';

  // Sleep
  static const sleepTstMin = 'sleep_tst_min';
  static const sleepTibMin = 'sleep_tib_min';
  static const sleepSePct = 'sleep_se_pct';
  static const sleepWasoMin = 'sleep_waso_min';
  static const sleepBedtime = 'sleep_bedtime';
  static const sleepWaketime = 'sleep_waketime';

  // Stress
  static const stressScore = 'stress_score';
  static const stressHrvNorm = 'stress_hrv_norm';
  static const stressRhrNorm = 'stress_rhr_norm';
  static const stressSleepNorm = 'stress_sleep_norm';
  static const stressLoadNorm = 'stress_load_norm';
  static const stressTlxNorm = 'stress_tlx_norm';

  // Meds & Supplements
  static const medTaken = 'med_taken';
  static const suppTaken = 'supp_taken';
}

// ─── Source tags ──────────────────────────────────────────────────
class EntrySources {
  EntrySources._();

  static const manual = 'manual';
  static const device = 'device';
  static const aiEstimated = 'ai_estimated';
}
