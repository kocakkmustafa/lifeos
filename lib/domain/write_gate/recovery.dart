/// Açılışta yarım kalan günlük satırlarını tamamlar ya da geri alır
/// (Dayanak LIFE-099 §2). Çift kayıt 0: adımlar idempotansla yürür.
library;

import 'package:lifeos/domain/write_gate/inverse_cipher.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_commit.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';

/// Bekleyen planı günlük kimliğiyle getirir (kalıcı yeniden-deneme kuyruğu
/// çağıranındır); yoksa null → geri alınır.
typedef PendingPlanLookup = Future<WritePlan?> Function(String journalId);

/// Recovery sonucu: [processed] denenen satır (atlananlar HARİÇ), [skipped]
/// beklenmeyen Error ile atlanan satır, [skipTypes] atlama nedenlerinin yalnız
/// tür adları (değer/kimlik/ileti yok).
class RecoveryReport {
  const RecoveryReport({
    required this.processed,
    required this.skipped,
    required this.skipTypes,
  });
  final int processed;
  final int skipped;
  final List<String> skipTypes;
}

class Recovery {
  const Recovery._();

  /// [runDetailed] ile aynı; yalnız işlenen (atlananlar hariç) satır sayısı.
  static Future<int> run(StoreExecutor ex, PendingPlanLookup planFor) async =>
      (await runDetailed(ex, planFor)).processed;

  /// `intent` ve `compensating` satırlarını işler; işlenen satır sayısını
  /// döner. Bir satırdaki hata o satırı `failed` yapar, döngü sürer.
  /// `compensating` satırı plan olsa da HER ZAMAN geri alınır. Planın
  /// idempotencyKey'i günlük kimliğiyle eşleşmezse plan kullanılmaz. Plan,
  /// günlüğün ters bilgisine birebir uymuyorsa da (hedef/yük farkı) yürütülmez:
  /// `runSteps` özgün günlüğü plansız geri alır.
  ///
  /// Kilit (LIFE-099 c2b2): her satır `journal:<id>` + `recordEraseLockKey`
  /// altında işlenir ve kilit içinde depodan YENİDEN okunur; satır yoksa ya da
  /// artık intent/compensating değilse geçilir. Böylece listeleme ile işleme
  /// arasına giren kalıcı silme (ters bilgi boşaltma) eski satırla
  /// diriltilmez. Kilit içi yol (runSteps/compensate) kilit almaz.
  /// [planFor] de kilit içinde çağrılır: `commitPlan` ya da `writeGateLock`
  /// çağırmamalıdır (it would run inside Recovery's hold of the same keys).
  static Future<RecoveryReport> runDetailed(
    StoreExecutor ex,
    PendingPlanLookup planFor,
  ) async {
    final skipTypes = <String>[];
    final pending = [
      ...await ex.journalByStatus(JournalStatus.intent),
      ...await ex.journalByStatus(JournalStatus.compensating),
    ];
    for (final listed in pending) {
      // Her satır kayıt silme kilidi altında işlenir; satır kilit içinde
      // yeniden okunur. `failed` yazımı da taze satırla, kilit içinde yapılır
      // (eski satır silinmiş ters bilgiyi geri yazamaz).
      await writeGateLock.synchronized(
        {
          'journal:${listed.journalId}',
          ...journalEraseLockKeys(listed.recordId),
        },
        () async {
          JournalEntry? j;
          try {
            j = await ex.getJournal(listed.journalId);
            if (j == null ||
                (j.status != JournalStatus.intent &&
                    j.status != JournalStatus.compensating)) {
              return;
            }
            var plan = j.status == JournalStatus.intent
                ? await planFor(j.journalId)
                : null;
            if (plan != null &&
                WriteGate.journalIdFor(plan.idempotencyKey) != j.journalId) {
              plan = null;
            }
            if (plan != null) {
              // resume: plan günlüğe uymuyorsa plansız geri alınır; araya giren
              // yazım varsa hiçbir şey yazılmaz, satır failed.
              await runSteps(ex, plan, j, resume: true);
            } else {
              await compensate(ex, j);
            }
          } on InverseKeyUnavailableException {
            // Geçici anahtar hatası: satır intent/compensating kalır, sonraki
            // açılışta yeniden denenir; döngü sürer.
            return;
          } on StoreReadFailure {
            // geçici okuma hatası: satır intent/compensating kalır, sonraki
            // açılışta yeniden denenir.
            return;
          } on Error catch (e) {
            // Beklenmeyen Error (ör. yürütücü yok: UnsupportedError): satır
            // geçici sayılır, DOKUNULMAZ; döngü sürer, kuyruk başı tıkanmaz.
            // İşlenmiş sayılmaz; yalnız tür adı kaydedilir.
            skipTypes.add(e.runtimeType.toString());
            return;
          } on Exception {
            final fresh = j;
            if (fresh == null) return; // yeniden okuma başarısız: dokunulmaz
            try {
              await ex.putJournal(fresh.copyWith(status: JournalStatus.failed));
            } on Exception {
              // satır intent/compensating kalır; sonraki açılışta yeniden denenir
            }
          }
        },
      );
    }
    return RecoveryReport(
      processed: pending.length - skipTypes.length,
      skipped: skipTypes.length,
      skipTypes: skipTypes,
    );
  }
}
