import 'package:lifeos/core/storage/hive_service.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// OKR (Objectives & Key Results) Framework service.
///
/// Based on John Doerr's "Measure What Matters" methodology.
/// References:
/// - Doerr, J. (2018). Measure What Matters: How Google, Bono, and the Gates Foundation
///   Rock the World with OKRs. New York: Portfolio.
///
/// OKR Structure:
/// - Objective: Qualitative, inspirational, time-bound (quarterly)
/// - Key Results: 3-5 per objective, measurable, with target values
/// - Scoring: 0.0 to 1.0 (0.7 = target successfully met)
class OKRService {
  const OKRService();

  // ─── OKR Lifecycle ────────────────────────────────────────────────────

  /// Create a new OKR cycle (quarterly)
  Future<void> createOKRCycle(OKRCycle cycle) async {
    final meta = HiveService.readAppMeta() ?? {};
    final cycles = _readCycles(meta);

    cycles[cycle.id] = cycle.toMap();

    await HiveService.writeAppMeta({
      ...meta,
      'okrCycles': cycles,
    });
  }

  /// Get current (active) OKR cycle
  OKRCycle? getCurrentCycle() {
    final meta = HiveService.readAppMeta() ?? {};
    final cycles = _readCycles(meta);

    final now = DateTime.now();
    for (final cycle in cycles.values) {
      final cycleMap = cycle as Map<String, dynamic>;
      final startDate = DateTime.parse(cycleMap['startDate'] as String);
      final endDate = DateTime.parse(cycleMap['endDate'] as String);

      if (now.isAfter(startDate) && now.isBefore(endDate)) {
        return OKRCycle.fromMap(cycleMap);
      }
    }

    return null;
  }

  /// Get OKR cycle by ID
  OKRCycle? getCycleById(String cycleId) {
    final meta = HiveService.readAppMeta() ?? {};
    final cycles = _readCycles(meta);

    final data = cycles[cycleId];
    return data != null ? OKRCycle.fromMap(data) : null;
  }

  /// Get all OKR cycles
  List<OKRCycle> getAllCycles() {
    final meta = HiveService.readAppMeta() ?? {};
    final cycles = _readCycles(meta);

    return cycles.values
        .map((c) => OKRCycle.fromMap(c))
        .toList()
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
  }

  // ─── Objective Management ───────────────────────────────────────────

  /// Add objective to current cycle
  Future<void> addObjective(Objective objective) async {
    final meta = HiveService.readAppMeta() ?? {};
    final objectives = _readObjectives(meta);

    objectives[objective.id] = objective.toMap();

    await HiveService.writeAppMeta({
      ...meta,
      'okrObjectives': objectives,
    });
  }

  /// Get objectives for a specific cycle
  List<Objective> getObjectivesForCycle(String cycleId) {
    final meta = HiveService.readAppMeta() ?? {};
    final objectives = _readObjectives(meta);

    final result = <Objective>[];
    for (final data in objectives.values) {
      final obj = Objective.fromMap(data);
      if (obj.cycleId == cycleId) {
        result.add(obj);
      }
    }

    return result;
  }

  /// Update objective
  Future<void> updateObjective(Objective objective) async {
    final meta = HiveService.readAppMeta() ?? {};
    final objectives = _readObjectives(meta);

    objectives[objective.id] = objective.toMap();

    await HiveService.writeAppMeta({
      ...meta,
      'okrObjectives': objectives,
    });
  }

  // ─── Key Results Management ─────────────────────────────────────────

  /// Add key result to objective
  Future<void> addKeyResult(KeyResult kr) async {
    final meta = HiveService.readAppMeta() ?? {};
    final keyResults = _readKeyResults(meta);

    keyResults[kr.id] = kr.toMap();

    await HiveService.writeAppMeta({
      ...meta,
      'okrKeyResults': keyResults,
    });
  }

  /// Get key results for an objective
  List<KeyResult> getKeyResultsForObjective(String objectiveId) {
    final meta = HiveService.readAppMeta() ?? {};
    final keyResults = _readKeyResults(meta);

    final result = <KeyResult>[];
    for (final data in keyResults.values) {
      final kr = KeyResult.fromMap(data);
      if (kr.objectiveId == objectiveId) {
        result.add(kr);
      }
    }

    return result;
  }

  /// Update key result
  Future<void> updateKeyResult(KeyResult kr) async {
    final meta = HiveService.readAppMeta() ?? {};
    final keyResults = _readKeyResults(meta);

    keyResults[kr.id] = kr.toMap();

    await HiveService.writeAppMeta({
      ...meta,
      'okrKeyResults': keyResults,
    });
  }

  // ─── Scoring & Progress ────────────────────────────────────────────

  /// Score a key result (0.0 - 1.0)
  /// 0.0 = No progress, 0.7 = Target met, 1.0 = Exceeded
  Future<void> scoreKeyResult(String krId, double score) async {
    final meta = HiveService.readAppMeta() ?? {};
    final keyResults = _readKeyResults(meta);

    final data = keyResults[krId];
    if (data != null) {
      final kr = KeyResult.fromMap(data);
      final updated = kr.copyWith(score: score);
      keyResults[krId] = updated.toMap();

      await HiveService.writeAppMeta({
        ...meta,
        'okrKeyResults': keyResults,
      });
    }
  }

  /// Calculate objective score (average of key results)
  double calculateObjectiveScore(String objectiveId) {
    final keyResults = getKeyResultsForObjective(objectiveId);
    if (keyResults.isEmpty) return 0.0;

    final totalScore = keyResults.fold<double>(0, (sum, kr) => sum + kr.score);
    return totalScore / keyResults.length;
  }

  /// Calculate cycle score (average of objectives)
  double calculateCycleScore(String cycleId) {
    final objectives = getObjectivesForCycle(cycleId);
    if (objectives.isEmpty) return 0.0;

    final scores =
        objectives.map((obj) => calculateObjectiveScore(obj.id)).toList();
    return scores.fold(0.0, (a, b) => a + b) / scores.length;
  }

  // ─── Health Check & Progress Tracking ───────────────────────────────

  /// OKR Health check: confidence level, status
  OKRHealthCheck getHealthCheck(String krId) {
    final meta = HiveService.readAppMeta() ?? {};
    final healthChecks = _readHealthChecks(meta);

    final data = healthChecks[krId];
    if (data != null) {
      return OKRHealthCheck.fromMap(data);
    }

    return OKRHealthCheck(
      keyResultId: krId,
      confidenceLevel: 50,
      status: 'on_track',
      notes: '',
      lastUpdated: DateTime.now(),
    );
  }

  /// Update health check
  Future<void> updateHealthCheck(OKRHealthCheck check) async {
    final meta = HiveService.readAppMeta() ?? {};
    final healthChecks = _readHealthChecks(meta);

    healthChecks[check.keyResultId] = check.toMap();

    await HiveService.writeAppMeta({
      ...meta,
      'okrHealthChecks': healthChecks,
    });
  }

  /// Get health check summary for objective
  Map<String, dynamic> getObjectiveHealthSummary(String objectiveId) {
    final keyResults = getKeyResultsForObjective(objectiveId);

    int onTrack = 0;
    int atRisk = 0;
    int offTrack = 0;
    double avgConfidence = 0;

    for (final kr in keyResults) {
      final health = getHealthCheck(kr.id);
      avgConfidence += health.confidenceLevel;

      switch (health.status) {
        case 'on_track':
          onTrack++;
        case 'at_risk':
          atRisk++;
        case 'off_track':
          offTrack++;
      }
    }

    if (keyResults.isNotEmpty) {
      avgConfidence /= keyResults.length;
    }

    return {
      'onTrack': onTrack,
      'atRisk': atRisk,
      'offTrack': offTrack,
      'avgConfidence': avgConfidence,
      'totalKeyResults': keyResults.length,
    };
  }

  // ─── Auto-link to LifeOS Metrics ───────────────────────────────────

  /// Suggest auto-linking based on metric type
  Future<void> autoLinkMetric({
    required String keyResultId,
    required String metricType, // health, finance, education, habit
    required String metricName,
  }) async {
    final meta = HiveService.readAppMeta() ?? {};
    final links = _readMetricLinks(meta);

    final linkId = _uuid.v4();
    links[linkId] = {
      'keyResultId': keyResultId,
      'metricType': metricType,
      'metricName': metricName,
      'linkedAt': DateTime.now().toIso8601String(),
    };

    await HiveService.writeAppMeta({
      ...meta,
      'okrMetricLinks': links,
    });
  }

  /// Get linked metrics for a key result
  List<MetricLink> getLinkedMetrics(String keyResultId) {
    final meta = HiveService.readAppMeta() ?? {};
    final links = _readMetricLinks(meta);

    final result = <MetricLink>[];
    for (final data in links.values) {
      if (data['keyResultId'] == keyResultId) {
        result.add(MetricLink.fromMap(data));
      }
    }

    return result;
  }

  // ─── Quarter Planning Helpers ───────────────────────────────────────

  /// Generate quarterly date range
  static ({DateTime start, DateTime end}) getQuarterDates(int quarter) {
    final now = DateTime.now();
    final year = now.month <= 3 ? now.year : now.year + 1;

    late DateTime start, end;

    switch (quarter) {
      case 1:
        start = DateTime(year, 1, 1);
        end = DateTime(year, 3, 31);
      case 2:
        start = DateTime(year, 4, 1);
        end = DateTime(year, 6, 30);
      case 3:
        start = DateTime(year, 7, 1);
        end = DateTime(year, 9, 30);
      case 4:
        start = DateTime(year, 10, 1);
        end = DateTime(year, 12, 31);
      default:
        throw ArgumentError('Quarter must be 1-4');
    }

    return (start: start, end: end);
  }

  /// Translate OKR status
  static String translateStatusTr(String status) {
    return switch (status) {
      'on_track' => 'Hedefi Takip Ediyor',
      'at_risk' => 'Risk Altında',
      'off_track' => 'Hedeften Sapıyor',
      _ => status,
    };
  }

  // ─── Helper Methods ────────────────────────────────────────────────

  Map<String, Map<String, dynamic>> _readCycles(Map<String, dynamic> meta) {
    try {
      final raw = meta['okrCycles'] as Map<dynamic, dynamic>? ?? {};
      return raw.map((k, v) =>
          MapEntry(k.toString(), Map<String, dynamic>.from(v as Map)));
    } catch (_) {
      return {};
    }
  }

  Map<String, Map<String, dynamic>> _readObjectives(
      Map<String, dynamic> meta) {
    try {
      final raw = meta['okrObjectives'] as Map<dynamic, dynamic>? ?? {};
      return raw.map((k, v) =>
          MapEntry(k.toString(), Map<String, dynamic>.from(v as Map)));
    } catch (_) {
      return {};
    }
  }

  Map<String, Map<String, dynamic>> _readKeyResults(
      Map<String, dynamic> meta) {
    try {
      final raw = meta['okrKeyResults'] as Map<dynamic, dynamic>? ?? {};
      return raw.map((k, v) =>
          MapEntry(k.toString(), Map<String, dynamic>.from(v as Map)));
    } catch (_) {
      return {};
    }
  }

  Map<String, Map<String, dynamic>> _readHealthChecks(
      Map<String, dynamic> meta) {
    try {
      final raw = meta['okrHealthChecks'] as Map<dynamic, dynamic>? ?? {};
      return raw.map((k, v) =>
          MapEntry(k.toString(), Map<String, dynamic>.from(v as Map)));
    } catch (_) {
      return {};
    }
  }

  Map<String, Map<String, dynamic>> _readMetricLinks(
      Map<String, dynamic> meta) {
    try {
      final raw = meta['okrMetricLinks'] as Map<dynamic, dynamic>? ?? {};
      return raw.map((k, v) =>
          MapEntry(k.toString(), Map<String, dynamic>.from(v as Map)));
    } catch (_) {
      return {};
    }
  }
}

// ─── Data Models ────────────────────────────────────────────────────────

class OKRCycle {
  final String id;
  final String name; // e.g., "Q2 2026"
  final DateTime startDate;
  final DateTime endDate;
  final String? notes;
  final bool isActive;

  OKRCycle({
    String? id,
    required this.name,
    required this.startDate,
    required this.endDate,
    this.notes,
    this.isActive = true,
  }) : id = id ?? _uuid.v4();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'notes': notes,
        'isActive': isActive,
      };

  factory OKRCycle.fromMap(Map<String, dynamic> map) => OKRCycle(
        id: map['id'] as String,
        name: map['name'] as String? ?? '',
        startDate: DateTime.parse(map['startDate'] as String),
        endDate: DateTime.parse(map['endDate'] as String),
        notes: map['notes'] as String?,
        isActive: map['isActive'] as bool? ?? true,
      );
}

class Objective {
  final String id;
  final String cycleId;
  final String title; // Qualitative, inspirational
  final String? description;
  final DateTime createdAt;
  final bool isCompleted;

  Objective({
    String? id,
    required this.cycleId,
    required this.title,
    this.description,
    DateTime? createdAt,
    this.isCompleted = false,
  })  : id = id ?? _uuid.v4(),
        createdAt = createdAt ?? DateTime.now();

  Objective copyWith({
    String? cycleId,
    String? title,
    String? description,
    bool? isCompleted,
  }) =>
      Objective(
        id: id,
        cycleId: cycleId ?? this.cycleId,
        title: title ?? this.title,
        description: description ?? this.description,
        createdAt: createdAt,
        isCompleted: isCompleted ?? this.isCompleted,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'cycleId': cycleId,
        'title': title,
        'description': description,
        'createdAt': createdAt.toIso8601String(),
        'isCompleted': isCompleted,
      };

  factory Objective.fromMap(Map<String, dynamic> map) => Objective(
        id: map['id'] as String,
        cycleId: map['cycleId'] as String,
        title: map['title'] as String? ?? '',
        description: map['description'] as String?,
        createdAt: map['createdAt'] != null
            ? DateTime.parse(map['createdAt'] as String)
            : DateTime.now(),
        isCompleted: map['isCompleted'] as bool? ?? false,
      );
}

class KeyResult {
  final String id;
  final String objectiveId;
  final String description; // Measurable
  final double targetValue;
  final double currentValue;
  final double score; // 0.0 - 1.0
  final String unit; // e.g., "kg", "%", "count"
  final DateTime createdAt;

  KeyResult({
    String? id,
    required this.objectiveId,
    required this.description,
    required this.targetValue,
    this.currentValue = 0,
    this.score = 0.0,
    this.unit = '',
    DateTime? createdAt,
  })  : id = id ?? _uuid.v4(),
        createdAt = createdAt ?? DateTime.now();

  KeyResult copyWith({
    String? objectiveId,
    String? description,
    double? targetValue,
    double? currentValue,
    double? score,
    String? unit,
  }) =>
      KeyResult(
        id: id,
        objectiveId: objectiveId ?? this.objectiveId,
        description: description ?? this.description,
        targetValue: targetValue ?? this.targetValue,
        currentValue: currentValue ?? this.currentValue,
        score: score ?? this.score,
        unit: unit ?? this.unit,
        createdAt: createdAt,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'objectiveId': objectiveId,
        'description': description,
        'targetValue': targetValue,
        'currentValue': currentValue,
        'score': score,
        'unit': unit,
        'createdAt': createdAt.toIso8601String(),
      };

  factory KeyResult.fromMap(Map<String, dynamic> map) => KeyResult(
        id: map['id'] as String,
        objectiveId: map['objectiveId'] as String,
        description: map['description'] as String? ?? '',
        targetValue: (map['targetValue'] as num?)?.toDouble() ?? 0.0,
        currentValue: (map['currentValue'] as num?)?.toDouble() ?? 0.0,
        score: (map['score'] as num?)?.toDouble() ?? 0.0,
        unit: map['unit'] as String? ?? '',
        createdAt: map['createdAt'] != null
            ? DateTime.parse(map['createdAt'] as String)
            : DateTime.now(),
      );
}

class OKRHealthCheck {
  final String keyResultId;
  final int confidenceLevel; // 0-100
  final String status; // on_track, at_risk, off_track
  final String notes;
  final DateTime lastUpdated;

  OKRHealthCheck({
    required this.keyResultId,
    this.confidenceLevel = 50,
    this.status = 'on_track',
    this.notes = '',
    required this.lastUpdated,
  });

  Map<String, dynamic> toMap() => {
        'keyResultId': keyResultId,
        'confidenceLevel': confidenceLevel,
        'status': status,
        'notes': notes,
        'lastUpdated': lastUpdated.toIso8601String(),
      };

  factory OKRHealthCheck.fromMap(Map<String, dynamic> map) => OKRHealthCheck(
        keyResultId: map['keyResultId'] as String,
        confidenceLevel: map['confidenceLevel'] as int? ?? 50,
        status: map['status'] as String? ?? 'on_track',
        notes: map['notes'] as String? ?? '',
        lastUpdated: map['lastUpdated'] != null
            ? DateTime.parse(map['lastUpdated'] as String)
            : DateTime.now(),
      );
}

class MetricLink {
  final String keyResultId;
  final String metricType;
  final String metricName;
  final DateTime linkedAt;

  MetricLink({
    required this.keyResultId,
    required this.metricType,
    required this.metricName,
    required this.linkedAt,
  });

  Map<String, dynamic> toMap() => {
        'keyResultId': keyResultId,
        'metricType': metricType,
        'metricName': metricName,
        'linkedAt': linkedAt.toIso8601String(),
      };

  factory MetricLink.fromMap(Map<String, dynamic> map) => MetricLink(
        keyResultId: map['keyResultId'] as String,
        metricType: map['metricType'] as String? ?? '',
        metricName: map['metricName'] as String? ?? '',
        linkedAt: map['linkedAt'] != null
            ? DateTime.parse(map['linkedAt'] as String)
            : DateTime.now(),
      );
}
