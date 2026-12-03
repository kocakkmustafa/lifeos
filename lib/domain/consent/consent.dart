/// Kişisel verinin işlenmesi için dört AYRI, geri alınabilir izin (LIFE-155).
///
/// Saf Dart: depolama, ağ ve arayüz yok. Kayıt (metin sürümü, zaman, kapsam)
/// bir [ConsentSnapshot] olarak tutulur; ver / geri çek / yeniden rıza kuralları
/// burada, saklama `lib/core/privacy/` altındadır.
///
/// Hukuk notu (KVKK, LIFE-080): R1–R4 ayrı onay satırlarıdır, toplu "hepsini
/// kabul et" yoktur, "Şimdi değil" cezasızdır (kayıt yazılmaz, izin kapalı
/// kalır). R1 ile R2 ayrı satırdır: sağlık verisi yalnız ikisi birlikte
/// verilince yapay zekâ kapsamına girer.
library;

/// Dört izin. [wire] depolama anahtarıdır; kod adı (R1…R4) hukuk notundaki
/// adlandırmadır.
enum ConsentPurpose {
  /// R1 — metnin yapay zekâ sağlayıcısına aktarılması (sunucuda da kayıtlı).
  aiTransfer(
    code: 'R1',
    wire: 'ai_transfer',
    textVersion: 'ai-text-v2',
    scopeVersion: 1,
    accountBound: true,
  ),

  /// R2 — sağlık verisinin işlenmesi (HealthKit / Health Connect eşitleme ve
  /// sağlık sınıfının yapay zekâya gitmesi için ayrı açık rıza). Sahip
  /// değişimi kararı (c127c4d): kayıt verildiği hesaba bağlıdır; başka hesapta
  /// ya da oturum yokken KAPALI.
  health(
    code: 'R2',
    wire: 'health',
    textVersion: 'health-v1',
    scopeVersion: 1,
    accountBound: true,
  ),

  /// R3 — çökme raporu (Sentry). Sahip değişimi kararı (c127c4d): kayıt
  /// verildiği hesaba bağlıdır; başka hesapta ya da oturum yokken KAPALI.
  crashReport(
    code: 'R3',
    wire: 'crash_report',
    textVersion: 'crash-v1',
    scopeVersion: 1,
    accountBound: true,
  ),

  /// R4 — dış yapay zekâ / MCP erişimi (sunucu tarafında erişim belirteci).
  externalAccess(
    code: 'R4',
    wire: 'external_access',
    textVersion: 'external-v1',
    scopeVersion: 1,
    accountBound: true,
  );

  const ConsentPurpose({
    required this.code,
    required this.wire,
    required this.textVersion,
    required this.scopeVersion,
    required this.accountBound,
  });

  final String code, wire;

  /// Güncel rıza metninin sürümü. Metin değişince BURASI artar; kullanıcıdan
  /// yeniden rıza istenir ([ConsentStatus.needsReconsent]).
  final String textVersion;

  /// İznin kapsam tanımının sürümü (hangi veri / hangi işlem). Kapsam
  /// genişleyince artar; yeniden rıza ister.
  final int scopeVersion;

  /// Kayıt hesaba bağlı mı (sunucuda hesap başına kayıt gerektirenler).
  /// Hesap değişince eski hesabın izni yeni hesaba GEÇMEZ.
  final bool accountBound;

  static ConsentPurpose? fromWire(Object? wire) {
    for (final p in values) {
      if (p.wire == wire) return p;
    }
    return null;
  }
}

/// Sunucunun rıza kaydındaki veri sınıfları (`docs/AI_GATEWAY.md`; PUT `scope`).
enum AiDataClass {
  normal,
  health,
  finance,
  relationships;

  String get wire => name;
}

/// Bir iznin kullanıcıya göre durumu.
enum ConsentStatus {
  /// Hiç sorulmadı ya da "Şimdi değil" denildi: izin KAPALI.
  notAsked,

  /// Verildi ve güncel metne bağlı.
  granted,

  /// Kullanıcı geri çekti: izin KAPALI (kayıt kanıt olarak durur).
  withdrawn,

  /// Verilmişti ama metin / kapsam sürümü değişti: izin KAPALI, yeniden rıza.
  needsReconsent,

  /// Hesaba bağlı iznin kaydı başka hesaba ait: izin KAPALI.
  otherAccount,
}

/// Tek bir iznin son kararı (ver ya da geri çek). Yalnız meta veri taşır;
/// içerik yoktur.
class ConsentEntry {
  ConsentEntry({
    required this.purpose,
    required this.granted,
    required this.textVersion,
    required this.scopeVersion,
    required DateTime decidedAt,
    required this.source,
    this.accountId,
    Set<AiDataClass> aiScope = const {},
  }) : decidedAt = decidedAt.toUtc(),
       aiScope = Set.unmodifiable(aiScope);

  final ConsentPurpose purpose;
  final bool granted;
  final String textVersion;
  final int scopeVersion;

  /// UTC.
  final DateTime decidedAt;

  /// Kararın verildiği ekranın adı (ör. `settings.privacy`, `chat.disclosure`).
  final String source;
  final String? accountId;

  /// Yalnız R1: kullanıcının seçtiği EK sınıflar (`finance`, `relationships`).
  /// `normal` her zaman vardır; `health` R2'den türetilir ([ConsentSnapshot.effectiveAiScope]).
  final Set<AiDataClass> aiScope;

  bool get isCurrentText =>
      textVersion == purpose.textVersion &&
      scopeVersion == purpose.scopeVersion;

  @override
  bool operator ==(Object other) =>
      other is ConsentEntry &&
      other.purpose == purpose &&
      other.granted == granted &&
      other.textVersion == textVersion &&
      other.scopeVersion == scopeVersion &&
      other.decidedAt == decidedAt &&
      other.source == source &&
      other.accountId == accountId &&
      other.aiScope.length == aiScope.length &&
      other.aiScope.containsAll(aiScope);

  @override
  int get hashCode => Object.hash(
    purpose,
    granted,
    textVersion,
    scopeVersion,
    decidedAt,
    source,
    accountId,
    Object.hashAllUnordered(aiScope),
  );
}

/// Cihazdaki tüm izin kayıtları (izin başına en son karar). Değişmez.
class ConsentSnapshot {
  ConsentSnapshot(Iterable<ConsentEntry> entries)
    : _entries = {for (final e in entries) e.purpose: e};

  const ConsentSnapshot._empty() : _entries = const {};

  static const ConsentSnapshot empty = ConsentSnapshot._empty();

  final Map<ConsentPurpose, ConsentEntry> _entries;

  List<ConsentEntry> get entries => [
    for (final p in ConsentPurpose.values)
      if (_entries[p] != null) _entries[p]!,
  ];

  ConsentEntry? entry(ConsentPurpose purpose) => _entries[purpose];

  ConsentStatus status(ConsentPurpose purpose, {String? accountId}) {
    final e = _entries[purpose];
    if (e == null) return ConsentStatus.notAsked;
    // Hesaba bağlı izin: hesap yoksa (oturum kapalı) ya da kayıt başka hesabın
    // ise KAPALI. null == null eşleşmesi izin SAYILMAZ (bozuk/elle yazılmış
    // kayıt fail-open olmasın).
    if (purpose.accountBound &&
        (accountId == null || e.accountId != accountId)) {
      return ConsentStatus.otherAccount;
    }
    if (!e.granted) return ConsentStatus.withdrawn;
    if (!e.isCurrentText) return ConsentStatus.needsReconsent;
    return ConsentStatus.granted;
  }

  /// İzin ŞU AN etkin mi: yalnız [ConsentStatus.granted].
  bool isGranted(ConsentPurpose purpose, {String? accountId}) =>
      status(purpose, accountId: accountId) == ConsentStatus.granted;

  /// Sunucu rıza kaydına yazılacak sınıflar. R1 kapalıysa boş (kayıt silinir).
  /// `normal` her zaman; `finance` / `relationships` R1'de seçildiyse;
  /// `health` yalnız R2 de etkinse.
  Set<AiDataClass> effectiveAiScope({String? accountId}) {
    if (!isGranted(ConsentPurpose.aiTransfer, accountId: accountId)) {
      return const {};
    }
    final r1 = _entries[ConsentPurpose.aiTransfer]!;
    return {
      AiDataClass.normal,
      if (r1.aiScope.contains(AiDataClass.finance)) AiDataClass.finance,
      if (r1.aiScope.contains(AiDataClass.relationships))
        AiDataClass.relationships,
      if (isGranted(ConsentPurpose.health, accountId: accountId))
        AiDataClass.health,
    };
  }

  /// [effectiveAiScope], sunucunun sıralamasıyla (PUT gövdesi için).
  List<String> serverScopeWire({String? accountId}) {
    final scope = effectiveAiScope(accountId: accountId);
    return [
      for (final c in AiDataClass.values)
        if (scope.contains(c)) c.wire,
    ];
  }

  /// İzni ver. R1'de [aiScope] yalnız `finance` / `relationships` olabilir
  /// (gerisi yok sayılır); diğer izinlerde [aiScope] boştur.
  ConsentSnapshot withGrant(
    ConsentPurpose purpose, {
    required DateTime at,
    required String source,
    String? accountId,
    Set<AiDataClass> aiScope = const {},
  }) => _with(
    ConsentEntry(
      purpose: purpose,
      granted: true,
      textVersion: purpose.textVersion,
      scopeVersion: purpose.scopeVersion,
      decidedAt: at,
      source: source,
      accountId: accountId,
      aiScope: purpose == ConsentPurpose.aiTransfer
          ? {
              for (final c in aiScope)
                if (c == AiDataClass.finance || c == AiDataClass.relationships)
                  c,
            }
          : const {},
    ),
  );

  /// İzni geri çek. Kayıt silinmez: geri çekme kanıt olarak durur.
  ConsentSnapshot withWithdrawal(
    ConsentPurpose purpose, {
    required DateTime at,
    required String source,
    String? accountId,
  }) => _with(
    ConsentEntry(
      purpose: purpose,
      granted: false,
      textVersion: purpose.textVersion,
      scopeVersion: purpose.scopeVersion,
      decidedAt: at,
      source: source,
      accountId: accountId,
    ),
  );

  ConsentSnapshot _with(ConsentEntry e) =>
      ConsentSnapshot([...entries.where((x) => x.purpose != e.purpose), e]);

  @override
  bool operator ==(Object other) {
    if (other is! ConsentSnapshot) return false;
    final a = entries, b = other.entries;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(entries);
}
