import 'dart:convert';
import 'package:crypto/crypto.dart';

/// Models the JSON stored in `alignment_day.reasons_json`
class AlignmentReason {
  final int plannedCount;
  final int doneCount;
  final int partialCount;
  final int missedCount;
  final int adHocBonusCount;
  final int? selfRatingRaw;
  final String confidence; // 'high', 'medium', 'low'
  final List<String> topPositive;
  final List<String> topNegative;
  final String notes;

  const AlignmentReason({
    required this.plannedCount,
    required this.doneCount,
    required this.partialCount,
    required this.missedCount,
    required this.adHocBonusCount,
    this.selfRatingRaw,
    required this.confidence,
    required this.topPositive,
    required this.topNegative,
    required this.notes,
  });

  Map<String, dynamic> toJson() => {
        'plannedCount': plannedCount,
        'doneCount': doneCount,
        'partialCount': partialCount,
        'missedCount': missedCount,
        'adHocBonusCount': adHocBonusCount,
        if (selfRatingRaw != null) 'selfRatingRaw': selfRatingRaw,
        'confidence': confidence,
        'topPositive': topPositive,
        'topNegative': topNegative,
        'notes': notes,
      };

  factory AlignmentReason.fromJson(Map<String, dynamic> json) {
    return AlignmentReason(
      plannedCount: json['plannedCount'] as int? ?? 0,
      doneCount: json['doneCount'] as int? ?? 0,
      partialCount: json['partialCount'] as int? ?? 0,
      missedCount: json['missedCount'] as int? ?? 0,
      adHocBonusCount: json['adHocBonusCount'] as int? ?? 0,
      selfRatingRaw: json['selfRatingRaw'] as int?,
      confidence: json['confidence'] as String? ?? 'low',
      topPositive: List<String>.from(json['topPositive'] ?? []),
      topNegative: List<String>.from(json['topNegative'] ?? []),
      notes: json['notes'] as String? ?? '',
    );
  }
}

/// The pure computed result ready for the database.
class ComputedAlignmentDay {
  final String dateKey;
  final int overallScore;
  final int routineScore;
  final int? selfScore;
  final double completenessRatio;
  final AlignmentReason reasons;

  const ComputedAlignmentDay({
    required this.dateKey,
    required this.overallScore,
    required this.routineScore,
    this.selfScore,
    required this.completenessRatio,
    required this.reasons,
  });

  /// Deterministic payload checksum to avoid redundant DB writes
  String get sourceHash {
    final payload =
        '${dateKey}_${overallScore}_${routineScore}_${selfScore}_${completenessRatio}_${jsonEncode(reasons.toJson())}';
    return sha256.convert(utf8.encode(payload)).toString();
  }
}
