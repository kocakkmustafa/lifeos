/// Depo erişim portu (soyut). Gerçek Hive/Drift/Brain yürütücüleri sonraki
/// dilimlerdedir; testte sahte bellek yürütücüsü kullanılır.
library;

import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

abstract class StoreExecutor {
  /// Hedefin şimdiki değeri; yoksa null.
  Future<Map<String, Object?>?> read(StoreKind store, String target);

  /// Hedefi yazar (put; aynı değer iki kez yazılırsa sonuç aynı).
  Future<void> write(
    StoreKind store,
    String target,
    Map<String, Object?> payload,
  );

  Future<void> delete(StoreKind store, String target);

  Future<void> putJournal(JournalEntry entry);
  Future<JournalEntry?> getJournal(String journalId);
  Future<List<JournalEntry>> journalByStatus(JournalStatus status);

  /// Adım idempotans işareti (idempotencyKey + adımNo).
  Future<bool> isStepDone(String idempotencyKey, int stepNo);
  Future<void> markStepDone(String idempotencyKey, int stepNo);
}
