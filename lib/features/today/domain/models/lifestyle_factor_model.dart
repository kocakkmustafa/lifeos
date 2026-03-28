/// Lifestyle factor model inspired by Whoop's Journal feature.
/// Tracks daily lifestyle behaviors for correlation with health metrics.
class LifestyleFactor {
  final DateTime date;
  final int caffeineCups;
  final double alcoholUnits;
  final int screenTimeMinutes;
  final int outdoorMinutes;
  final int socialInteractions;
  final int stressLevel; // 1-10
  final String? notes;

  const LifestyleFactor({
    required this.date,
    this.caffeineCups = 0,
    this.alcoholUnits = 0,
    this.screenTimeMinutes = 0,
    this.outdoorMinutes = 0,
    this.socialInteractions = 0,
    this.stressLevel = 5,
    this.notes,
  });

  String get dateKey => date.toIso8601String().split('T')[0];

  LifestyleFactor copyWith({
    DateTime? date,
    int? caffeineCups,
    double? alcoholUnits,
    int? screenTimeMinutes,
    int? outdoorMinutes,
    int? socialInteractions,
    int? stressLevel,
    String? notes,
  }) {
    return LifestyleFactor(
      date: date ?? this.date,
      caffeineCups: caffeineCups ?? this.caffeineCups,
      alcoholUnits: alcoholUnits ?? this.alcoholUnits,
      screenTimeMinutes: screenTimeMinutes ?? this.screenTimeMinutes,
      outdoorMinutes: outdoorMinutes ?? this.outdoorMinutes,
      socialInteractions: socialInteractions ?? this.socialInteractions,
      stressLevel: stressLevel ?? this.stressLevel,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'caffeineCups': caffeineCups,
        'alcoholUnits': alcoholUnits,
        'screenTimeMinutes': screenTimeMinutes,
        'outdoorMinutes': outdoorMinutes,
        'socialInteractions': socialInteractions,
        'stressLevel': stressLevel,
        'notes': notes,
      };

  factory LifestyleFactor.fromJson(Map<String, dynamic> json) =>
      LifestyleFactor(
        date: DateTime.parse(json['date'] as String),
        caffeineCups: json['caffeineCups'] as int? ?? 0,
        alcoholUnits: (json['alcoholUnits'] as num?)?.toDouble() ?? 0,
        screenTimeMinutes: json['screenTimeMinutes'] as int? ?? 0,
        outdoorMinutes: json['outdoorMinutes'] as int? ?? 0,
        socialInteractions: json['socialInteractions'] as int? ?? 0,
        stressLevel: json['stressLevel'] as int? ?? 5,
        notes: json['notes'] as String?,
      );

  /// Quick summary string for compact display.
  String get quickSummary {
    final parts = <String>[];
    if (caffeineCups > 0) parts.add('x$caffeineCups');
    if (alcoholUnits > 0) parts.add('x${alcoholUnits.toStringAsFixed(0)}');
    if (screenTimeMinutes > 0) {
      final h = screenTimeMinutes ~/ 60;
      final m = screenTimeMinutes % 60;
      parts.add(h > 0 ? '${h}h${m > 0 ? '${m}m' : ''}' : '${m}m');
    }
    if (outdoorMinutes > 0) parts.add('${outdoorMinutes}m');
    return parts.join(' ');
  }
}
