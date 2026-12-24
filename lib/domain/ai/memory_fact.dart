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

  /// ISO8601 timestamp the fact was soft-deleted. The 30-day purge window
  /// is measured from this. null on a live fact, and on legacy tombstones
  /// written before this field existed (their real deletion time is
  /// unknown; the purge stamps them on first sight).
  final String? deletedAt;

  /// F3.1 — türetilmiş olgu kimliği (ör. içgörü anahtarı). null = kullanıcı
  /// olgusu. Aynı anahtar yeniden türetilince güncellenir; kaynak artık bu
  /// olguyu üretmiyorsa olgu silinir (silme zinciri).
  final String? derivedKey;

  /// Olgunun dayandığı kaynaklar (metrik türleri / kayıt kimlikleri). Kaynak
  /// silinince ondan türeyen olgu da silinir.
  final List<String> sourceRefs;

  /// Hassas kategori: 'health' | 'finance' | 'relationships' (K3: varsayılan
  /// açık, kategori başına kapatılabilir). null = hassas değil.
  final String? sensitive;

  /// İçgörü olguları için yerelleştirilmiş gösterim verisi: gecikme (gün) ve
  /// yön. İçerik ([content]) modele giden kanonik İngilizce cümledir; ekran
  /// kendi dilinde cümleyi bu alanlardan kurar.
  final int? lagDays;
  final bool? positive;

  /// YENİ-61c: tombstone written by cap eviction, not by the user. Not a
  /// rejection: it is hard-purged after the retention window.
  final bool evicted;

  /// YENİ-61c: content-free "rejected" marker of a derived fact. Keeps only
  /// [id], [derivedKey] and the deletion time so the same insight is not
  /// derived again; never shown, never purged, removed by a full wipe.
  final bool rejectionMarker;

  /// L2-099: a relation the numbers carry, offered to the person and not
  /// kept yet. It is not memory: never in a prompt or a notice. A derived
  /// fact without the flag (also every one 1.6.1 wrote) is kept.
  final bool pending;

  /// L2-099: a kept relation the numbers no longer carry. It stays visible
  /// and erasable, marked as such, and is no longer used.
  final bool unsupported;

  bool get isDerived => derivedKey != null;

  /// L2-099: may this fact be used (prompt, notice)? A user's own fact
  /// always; a derived one only when the person kept it and the numbers
  /// still carry it.
  bool get inUse => !deleted && !pending && !unsupported;

  const MemoryFact({
    required this.id,
    required this.content,
    required this.addedAt,
    this.category,
    this.confidence = 1.0,
    this.lastUsedAt,
    this.deleted = false,
    this.deletedAt,
    this.derivedKey,
    this.sourceRefs = const [],
    this.sensitive,
    this.lagDays,
    this.positive,
    this.evicted = false,
    this.rejectionMarker = false,
    this.pending = false,
    this.unsupported = false,
  });

  /// The content-free marker that replaces a rejected derived tombstone.
  MemoryFact toRejectionMarker() {
    final at = deletedAt ?? addedAt;
    return MemoryFact(
      id: id,
      content: '',
      addedAt: at,
      deleted: true,
      deletedAt: at,
      derivedKey: derivedKey,
      // Category label only (no content): switching the category off must
      // still find and delete the marker.
      sensitive: sensitive,
      rejectionMarker: true,
    );
  }

  factory MemoryFact.fromMap(Map<dynamic, dynamic> raw) {
    return MemoryFact(
      id: raw['id'] as String,
      content: raw['content'] as String,
      category: raw['category'] as String?,
      confidence: (raw['confidence'] as num?)?.toDouble() ?? 1.0,
      addedAt: raw['addedAt'] as String,
      lastUsedAt: raw['lastUsedAt'] as String?,
      deleted: (raw['deleted'] as bool?) ?? false,
      deletedAt: raw['deletedAt'] as String?,
      derivedKey: raw['derivedKey'] as String?,
      sourceRefs: [
        for (final r in (raw['sourceRefs'] as List?) ?? const [])
          if (r is String) r,
      ],
      sensitive: raw['sensitive'] as String?,
      lagDays: raw['lagDays'] as int?,
      positive: raw['positive'] as bool?,
      evicted: (raw['evicted'] as bool?) ?? false,
      rejectionMarker: (raw['rejectionMarker'] as bool?) ?? false,
      pending: raw['pending'] == true,
      unsupported: raw['unsupported'] == true,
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
    if (deletedAt != null) 'deletedAt': deletedAt,
    if (derivedKey != null) 'derivedKey': derivedKey,
    if (sourceRefs.isNotEmpty) 'sourceRefs': sourceRefs,
    if (sensitive != null) 'sensitive': sensitive,
    if (lagDays != null) 'lagDays': lagDays,
    if (positive != null) 'positive': positive,
    if (evicted) 'evicted': true,
    if (rejectionMarker) 'rejectionMarker': true,
    if (pending) 'pending': true,
    if (unsupported) 'unsupported': true,
  };

  MemoryFact copyWith({
    String? content,
    String? category,
    double? confidence,
    String? lastUsedAt,
    bool? deleted,
    String? deletedAt,
    bool? evicted,
    bool? pending,
    bool? unsupported,
  }) {
    return MemoryFact(
      id: id,
      content: content ?? this.content,
      category: category ?? this.category,
      confidence: confidence ?? this.confidence,
      addedAt: addedAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      deleted: deleted ?? this.deleted,
      deletedAt: deletedAt ?? this.deletedAt,
      derivedKey: derivedKey,
      sourceRefs: sourceRefs,
      sensitive: sensitive,
      lagDays: lagDays,
      positive: positive,
      evicted: evicted ?? this.evicted,
      rejectionMarker: rejectionMarker,
      pending: pending ?? this.pending,
      unsupported: unsupported ?? this.unsupported,
    );
  }
}
