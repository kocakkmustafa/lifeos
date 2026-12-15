/// LIFE-099c2a — açılış sırası yardımcısı (ÇAĞRILABİLİR, BAĞLANMAMIŞ; bağlama
/// c2b dilimindedir). Sıra: önce saklama (30 gün geçen ters bilgi boşaltılır),
/// sonra Recovery. Saklama yalnız applied/rolledBack/failed satırlara dokunur;
/// intent/compensating satırlar Recovery'ye ters bilgisiyle ulaşır.
library;

import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';

/// Açılış saklama süresi (Dayanak LIFE-099 yol satırı).
const Duration kInverseRetention = Duration(days: 30);

class WriteGateStartupResult {
  const WriteGateStartupResult({
    required this.purgedRows,
    required this.processedRows,
    this.skippedRows = 0,
    this.skipTypes = const [],
    this.purgeFailed = false,
  });

  /// Saklama (purge) adımı hata verdi; Recovery yine de çalıştı, ters bilgi
  /// boşaltılamadı (çağıran yeniden dener/raporlar).
  final bool purgeFailed;

  /// Ters bilgisi boşaltılan satır sayısı.
  final int purgedRows;

  /// Recovery'nin işlediği (denediği) satır sayısı; tamamlanan/geri alınan
  /// sayısı DEĞİL (bir satır failed ya da geçici hatayla intent kalabilir).
  final int processedRows;

  /// Beklenmeyen Error ile atlanan satırlar (işlenmiş SAYILMAZ; dokunulmadı).
  final int skippedRows;

  /// Atlama nedenlerinin yalnız tür adları (değer/kimlik yok).
  final List<String> skipTypes;
}

/// `purgeInverseOlderThan(30 gün)` sonra `Recovery.run`. Purge hatası
/// Recovery'yi engellemez; hata sonuçta `purgeFailed: true` olarak görünür.
Future<WriteGateStartupResult> runWriteGateStartup({
  required DriftWriteJournalStore journal,
  required StoreExecutor executor,
  required PendingPlanLookup planFor,
  required DateTime now,
  Duration retention = kInverseRetention,
}) async {
  var purged = 0;
  var purgeFailed = false;
  try {
    purged = await journal.purgeInverseOlderThan(retention, now: now);
  } on Object {
    // Saklama başarısızsa (Exception ya da Error) Recovery yine de çalışır;
    // hata bayrakla bildirilir.
    purgeFailed = true;
  }
  final report = await Recovery.runDetailed(executor, planFor);
  final processed = report.processed;
  return WriteGateStartupResult(
    purgedRows: purged,
    processedRows: processed,
    skippedRows: report.skipped,
    skipTypes: report.skipTypes,
    purgeFailed: purgeFailed,
  );
}
