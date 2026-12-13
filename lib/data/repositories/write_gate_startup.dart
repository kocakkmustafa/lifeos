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
    required this.recoveredRows,
  });

  /// Ters bilgisi boşaltılan satır sayısı.
  final int purgedRows;

  /// Recovery'nin işlediği satır sayısı.
  final int recoveredRows;
}

/// `purgeInverseOlderThan(30 gün)` sonra `Recovery.run`. Purge hatası
/// Recovery'yi engellemez (yutulur, `purgedRows` 0 sayılır).
Future<WriteGateStartupResult> runWriteGateStartup({
  required DriftWriteJournalStore journal,
  required StoreExecutor executor,
  required PendingPlanLookup planFor,
  required DateTime now,
  Duration retention = kInverseRetention,
}) async {
  var purged = 0;
  try {
    purged = await journal.purgeInverseOlderThan(retention, now: now);
  } on Exception {
    // Saklama başarısızsa Recovery yine de çalışır (ters bilgi kalır).
  }
  final recovered = await Recovery.run(executor, planFor);
  return WriteGateStartupResult(purgedRows: purged, recoveredRows: recovered);
}
