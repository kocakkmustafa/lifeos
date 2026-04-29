import 'package:flutter/material.dart';

/// Flow State Channel based on Csikszentmihalyi's 8-Channel Model (1990)
/// Extended with Nakamura & Csikszentmihalyi (2002) refinements
enum FlowChannel {
  flow,
  arousal,
  anxiety,
  worry,
  apathy,
  boredom,
  relaxation,
  control;

  String get label {
    switch (this) {
      case FlowChannel.flow:
        return 'Akış';
      case FlowChannel.arousal:
        return 'Uyarılma';
      case FlowChannel.anxiety:
        return 'Kaygı';
      case FlowChannel.worry:
        return 'Endişe';
      case FlowChannel.apathy:
        return 'İlgisizlik';
      case FlowChannel.boredom:
        return 'Can Sıkıntısı';
      case FlowChannel.relaxation:
        return 'Rahatlama';
      case FlowChannel.control:
        return 'Kontrol';
    }
  }

  String get description {
    switch (this) {
      case FlowChannel.flow:
        return 'Yüksek beceri ve yüksek zorluk — optimal deneyim';
      case FlowChannel.arousal:
        return 'Yüksek zorluk, beceri yetişiyor — akışa yakın';
      case FlowChannel.anxiety:
        return 'Zorluk becerinin çok üstünde — stresli';
      case FlowChannel.worry:
        return 'Orta zorluk, düşük beceri — tedirgin';
      case FlowChannel.apathy:
        return 'Ne zorlayıcı ne de ilgi çekici — en kötü durum';
      case FlowChannel.boredom:
        return 'Beceri yüksek ama zorluk düşük — sıkıcı';
      case FlowChannel.relaxation:
        return 'Düşük zorluk, orta beceri — rahat';
      case FlowChannel.control:
        return 'Yüksek beceri, orta zorluk — konforlu ustalık';
    }
  }

  Color get color {
    switch (this) {
      case FlowChannel.flow:
        return const Color(0xFF4CAF50); // Yeşil
      case FlowChannel.arousal:
        return const Color(0xFFFF9800); // Turuncu
      case FlowChannel.anxiety:
        return const Color(0xFFF44336); // Kırmızı
      case FlowChannel.worry:
        return const Color(0xFFE91E63); // Pembe
      case FlowChannel.apathy:
        return const Color(0xFF9E9E9E); // Gri
      case FlowChannel.boredom:
        return const Color(0xFF607D8B); // Mavi-gri
      case FlowChannel.relaxation:
        return const Color(0xFF8BC34A); // Açık yeşil
      case FlowChannel.control:
        return const Color(0xFF2196F3); // Mavi
    }
  }

  IconData get icon {
    switch (this) {
      case FlowChannel.flow:
        return Icons.auto_awesome;
      case FlowChannel.arousal:
        return Icons.trending_up;
      case FlowChannel.anxiety:
        return Icons.warning_amber;
      case FlowChannel.worry:
        return Icons.sentiment_dissatisfied;
      case FlowChannel.apathy:
        return Icons.sentiment_neutral;
      case FlowChannel.boredom:
        return Icons.hourglass_empty;
      case FlowChannel.relaxation:
        return Icons.spa;
      case FlowChannel.control:
        return Icons.verified;
    }
  }
}

/// A single flow assessment entry captured during or after a focus session.
class FlowEntry {
  final String id;
  final DateTime timestamp;
  final String activityType;
  final double skillLevel; // 1-10 self-reported
  final double challengeLevel; // 1-10 self-reported
  final double concentration; // 1-10
  final double enjoyment; // 1-10
  final bool lostTrackOfTime;
  final int durationMinutes;
  final String? notes;

  const FlowEntry({
    required this.id,
    required this.timestamp,
    required this.activityType,
    required this.skillLevel,
    required this.challengeLevel,
    required this.concentration,
    required this.enjoyment,
    required this.lostTrackOfTime,
    required this.durationMinutes,
    this.notes,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'activityType': activityType,
        'skillLevel': skillLevel,
        'challengeLevel': challengeLevel,
        'concentration': concentration,
        'enjoyment': enjoyment,
        'lostTrackOfTime': lostTrackOfTime,
        'durationMinutes': durationMinutes,
        'notes': notes,
      };

  factory FlowEntry.fromMap(Map<String, dynamic> map) => FlowEntry(
        id: map['id'] as String,
        timestamp: DateTime.parse(map['timestamp'] as String),
        activityType: map['activityType'] as String,
        skillLevel: (map['skillLevel'] as num).toDouble(),
        challengeLevel: (map['challengeLevel'] as num).toDouble(),
        concentration: (map['concentration'] as num).toDouble(),
        enjoyment: (map['enjoyment'] as num).toDouble(),
        lostTrackOfTime: map['lostTrackOfTime'] as bool,
        durationMinutes: map['durationMinutes'] as int,
        notes: map['notes'] as String?,
      );
}

/// Result of a flow state assessment.
class FlowState {
  final FlowChannel channel;
  final double flowScore; // 0-100 composite
  final bool isInFlow;
  final String recommendation; // Turkish
  final Map<String, double> scoreComponents;

  const FlowState({
    required this.channel,
    required this.flowScore,
    required this.isInFlow,
    required this.recommendation,
    required this.scoreComponents,
  });
}

/// Aggregated flow statistics over a period.
class FlowStatistics {
  final int totalFlowMinutes;
  final double flowPercentage;
  final double averageFlowScore;
  final Map<FlowChannel, int> channelDistribution; // minutes per channel
  final int? bestHourOfDay;
  final String? bestActivity;
  final List<double> flowTrend; // weekly averages
  final double personalSkillBaseline;
  final double personalChallengeBaseline;
  final int totalEntries;

  const FlowStatistics({
    required this.totalFlowMinutes,
    required this.flowPercentage,
    required this.averageFlowScore,
    required this.channelDistribution,
    this.bestHourOfDay,
    this.bestActivity,
    required this.flowTrend,
    required this.personalSkillBaseline,
    required this.personalChallengeBaseline,
    required this.totalEntries,
  });
}

/// A pattern/trigger correlated with flow states.
class FlowTrigger {
  final String type; // 'time_of_day', 'activity', 'duration_range'
  final String description; // Turkish
  final double confidence; // 0-1
  final Map<String, dynamic> data;

  const FlowTrigger({
    required this.type,
    required this.description,
    required this.confidence,
    required this.data,
  });
}
