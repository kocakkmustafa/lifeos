import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/usage_counting_switch.dart';
import 'package:lifeos/domain/consent/ai_task_consent.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/consent/data_destinations.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/data_destination_text.dart';

/// Bir iznin ekran metni. Her izin AYRI satırdır (KVKK notu, LIFE-080).
class ConsentPurposeCopy {
  const ConsentPurposeCopy({
    required this.title,
    required this.body,
    required this.grant,
    required this.withdraw,
    required this.reconsent,
    required this.notNow,
    this.destination = '',
  });

  final String title, body, grant, withdraw, reconsent, notNow;

  /// L2-177: where the data really goes, from the one table of places
  /// (`DataFlow`); shown before the consent is given.
  final String destination;
}

/// Rıza merkezinin TÜM metinleri tek yerde. Bileşen metin üretmez; ekran
/// sahibi (Arayüz) bunu ARB'den doldurur. [ConsentCopy.provisionalTr] yalnız
/// bileşenin test ve önizlemesi içindir: hukuk metni DEĞİLDİR, her izin
/// metni sürümü (`ConsentPurpose.textVersion`) onaylı metne bağlanmalıdır.
class ConsentCopy {
  const ConsentCopy({
    required this.title,
    required this.requiredBadge,
    required this.purposes,
    required this.statusNotAsked,
    required this.statusGranted,
    required this.statusWithdrawn,
    required this.statusNeedsReconsent,
    required this.statusOtherAccount,
    required this.scopeFinance,
    required this.scopeRelationships,
    required this.aiTasksTitle,
    required this.taskNames,
    required this.taskOpen,
    required this.taskClosed,
    required this.extractionNeedsBoth,
    required this.requirementLabels,
    required this.outcomeSignedOut,
    required this.outcomeStorageFailed,
    required this.outcomeServerPending,
    required this.outcomeWithdrawnUnsaved,
  });

  final String title;

  /// `?missing=` ile vurgulanan kartın görünür rozeti (renge tek başına
  /// güvenilmez, WCAG 1.4.1).
  final String requiredBadge;
  final Map<ConsentPurpose, ConsentPurposeCopy> purposes;
  final String statusNotAsked,
      statusGranted,
      statusWithdrawn,
      statusNeedsReconsent,
      statusOtherAccount;

  /// R1 içindeki isteğe bağlı sınıf seçimleri.
  final String scopeFinance, scopeRelationships;
  final String aiTasksTitle;

  /// Görev tel adı → kullanıcıya görünen ad.
  final Map<String, String> taskNames;
  final String taskOpen, taskClosed;

  /// Sağlık VE finans izni birlikte isteyen görevler için TEK cümlelik neden
  /// (LIFE-194): biri eksikse diğeri tek başına yetmez.
  final String extractionNeedsBoth;

  /// "Nasıl verilir" yolu: eksik her şey için bir düğme metni.
  final Map<ConsentRequirement, String> requirementLabels;
  final String outcomeSignedOut,
      outcomeStorageFailed,
      outcomeServerPending,
      outcomeWithdrawnUnsaved;

  String status(ConsentStatus s) => switch (s) {
    ConsentStatus.notAsked => statusNotAsked,
    ConsentStatus.granted => statusGranted,
    ConsentStatus.withdrawn => statusWithdrawn,
    ConsentStatus.needsReconsent => statusNeedsReconsent,
    ConsentStatus.otherAccount => statusOtherAccount,
  };

  String? outcome(ConsentOutcome o) => switch (o) {
    ConsentOutcome.done => null,
    ConsentOutcome.signedOut => outcomeSignedOut,
    ConsentOutcome.storageFailed => outcomeStorageFailed,
    ConsentOutcome.serverPending => outcomeServerPending,
    ConsentOutcome.withdrawnUnsaved => outcomeWithdrawnUnsaved,
  };

  /// Ekran metinleri ARB'den (14 dil). R1 gövdesi onaylı `aiShare*` diyalog
  /// metninden türetilir; ikisinin anlamı değişirse rıza metni sürümü
  /// (`ConsentPurpose.aiTransfer.textVersion`) de artar. Metinler
  /// hukuk onaylı değildir (doğrulanmadı).
  factory ConsentCopy.fromL10n(AppLocalizations l) => ConsentCopy(
    title: l.consentTitle,
    requiredBadge: l.consentRequiredBadge,
    purposes: {
      ConsentPurpose.aiTransfer: ConsentPurposeCopy(
        title: l.consentAiTitle,
        body: l.consentAiBody,
        grant: l.consentAiGrant,
        withdraw: l.consentAiWithdraw,
        reconsent: l.consentAiReconsent,
        notNow: l.consentNotNow,
        destination: dataFlowLine(
          l,
          DataFlow.ofConsent(ConsentPurpose.aiTransfer),
        ),
      ),
      ConsentPurpose.health: ConsentPurposeCopy(
        title: l.consentHealthTitle,
        body: l.consentHealthBody,
        grant: l.consentHealthGrant,
        withdraw: l.consentHealthWithdraw,
        reconsent: l.consentHealthReconsent,
        notNow: l.consentNotNow,
        destination: dataFlowLine(l, DataFlow.ofConsent(ConsentPurpose.health)),
      ),
      ConsentPurpose.aiHealth: ConsentPurposeCopy(
        title: l.consentAiHealthTitle,
        body: l.consentAiHealthBody,
        grant: l.consentAiHealthGrant,
        withdraw: l.consentAiHealthWithdraw,
        reconsent: l.consentAiHealthReconsent,
        notNow: l.consentNotNow,
        destination: dataFlowLine(
          l,
          DataFlow.ofConsent(ConsentPurpose.aiHealth),
        ),
      ),
      ConsentPurpose.crashReport: ConsentPurposeCopy(
        title: l.consentCrashTitle,
        body: l.consentCrashBody,
        grant: l.consentCrashGrant,
        withdraw: l.consentCrashWithdraw,
        reconsent: l.consentCrashReconsent,
        notNow: l.consentNotNow,
        destination: dataFlowLine(
          l,
          DataFlow.ofConsent(ConsentPurpose.crashReport),
        ),
      ),
      ConsentPurpose.externalAccess: ConsentPurposeCopy(
        title: l.consentExternalTitle,
        body: l.consentExternalBody,
        grant: l.consentExternalGrant,
        withdraw: l.consentExternalWithdraw,
        reconsent: l.consentExternalReconsent,
        notNow: l.consentNotNow,
        destination: dataFlowLine(
          l,
          DataFlow.ofConsent(ConsentPurpose.externalAccess),
        ),
      ),
      ConsentPurpose.usageCount: ConsentPurposeCopy(
        title: l.consentUsageTitle,
        body: l.consentUsageBody,
        grant: l.consentUsageGrant,
        withdraw: l.consentUsageWithdraw,
        reconsent: l.consentUsageReconsent,
        notNow: l.consentNotNow,
        destination: dataFlowLine(
          l,
          DataFlow.ofConsent(ConsentPurpose.usageCount),
        ),
      ),
    },
    statusNotAsked: l.consentStatusNotAsked,
    statusGranted: l.consentStatusGranted,
    statusWithdrawn: l.consentStatusWithdrawn,
    statusNeedsReconsent: l.consentStatusNeedsReconsent,
    statusOtherAccount: l.consentStatusOtherAccount,
    scopeFinance: l.consentScopeFinance,
    scopeRelationships: l.consentScopeRelationships,
    aiTasksTitle: l.consentAiTasksTitle,
    taskNames: {
      'ask': l.consentTaskAsk,
      'journal_extract': l.consentTaskJournalExtract,
      'metrics_extract': l.consentTaskMetricsExtract,
    },
    taskOpen: l.consentTaskOpen,
    taskClosed: l.consentTaskClosed,
    extractionNeedsBoth: l.consentExtractionNeedsBoth,
    requirementLabels: {
      ConsentRequirement.aiTransfer: l.consentAiGrant,
      ConsentRequirement.health: l.consentAiHealthGrant,
      ConsentRequirement.finance: l.consentGrantFinance,
      ConsentRequirement.relationships: l.consentGrantRelationships,
    },
    outcomeSignedOut: l.consentOutcomeSignedOut,
    outcomeStorageFailed: l.consentOutcomeStorageFailed,
    outcomeServerPending: l.consentOutcomeServerPending,
    outcomeWithdrawnUnsaved: l.consentOutcomeWithdrawnUnsaved,
  );

  /// Test / önizleme için GEÇİCİ Türkçe metin (hukuk metni değildir).
  factory ConsentCopy.provisionalTr() => const ConsentCopy(
    title: 'İzinler',
    requiredBadge: 'Bu istek için gerekli',
    purposes: {
      ConsentPurpose.aiTransfer: ConsentPurposeCopy(
        title: 'Yapay zekâya gönderme',
        body:
            'Yazdığın metin, yanıt üretmek için yapay zekâ sağlayıcısına gönderilir.',
        grant: 'Yapay zekâya göndermeye izin ver',
        withdraw: 'Yapay zekâ iznini geri çek',
        reconsent: 'Yapay zekâ iznini yeniden onayla',
        notNow: 'Şimdi değil',
      ),
      ConsentPurpose.health: ConsentPurposeCopy(
        title: 'Sağlık verisi',
        body:
            'Sağlık platformundaki ve senin yazdığın sağlık verilerinin uygulamada işlenmesine izin verirsin. İzin vermezsen yeni sağlık değerleri kaydedilmez; uygulamanın geri kalanı aynı çalışır. Önceki kayıtların silinmez; onları dışa aktarabilir ya da silebilirsin.',
        grant: 'Sağlık verisine izin ver',
        withdraw: 'Sağlık iznini geri çek',
        reconsent: 'Sağlık iznini yeniden onayla',
        notNow: 'Şimdi değil',
      ),
      ConsentPurpose.aiHealth: ConsentPurposeCopy(
        title: 'Sağlık verisini yapay zekâya gönderme',
        body:
            'Yapay zekâya gönderilen metinlerde sağlık bilgilerinin de yer almasına izin verirsin. Bu izin, sağlık kayıtlarının uygulamada tutulması için verdiğin izinden ayrıdır.',
        grant: 'Sağlık verisini yapay zekâya göndermeye izin ver',
        withdraw: 'Bu izni geri çek',
        reconsent: 'Bu izni yeniden onayla',
        notNow: 'Şimdi değil',
      ),
      ConsentPurpose.crashReport: ConsentPurposeCopy(
        title: 'Çökme raporu',
        body: 'Uygulama çöktüğünde içerik taşımayan teknik rapor gönderilir.',
        grant: 'Çökme raporuna izin ver',
        withdraw: 'Çökme raporu iznini geri çek',
        reconsent: 'Çökme raporu iznini yeniden onayla',
        notNow: 'Şimdi değil',
      ),
      ConsentPurpose.externalAccess: ConsentPurposeCopy(
        title: 'Dış yapay zekâ erişimi',
        body:
            'Seçtiğin özetlere dış bir yapay zekâ aracının erişmesine izin verirsin.',
        grant: 'Dış erişime izin ver',
        withdraw: 'Dış erişim iznini geri çek',
        reconsent: 'Dış erişim iznini yeniden onayla',
        notNow: 'Şimdi değil',
      ),
      ConsentPurpose.usageCount: ConsentPurposeCopy(
        title: 'İlk ayın sayımı',
        body:
            'LifeOS\'un ilk ayda işe yarayıp yaramadığını görmemize yardım eder. Sunucumuza yalnız dört işaret gider: uygulamaya ilk kaydını eklemiş olman ve uygulamayı ertesi gün, 7-13. günlerde ve 30-36. günlerde yeniden açıp açmadığın; her biri, başladığın hafta ve bize ulaştığı günle birlikte. İşaretler hesabına bağlıdır ve en çok 90 gün saklanır. Yalnız uygulamaya ilk kaydını eklediğin güne kadar izin verirsen sayılırsın. İçerik, tutar ya da sağlık verisi gitmez. Kapatırsan gönderilenler, oturumun açıkken uygulama sunucumuza bir sonraki ulaştığında silinir ve bu hesap yeniden sayılmaz. Uygulama iki durumda da aynı çalışır.',
        grant: 'Sayıma izin ver',
        withdraw: 'Sayımı durdur',
        reconsent: 'Sayımı yeniden onayla',
        notNow: 'Şimdi değil',
      ),
    },
    statusNotAsked: 'Kapalı',
    statusGranted: 'Açık',
    statusWithdrawn: 'Geri çekildi',
    statusNeedsReconsent: 'Metin değişti, yeniden onay gerekiyor',
    // Yalnız oturum yokken (kayıt var ama hesap yok): izin kapalı, oturum
    // açınca o hesabın kendi kaydı geçerli olur (LIFE-224).
    statusOtherAccount: 'Oturum açın: kapalı',
    scopeFinance: 'Finans metinleri',
    scopeRelationships: 'İlişki notları',
    aiTasksTitle: 'Yapay zekâ özellikleri',
    taskNames: {
      'ask': 'Sohbet',
      'journal_extract': 'Günlükten kayıt çıkarma',
      'metrics_extract': 'Ölçümlerden kayıt çıkarma',
    },
    taskOpen: 'Açık',
    taskClosed: 'Kapalı',
    extractionNeedsBoth:
        'Bu özellik sağlık ve finans izinlerinin ikisini birlikte ister; biri eksikse kapalı kalır.',
    requirementLabels: {
      ConsentRequirement.aiTransfer: 'Yapay zekâya göndermeye izin ver',
      ConsentRequirement.health:
          'Sağlık verisini yapay zekâya göndermeye izin ver',
      ConsentRequirement.finance: 'Finans metinlerine izin ver',
      ConsentRequirement.relationships: 'İlişki notlarına izin ver',
    },
    outcomeSignedOut: 'Bu izin için önce giriş yapmalısın.',
    outcomeStorageFailed: 'Karar kaydedilemedi; izin açılmadı.',
    outcomeServerPending:
        'Kaydedildi, ama sunucuya iletilemedi; uygulama yeniden açılınca, yeniden giriş yapılınca ya da bu ekran açılınca yeniden denenecek.',
    outcomeWithdrawnUnsaved:
        'İzin kapatıldı ama kayıt saklanamadı; uygulama yeniden açılınca tekrar kontrol et.',
  );
}

/// Ekranda gösterilen yapay zekâ görevleri (istemcinin bugün çağırdıkları).
const consentCenterAiTasks = <String>[
  'ask',
  'journal_extract',
  'metrics_extract',
];

/// [aiTaskFloor]'da olmayan görev gösterilmez (bilinmeyen görev kapalıdır).
bool consentCenterShowsTask(String task) => aiTaskFloor.containsKey(task);

/// R5 (L2-220a) is shown only while counting is switched on, or while a
/// consent of it stands that the person must be able to take back.
bool consentCenterShowsPurpose(
  ConsentPurpose p,
  ConsentStatus status, {
  bool counting = kUsageCounting,
}) =>
    p != ConsentPurpose.usageCount ||
    counting ||
    status == ConsentStatus.granted ||
    status == ConsentStatus.needsReconsent;
