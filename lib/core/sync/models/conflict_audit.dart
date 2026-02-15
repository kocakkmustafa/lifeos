import 'package:uuid/uuid.dart';

class FieldDiff {
  final String field;
  final Object? localValue;
  final Object? remoteValue;
  final Object? mergedValue;
  final String resolvedBy;

  const FieldDiff({
    required this.field,
    required this.localValue,
    required this.remoteValue,
    required this.mergedValue,
    required this.resolvedBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'field': field,
      'local': localValue,
      'remote': remoteValue,
      'merged': mergedValue,
      'resolvedBy': resolvedBy,
    };
  }
}

class ConflictAudit {
  ConflictAudit({
    String? id,
    required this.entityId,
    required this.detectedAtIso,
    required this.localUpdatedAtIso,
    required this.remoteUpdatedAtIso,
    required this.strategyUsed,
    required this.fieldDiffs,
    required this.chosenSide,
    required this.localSnapshot,
    required this.remoteSnapshot,
    required this.mergedSnapshot,
    required this.needsReview,
  }) : id = id ?? const Uuid().v4();

  final String id;
  final String entityId;
  final String detectedAtIso;
  final String? localUpdatedAtIso;
  final String? remoteUpdatedAtIso;
  final String strategyUsed;
  final List<FieldDiff> fieldDiffs;
  final String chosenSide;
  final Map<String, dynamic> localSnapshot;
  final Map<String, dynamic> remoteSnapshot;
  final Map<String, dynamic> mergedSnapshot;
  final bool needsReview;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'entityType': 'entry',
      'entityId': entityId,
      'detectedAt': detectedAtIso,
      'localUpdatedAt': localUpdatedAtIso,
      'remoteUpdatedAt': remoteUpdatedAtIso,
      'strategyUsed': strategyUsed,
      'fieldDiffs': fieldDiffs.map((d) => d.toMap()).toList(),
      'chosenSide': chosenSide,
      'localSnapshot': localSnapshot,
      'remoteSnapshot': remoteSnapshot,
      'mergedSnapshot': mergedSnapshot,
      'needsReview': needsReview,
    };
  }
}
