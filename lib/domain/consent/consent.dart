/// Kişisel verinin işlenmesi için AYRI, geri alınabilir izinler (LIFE-155;
/// R5 L2-220a).
///
/// Saf Dart: depolama, ağ ve arayüz yok. Kayıt (metin sürümü, zaman, kapsam)
/// bir [ConsentSnapshot] olarak tutulur; ver / geri çek / yeniden rıza kuralları
/// burada, saklama `lib/core/privacy/` altındadır.
///
/// Hukuk notu (KVKK, LIFE-080): R1–R4 ayrı onay satırlarıdır, toplu "hepsini
/// kabul et" yoktur, "Şimdi değil" cezasızdır (kayıt yazılmaz, izin kapalı
/// kalır). R1, R2 ve R6 ayrı satırdır: sağlık verisi yapay zekâ kapsamına yalnız
/// R1 ile R6 birlikte verilince girer; R2 yapay zekâya hiçbir şey açmaz.
library;

/// İzinler. [wire] depolama anahtarıdır; kod adı (R1…R6) hukuk notundaki
/// adlandırmadır.
enum ConsentPurpose {
  /// R1 — metnin yapay zekâ sağlayıcısına aktarılması (sunucuda da kayıtlı).
  aiTransfer(
    code: 'R1',
    wire: 'ai_transfer',
    textVersion: 'ai-text-v3',
    scopeVersion: 1,
    accountBound: true,
  ),

  /// R2 — health data kept and used in the app: read from the health platform
  /// and typed by the person (scope 2, L2-173). Nothing of it goes to the AI:
  /// that is [aiHealth]. A person without an account may agree too; their
  /// record (account null) is the guest's own and counts for no account, and
  /// an account's record counts for nobody else.
  health(
    code: 'R2',
    wire: 'health',
    textVersion: 'health-v2',
    scopeVersion: 2,
    accountBound: false,
  ),

  /// R6 — health information inside texts sent to the AI (L2-173). It was
  /// part of R2 before; no older answer counts for it.
  aiHealth(
    code: 'R6',
    wire: 'ai_health',
    textVersion: 'ai-health-v1',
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
  ),

  /// R5 — counting of the first month (L2-220a): the first confirmed entry
  /// and the return on day 1, 7 and 30, as marks without content on our own
  /// server. Bound to the account that gave it; off unless turned on.
  usageCount(
    code: 'R5',
    wire: 'usage_count',
    textVersion: 'usage-v1',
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
  /// `normal` her zaman vardır; `health` R6'dan türetilir ([ConsentSnapshot.effectiveAiScope]).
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

/// (izin, hesap) çifti; hesapsız (oturumsuz) kayıtlar `null` hesaba düşer.
typedef _PairKey = (ConsentPurpose, String?);

/// Cihazdaki tüm izin kararlarının OLAY GÜNLÜĞÜ (LIFE-224). Değişmez.
///
/// Her ver / geri çek kararı günlüğe EKLENİR; hiçbir hesabın kaydı bir
/// başkasınınkini ezmez (A→B→A'da A'nın kaydı geçerlidir). "Güncel durum", bir
/// (izin, hesap) çiftinin günlükteki SON olayıdır (sıra, ekleme sırasıdır).
///
/// Boyut: çift başına son [maxPerPair] olay + toplam [maxTotal]; ama her
/// çiftin İLK verme, SON verme ve SON geri çekme olayı ASLA düşmez (kanıt).
class ConsentSnapshot {
  ConsentSnapshot(Iterable<ConsentEntry> events)
    : this._(List.unmodifiable(events));

  ConsentSnapshot._(List<ConsentEntry> log) : _log = log, _latest = _index(log);

  const ConsentSnapshot._empty() : _log = const [], _latest = const {};

  static const ConsentSnapshot empty = ConsentSnapshot._empty();

  /// Çift başına budanabilir olay üst sınırı (korunan üç olay buna SAYILMAZ).
  static const maxPerPair = 20;

  /// Toplam olay üst sınırı. Korunan olaylar yüzünden aşılabilir.
  static const maxTotal = 400;

  final List<ConsentEntry> _log;
  final Map<_PairKey, ConsentEntry> _latest;

  static Map<_PairKey, ConsentEntry> _index(List<ConsentEntry> log) => {
    for (final e in log) (e.purpose, e.accountId): e,
  };

  /// Tüm olaylar, ekleme sırasıyla (eskiden yeniye). Depolama ve kanıt için.
  List<ConsentEntry> get log => _log;

  /// Her (izin, hesap) çiftinin son kararı.
  List<ConsentEntry> get entries => [
    for (final p in ConsentPurpose.values)
      for (final e in _latest.values)
        if (e.purpose == p) e,
  ];

  /// Bir çiftin tüm olayları, eskiden yeniye.
  List<ConsentEntry> history(ConsentPurpose purpose, {String? accountId}) => [
    for (final e in _log)
      if (e.purpose == purpose && e.accountId == accountId) e,
  ];

  /// [accountId] hesabının [purpose] için son kararı (yoksa null).
  ConsentEntry? entry(ConsentPurpose purpose, {String? accountId}) =>
      _latest[(purpose, accountId)];

  /// Verilen izinlerden herhangi biri için kaydı olan hesaplar.
  Set<String> accountIds(Set<ConsentPurpose> purposes) => {
    for (final e in _log)
      if (purposes.contains(e.purpose)) ?e.accountId,
  };

  ConsentStatus status(ConsentPurpose purpose, {String? accountId}) {
    // Hesaba bağlı izin: oturum yoksa KAPALI (null hesap izin SAYILMAZ; bozuk
    // ya da elle yazılmış kayıt fail-open olmasın). Başka hesabın kaydı bu
    // hesabı etkilemez: bu hesap için kayıt yoksa "hiç sorulmadı".
    if (purpose.accountBound && accountId == null) {
      // Hiç kaydı olmayan izin oturumsuzken de "hiç sorulmadı"dır.
      return _log.any((e) => e.purpose == purpose)
          ? ConsentStatus.otherAccount
          : ConsentStatus.notAsked;
    }
    final e = _latest[(purpose, accountId)];
    if (e == null) return ConsentStatus.notAsked;
    if (!e.granted) return ConsentStatus.withdrawn;
    if (!e.isCurrentText) return ConsentStatus.needsReconsent;
    return ConsentStatus.granted;
  }

  /// İzin ŞU AN etkin mi: yalnız [ConsentStatus.granted].
  bool isGranted(ConsentPurpose purpose, {String? accountId}) =>
      status(purpose, accountId: accountId) == ConsentStatus.granted;

  /// Health data read from the platform: only for a signed-in account with its
  /// own R2. A guest's R2 covers the values they type, not the platform.
  bool healthPlatformGranted(String? accountId) =>
      accountId != null &&
      isGranted(ConsentPurpose.health, accountId: accountId);

  /// Sunucu rıza kaydına yazılacak sınıflar. R1 kapalıysa boş (kayıt silinir).
  /// `normal` her zaman; `finance` / `relationships` R1'de seçildiyse;
  /// `health` yalnız R6 da etkinse.
  Set<AiDataClass> effectiveAiScope({String? accountId}) {
    if (!isGranted(ConsentPurpose.aiTransfer, accountId: accountId)) {
      return const {};
    }
    final r1 = _latest[(ConsentPurpose.aiTransfer, accountId)]!;
    return {
      AiDataClass.normal,
      if (r1.aiScope.contains(AiDataClass.finance)) AiDataClass.finance,
      if (r1.aiScope.contains(AiDataClass.relationships))
        AiDataClass.relationships,
      if (isGranted(ConsentPurpose.aiHealth, accountId: accountId))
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
  }) => _append([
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
  ]);

  /// Has the guest decided about [purpose] here: a record without an account,
  /// of a purpose such a one may give.
  bool guestDecided(ConsentPurpose purpose) =>
      !purpose.accountBound && _latest.containsKey((purpose, null));

  /// İzni geri çek. Kayıt silinmez: geri çekme kanıt olarak durur.
  ///
  /// [accountId] verilmişse yalnız o hesabın kaydı kapanır. Oturum yokken
  /// (`accountId == null`) bu izni verili OLAN HER hesap için bir geri çekme
  /// olayı eklenir (yerel kapı hesap yokken de kapanır; güvenli yön); verili
  /// hesap yoksa hesapsız tek bir geri çekme kanıtı yazılır. A guest who has
  /// ever decided about a purpose that is not account-bound withdraws for
  /// themselves alone, also when they say it again (L2-173).
  ConsentSnapshot withWithdrawal(
    ConsentPurpose purpose, {
    required DateTime at,
    required String source,
    String? accountId,
  }) {
    ConsentEntry withdrawal(String? account) => ConsentEntry(
      purpose: purpose,
      granted: false,
      textVersion: purpose.textVersion,
      scopeVersion: purpose.scopeVersion,
      decidedAt: at,
      source: source,
      accountId: account,
    );
    if (accountId != null) return _append([withdrawal(accountId)]);
    if (guestDecided(purpose)) {
      return _append([withdrawal(null)]);
    }
    final open = <String>[
      for (final e in _latest.values)
        if (e.purpose == purpose && e.granted && e.accountId != null)
          e.accountId!,
    ];
    return _append([
      if (open.isEmpty)
        withdrawal(null)
      else
        for (final a in open) withdrawal(a),
    ]);
  }

  /// [accountId] hesabının TÜM olaylarını siler (hesap silinince; budama
  /// değildir, korunan olaylar da gider). Başka hesapların ve hesapsız
  /// kanıtların olayları kalır.
  ConsentSnapshot purgeAccount(String accountId) => ConsentSnapshot([
    for (final e in _log)
      if (e.accountId != accountId) e,
  ]);

  ConsentSnapshot _append(List<ConsentEntry> events) =>
      ConsentSnapshot._(List.unmodifiable(_prune([..._log, ...events])));

  /// Budama: çift başına son [maxPerPair] KORUNMAYAN olay kalır; toplam
  /// [maxTotal]'ı aşarsa en eski KORUNMAYANLAR düşer. Korunanlar (her çiftin
  /// ilk verme, son verme ve son geri çekme olayı) hiçbir koşulda düşmez.
  static List<ConsentEntry> _prune(List<ConsentEntry> log) {
    final byPair = <_PairKey, List<int>>{};
    for (var i = 0; i < log.length; i++) {
      byPair.putIfAbsent((log[i].purpose, log[i].accountId), () => []).add(i);
    }
    final keep = <int>{};
    final drop = <int>{};
    for (final idx in byPair.values) {
      int? firstGrant, lastGrant, lastWithdrawal;
      for (final i in idx) {
        if (log[i].granted) {
          firstGrant ??= i;
          lastGrant = i;
        } else {
          lastWithdrawal = i;
        }
      }
      final protected = <int>{?firstGrant, ?lastGrant, ?lastWithdrawal};
      keep.addAll(protected);
      final rest = [
        for (final i in idx)
          if (!protected.contains(i)) i,
      ];
      if (rest.length > maxPerPair) {
        drop.addAll(rest.sublist(0, rest.length - maxPerPair));
      }
    }
    var remaining = log.length - drop.length;
    for (var i = 0; i < log.length && remaining > maxTotal; i++) {
      if (!keep.contains(i) && drop.add(i)) remaining--;
    }
    return [
      for (var i = 0; i < log.length; i++)
        if (!drop.contains(i)) log[i],
    ];
  }

  @override
  bool operator ==(Object other) {
    if (other is! ConsentSnapshot) return false;
    final a = _log, b = other._log;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(_log);
}
