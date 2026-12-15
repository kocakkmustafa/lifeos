/// Açılışta yarım kalan günlük satırlarını tamamlar ya da geri alır
/// (Dayanak LIFE-099 §2). Çift kayıt 0: adımlar idempotansla yürür.
library;

import 'package:lifeos/domain/write_gate/inverse_cipher.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_commit.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';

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
  static Future<RecoveryReport> runDetailed(
    StoreExecutor ex,
    PendingPlanLookup planFor,
  ) async {
    final skipTypes = <String>[];
    final pending = [
      ...await ex.journalByStatus(JournalStatus.intent),
      ...await ex.journalByStatus(JournalStatus.compensating),
    ];
    for (final j in pending) {
      try {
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
        continue;
      } on StoreReadFailure {
        // geçici okuma hatası: satır intent/compensating kalır, sonraki
        // açılışta yeniden denenir.
        continue;
      } on Error catch (e) {
        // Beklenmeyen Error (ör. yürütücü yok: UnsupportedError): satır
        // geçici sayılır, DOKUNULMAZ; döngü sürer, kuyruk başı tıkanmaz.
        // İşlenmiş sayılmaz; yalnız tür adı kaydedilir.
        skipTypes.add(e.runtimeType.toString());
        continue;
      } on Exception {
        try {
          await ex.putJournal(j.copyWith(status: JournalStatus.failed));
        } on Exception {
          // satır intent/compensating kalır; sonraki açılışta yeniden denenir
        }
      }
    }
    return RecoveryReport(
      processed: pending.length - skipTypes.length,
      skipped: skipTypes.length,
      skipTypes: skipTypes,
    );
  }
}
