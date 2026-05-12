/// One persisted "fact" the AI Companion remembers about the user — e.g.
/// "User has a peanut allergy", "User's birthday is March 7", "User prefers
/// resistance training to cardio".
///
/// Facts are explicit (added via Settings) or implicit (extracted from
/// journal entries with a confidence score). They're injected into every
/// Gemini prompt up to a token budget so the assistant has continuity
/// across sessions — the moat Replika monetises.
///
/// All fields are primitives so the model serialises cleanly through
/// Hive's `Map` codec (no codegen required).
class MemoryFact {
  final String id;

  /// Short canonical sentence ("Allergic to peanuts.", "Prefers AM workouts.").
  final String content;

  /// Optional category for UI filtering ("health", "preferences", "schedule",
  /// "identity", "relationships", "career").
  final String? category;

  /// 0.0–1.0 — how confident the source was. Explicit user-added facts are 1.0;
  /// AI-extracted facts start at 0.7 and decay if the user contradicts them.
  final double confidence;

  /// ISO8601 timestamp the fact was first recorded.
  final String addedAt;

  /// ISO8601 timestamp the fact was last injected into a prompt — older,
  /// unused facts are evicted first when the cap is reached.
  final String? lastUsedAt;

  /// Soft-delete flag (KVKK / GDPR audit trail — user can delete a fact
  /// without us losing the receipt that they did).
  final bool deleted;

  const MemoryFact({
    required this.id,
    required this.content,
    required this.addedAt,
    this.category,
    this.confidence = 1.0,
    this.lastUsedAt,
    this.deleted = false,
  });

  factory MemoryFact.fromMap(Map<dynamic, dynamic> raw) {
    return MemoryFact(
      id: raw['id'] as String,
      content: raw['content'] as String,
      category: raw['category'] as String?,
      confidence: (raw['confidence'] as num?)?.toDouble() ?? 1.0,
      addedAt: raw['addedAt'] as String,
      lastUsedAt: raw['lastUsedAt'] as String?,
      deleted: (raw['deleted'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'content': content,
        'category': category,
        'confidence': confidence,
        'addedAt': addedAt,
        'lastUsedAt': lastUsedAt,
        'deleted': deleted,
      };

  MemoryFact copyWith({
    String? content,
    String? category,
    double? confidence,
    String? lastUsedAt,
    bool? deleted,
  }) {
    return MemoryFact(
      id: id,
      content: content ?? this.content,
      category: category ?? this.category,
      confidence: confidence ?? this.confidence,
      addedAt: addedAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      deleted: deleted ?? this.deleted,
    );
  }
}
