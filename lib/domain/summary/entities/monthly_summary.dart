import 'dart:convert';
import 'package:flutter/foundation.dart';

/// Monthly summary value entity.
/// Computed purely deterministically from WeeklySummary rows.
@immutable
class MonthlySummary {
  final String id;

  /// Format: YYYY-MM
  final String month;

  /// Aggregated metrics mapped by key.
  final Map<String, dynamic> metrics;

  /// Hash of the input weekly summaries used for caching/skipping.
  final String? sourceWeekHash;

  final DateTime createdAt;
  final DateTime updatedAt;

  const MonthlySummary({
    required this.id,
    required this.month,
    required this.metrics,
    this.sourceWeekHash,
    required this.createdAt,
    required this.updatedAt,
  });

  /// The raw JSON string stored in the database.
  String get metricsJson => jsonEncode(metrics);

  MonthlySummary copyWith({
    String? id,
    String? month,
    Map<String, dynamic>? metrics,
    String? sourceWeekHash,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MonthlySummary(
      id: id ?? this.id,
      month: month ?? this.month,
      metrics: metrics ?? this.metrics,
      sourceWeekHash: sourceWeekHash ?? this.sourceWeekHash,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonthlySummary &&
          other.id == id &&
          other.month == month &&
          other.sourceWeekHash == sourceWeekHash &&
          mapEquals(other.metrics, metrics);

  @override
  int get hashCode =>
      id.hashCode ^ month.hashCode ^ sourceWeekHash.hashCode ^ metrics.hashCode;

  @override
  String toString() {
    return 'MonthlySummary(month: $month, hash: $sourceWeekHash, metrics: ${metrics.length})';
  }
}
