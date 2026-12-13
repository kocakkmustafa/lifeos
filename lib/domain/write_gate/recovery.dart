/// Açılışta yarım kalan günlük satırlarını tamamlar ya da geri alır
/// (Dayanak LIFE-099 §2). Çift kayıt 0: adımlar idempotansla yürür.
library;

import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_commit.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';

/// Bekleyen planı günlük kimliğiyle getirir (kalıcı yeniden-deneme kuyruğu
/// çağıranındır); yoksa null → geri alınır.
typedef PendingPlanLookup = Future<WritePlan?> Function(String journalId);

class Recovery {
  const Recovery._();

  /// `intent` satırlarını işler; işlenen satır sayısını döner.
  static Future<int> run(StoreExecutor ex, PendingPlanLookup planFor) async {
    final pending = await ex.journalByStatus(JournalStatus.intent);
    for (final j in pending) {
      final plan = await planFor(j.journalId);
      if (plan != null) {
        await runSteps(ex, plan, j);
      } else {
        // Plan yok: adım hedefleri günlükteki önceki değerlerden geri alınır.
        await _rollbackWithoutPlan(ex, j);
      }
    }
    return pending.length;
  }

  static Future<void> _rollbackWithoutPlan(
    StoreExecutor ex,
    JournalEntry j,
  ) async {
    // Önceki değerlerin hedefi (store, target) planla gelir; plan yoksa
    // hedef bilgisi günlükte tutulur: inverseEnc hedefleri de taşır.
    await rollbackFromInverse(ex, j);
    await ex.putJournal(j.copyWith(status: JournalStatus.rolledBack));
  }
}
