import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/domain/consent/ai_task_consent.dart';
import 'package:lifeos/domain/consent/consent.dart';

/// Bir iznin ekran metni. Her izin AYRI satırdır (KVKK notu, LIFE-080).
class ConsentPurposeCopy {
  const ConsentPurposeCopy({
    required this.title,
    required this.body,
    required this.grant,
    required this.withdraw,
    required this.reconsent,
    required this.notNow,
  });

  final String title, body, grant, withdraw, reconsent, notNow;
}

/// Rıza merkezinin TÜM metinleri tek yerde. Bileşen metin üretmez; ekran
/// sahibi (Arayüz) bunu ARB'den doldurur. [ConsentCopy.provisionalTr] yalnız
/// bileşenin test ve önizlemesi içindir: hukuk metni DEĞİLDİR, her izin
/// metni sürümü (`ConsentPurpose.textVersion`) onaylı metne bağlanmalıdır.
class ConsentCopy {
  const ConsentCopy({
    required this.title,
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

  /// Test / önizleme için GEÇİCİ Türkçe metin (hukuk metni değildir).
  factory ConsentCopy.provisionalTr() => const ConsentCopy(
    title: 'İzinler',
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
            'Sağlık platformundaki verilerin uygulamada işlenmesine izin verirsin.',
        grant: 'Sağlık verisine izin ver',
        withdraw: 'Sağlık iznini geri çek',
        reconsent: 'Sağlık iznini yeniden onayla',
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
      'metrics_extract': 'Ölçülerden kayıt çıkarma',
    },
    taskOpen: 'Açık',
    taskClosed: 'Kapalı',
    extractionNeedsBoth:
        'Bu özellik sağlık ve finans izinlerinin ikisini birlikte ister; biri eksikse kapalı kalır.',
    requirementLabels: {
      ConsentRequirement.aiTransfer: 'Yapay zekâya göndermeye izin ver',
      ConsentRequirement.health: 'Sağlık verisine izin ver',
      ConsentRequirement.finance: 'Finans metinlerine izin ver',
      ConsentRequirement.relationships: 'İlişki notlarına izin ver',
    },
    outcomeSignedOut: 'Bu izin için önce giriş yapmalısın.',
    outcomeStorageFailed: 'Karar kaydedilemedi; izin açılmadı.',
    outcomeServerPending:
        'Kaydedildi, ama sunucuya iletilemedi; uygulama yeniden açılınca, yeniden oturum açılınca ya da bu ekran açılınca yeniden denenecek.',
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
