import 'dart:convert';
import 'package:flutter/foundation.dart';

/// Weekly summary value entity.
/// Computed purely deterministically from raw logs.
@immutable
class WeeklySummary {
  final String id;

  /// ISO 8601 YYYY-MM-DD. Always a Monday.
  final String weekStartDate;

  /// ISO 8601 YYYY-MM-DD. Always a Sunday.
  final String weekEndDate;

  /// Deterministic hash of input logs used for caching/skipping recomputes.
  final String? sourceVersionHash;

  /// Aggregated metrics mapped by key.
  final Map<String, dynamic> metrics;

  final DateTime createdAt;
  final DateTime updatedAt;

  const WeeklySummary({
    required this.id,
    required this.weekStartDate,
    required this.weekEndDate,
    this.sourceVersionHash,
    required this.metrics,
    required this.createdAt,
    required this.updatedAt,
  });

  /// The raw JSON string stored in the database.
  String get metricsJson => jsonEncode(metrics);

  WeeklySummary copyWith({
    String? id,
    String? weekStartDate,
    String? weekEndDate,
    String? sourceVersionHash,
    Map<String, dynamic>? metrics,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WeeklySummary(
      id: id ?? this.id,
      weekStartDate: weekStartDate ?? this.weekStartDate,
      weekEndDate: weekEndDate ?? this.weekEndDate,
      sourceVersionHash: sourceVersionHash ?? this.sourceVersionHash,
      metrics: metrics ?? this.metrics,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeeklySummary &&
          other.id == id &&
          other.weekStartDate == weekStartDate &&
          other.sourceVersionHash == sourceVersionHash &&
          mapEquals(other.metrics, metrics);

  @override
  int get hashCode =>
      id.hashCode ^
      weekStartDate.hashCode ^
      sourceVersionHash.hashCode ^
      metrics.hashCode;

  @override
  String toString() {
    return 'WeeklySummary(week: $weekStartDate, hash: $sourceVersionHash, metrics: ${metrics.length})';
  }
}
