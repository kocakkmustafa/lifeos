/// Data models for the AI Entry Hook pipeline.
///
/// Flow: JournalInput → AiParseService → AiParseResult → AiEntryApplyService
library;

// ── Input ─────────────────────────────────────────────────────────────

class AiInput {
  final String sourceType; // text | audio_transcript | photo_caption
  final String rawText;
  final DateTime createdAt;
  final String localId;

  /// The local reference day is disclosed together with the selected text.
  /// It is never hidden device history or a timezone inferred by the provider.
  String get gatewayText =>
      'Local reference date: ${createdAt.toLocal().toIso8601String().substring(0, 10)}\n\n$rawText';

  const AiInput({
    required this.sourceType,
    required this.rawText,
    required this.createdAt,
    required this.localId,
  });
}

// ── Parse Result ──────────────────────────────────────────────────────

class AiParseResult {
  final double confidence; // 0..1
  final List<AiAction> actions;

  const AiParseResult({required this.confidence, required this.actions});

  factory AiParseResult.fromJson(Map<String, dynamic> json) {
    final confidence = (json['confidence'] as num?)?.toDouble() ?? 0.0;
    final actionsJson = json['actions'] as List<dynamic>? ?? [];
    final actions = actionsJson
        .map((a) => AiAction.fromJson(a as Map<String, dynamic>))
        .toList();
    return AiParseResult(confidence: confidence, actions: actions);
  }

  bool get needsConfirmation =>
      confidence < 0.6 || actions.any((a) => a.type == 'unknown');
}

// ── Action (discriminated union via type field) ───────────────────────

class AiAction {
  final String
  type; // health_log | education_log | finance_tx | life_alignment | unknown
  final String date;
  final Map<String, dynamic> data;

  const AiAction({required this.type, required this.date, required this.data});

  factory AiAction.fromJson(Map<String, dynamic> json) {
    return AiAction(
      type: json['type'] as String? ?? 'unknown',
      date: json['date'] as String? ?? '',
      data: Map<String, dynamic>.from(json),
    );
  }

  // Health getters
  int? get calories => data['calories'] as int?;
  int? get proteinG => data['protein_g'] as int?;
  int? get carbsG => data['carbs_g'] as int?;
  int? get fatsG => data['fats_g'] as int?;
  int? get waterMl => data['water_ml'] as int?;
  double? get sleepHours => (data['sleep_hours'] as num?)?.toDouble();
  int? get cardioMinutes => data['cardio_minutes'] as int?;
  bool? get workoutCompleted => data['workout_completed'] as bool?;
  bool? get stretchCompleted => data['stretch_completed'] as bool?;

  // Education getters
  String? get courseName => data['course_name'] as String?;

  /// Model çıktısı `25`, `25.0` ya da bozuk (`NaN`/sonsuz/metin) gelebilir;
  /// yalnız sonlu sayı tam dakikaya çevrilir, gerisi `null` (uygulanmaz).
  int? get minutesStudied {
    final v = data['minutes_studied'];
    if (v is int) return v;
    if (v is double && v.isFinite) return v.round();
    return null;
  }

  // Finance getters
  String? get txType => data['tx_type'] as String?;
  double? get amount => (data['amount'] as num?)?.toDouble();
  String? get category => data['category'] as String?;

  // Life getters
  int? get alignmentScore => data['alignment_score'] as int?;

  // Unknown
  String? get reason => data['reason'] as String?;

  String get note => data['note'] as String? ?? '';

  // The user-facing summary is localized at the render site
  // (aiActionSummary in ai_confirmation_sheet.dart).
}
