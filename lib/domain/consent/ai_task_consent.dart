import 'package:lifeos/domain/consent/consent.dart';

/// Sunucunun görev başına sınıf tabanı (LIFE-194, `TASK_FLOOR`,
/// `supabase/functions/ai-gateway/handler.ts`; `docs/AI_GATEWAY.md` "Task
/// floor"). Anahtar görevin tel adıdır (`AiTextTask.wire`).
///
/// Sunucu `GET` cevabında bu tabloyu vermez; istemci burada AYNEN taşır.
/// Sunucudaki satır değişirse bu tablo ve testi de değişmelidir; test sunucu
/// dosyasını okuyup farkı yakalar (`test/domain/consent/task_floor_sync_test.dart`).
const Map<String, Set<AiDataClass>> aiTaskFloor = {
  'journal_extract': {AiDataClass.health, AiDataClass.finance},
  'metrics_extract': {AiDataClass.health, AiDataClass.finance},
  'narrative_extract': {AiDataClass.health, AiDataClass.finance},
  'ask': {},
};

/// Bir görevin açılması için kullanıcının verebileceği şeyler. Her biri bir
/// izne (veya R1'in bir alt seçimine) karşılık gelir; ekran "nasıl verilir"
/// yolunu buradan çizer.
enum ConsentRequirement {
  /// R1 (yapay zekâ aktarımı).
  aiTransfer(ConsentPurpose.aiTransfer),

  /// R6 (sağlık verisinin yapay zekâya gitmesi).
  health(ConsentPurpose.aiHealth),

  /// R1 içinde "finans metinleri" seçimi.
  finance(ConsentPurpose.aiTransfer),

  /// R1 içinde "ilişki notları" seçimi.
  relationships(ConsentPurpose.aiTransfer);

  const ConsentRequirement(this.purpose);

  /// Bu isteği karşılayan izin.
  final ConsentPurpose purpose;
}

/// Bir yapay zekâ görevinin bu cihazda, bu hesapta açık olup olmadığı ve
/// kapalıysa NEDEN. Ekran bunu sessizce gizlemez: nedeni söyler ve verilecek
/// izni gösterir.
class AiTaskAvailability {
  const AiTaskAvailability({
    required this.task,
    required this.known,
    required this.missing,
    required this.needsHealthAndFinance,
  });

  final String task;

  /// Görev tabloda var mı. Bilinmeyen görev KAPALI (kapalı-başarısız).
  final bool known;

  /// Eksik olanlar. Boşsa görev açıktır.
  final Set<ConsentRequirement> missing;

  /// Görev sağlık ve finans iznini BİRLİKTE ister (LIFE-194): ekranın tek
  /// cümlelik açıklaması bu bayrağa bağlıdır; biri eksikse diğeri tek
  /// başına yetmez.
  final bool needsHealthAndFinance;

  bool get available => known && missing.isEmpty;

  /// Kapalıysa kullanıcının vermesi gereken izinler (R1/R6).
  Set<ConsentPurpose> get purposesToGrant => {
    for (final m in missing) m.purpose,
  };
}

/// [task] bu hesapta açık mı? [accountId] şu an oturum açmış hesaptır (yoksa
/// null: hesaba bağlı izinler kapalı sayılır).
AiTaskAvailability aiTaskAvailability(
  ConsentSnapshot snapshot,
  String task, {
  String? accountId,
}) {
  final floor = aiTaskFloor[task];
  if (floor == null) {
    return AiTaskAvailability(
      task: task,
      known: false,
      missing: const {ConsentRequirement.aiTransfer},
      needsHealthAndFinance: false,
    );
  }
  final r1 = snapshot.isGranted(
    ConsentPurpose.aiTransfer,
    accountId: accountId,
  );
  final extras = r1
      ? snapshot.entry(ConsentPurpose.aiTransfer, accountId: accountId)!.aiScope
      : const <AiDataClass>{};
  final missing = <ConsentRequirement>{
    if (!r1) ConsentRequirement.aiTransfer,
    if (floor.contains(AiDataClass.health) &&
        !snapshot.isGranted(ConsentPurpose.aiHealth, accountId: accountId))
      ConsentRequirement.health,
    if (floor.contains(AiDataClass.finance) &&
        !extras.contains(AiDataClass.finance))
      ConsentRequirement.finance,
    if (floor.contains(AiDataClass.relationships) &&
        !extras.contains(AiDataClass.relationships))
      ConsentRequirement.relationships,
  };
  return AiTaskAvailability(
    task: task,
    known: true,
    missing: missing,
    needsHealthAndFinance:
        floor.contains(AiDataClass.health) &&
        floor.contains(AiDataClass.finance),
  );
}
