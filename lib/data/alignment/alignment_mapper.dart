import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:lifeos/domain/alignment/entities/alignment_reason.dart';
import 'package:lifeos/data/database/app_database.dart';

/// Maps domain ComputedAlignmentDay to Drift companion. Only used in data layer.
AlignmentDaysCompanion toAlignmentDaysCompanion(
  String id,
  String dateKey,
  ComputedAlignmentDay day,
) {
  final now = DateTime.now().toUtc();
  return AlignmentDaysCompanion.insert(
    id: id,
    date: dateKey,
    overallScore: day.overallScore,
    routineScore: day.routineScore,
    selfScore: day.selfScore != null
        ? Value(day.selfScore!)
        : const Value.absent(),
    completenessRatio: day.completenessRatio,
    reasonsJson: jsonEncode(day.reasons.toJson()),
    createdAt: now,
    updatedAt: now,
    sourceHash: day.sourceHash,
  );
}
