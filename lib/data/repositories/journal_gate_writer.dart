/// L2-041 — günlük listesinin (ana kutu, `<kapsam>::journal_entries`) tek
/// yazma kapısı girişi. Liste TEK kayıttır (eski depo böyle tutar ve sayan
/// odur): kimlik [recordId], hedef `journal/<kapsam>/journal_entries`. Akış
/// [TrackerEntryGateWriter.commitRecord] ile ORTAKTIR.
///
/// - [save]: bir girişi ekler ya da aynı kimlikli girişi değiştirir. Kapsam
///   başta BİR KEZ alınır (günlük satırının sahibi o kapsamdır). Yeni liste
///   ASIL yazım anında, kilit içinde güncel listeden yeniden kurulur: arada
///   başka bir giriş yazıldıysa o kaybolmaz. Kapı yokken eski yol
///   (`HiveService.writeJournalEntries`, aynı kapsama).
/// - [erase]: bir girişi KALICI siler (sert silme, yaşam tarzı silmesiyle
///   aynı kural): kapıdan geçmez, çünkü günlük satırının geri alma verisi
///   silinen metni tutardı. Kayıt kilidi ve hesap bariyeri altında listeden
///   çıkarılır, sonra listenin bütün günlük satırlarının ters bilgisi
///   boşaltılır (önceki yazımların geri alma verisi de silinen metni
///   taşıyabilir).
library;

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Güncel listeyi alır, yazılacak listeyi verir (girişleri biçimlendirme
/// çağıranındır).
typedef JournalListEdit =
    List<Map<String, dynamic>> Function(List<Map<String, dynamic>> current);

abstract final class JournalGateWriter {
  static const String kind = 'journal';
  static const String recordId = TrackerHiveExecutor.journalListId;
  static const String _box = TrackerHiveExecutor.journalBox;

  static List<Map<String, dynamic>> _current(String scope) =>
      readJournalListInScope(scope) ?? const [];

  /// [scope]'un listesine [edit] uygular ve yazar.
  static Future<void> save(String scope, JournalListEdit edit) async {
    final ex = TrackerEntryGateWriter.executor;
    if (ex == null) {
      return HiveService.writeJournalEntries(
        edit(_current(scope)),
        scope: scope,
      );
    }
    Map<String, dynamic> stored() => {'entries': edit(_current(scope))};
    final exists = readJournalListInScope(scope) != null;
    return TrackerEntryGateWriter.commitRecord(
      ex,
      box: _box,
      kind: kind,
      label: 'journal',
      scope: scope,
      id: recordId,
      stored: stored(),
      op: exists ? WriteOp.update : WriteOp.create,
      occurredAt: null,
      direct: () => putJournalListInScope(scope, edit(_current(scope))),
      freshStored: stored,
    );
  }

  /// [scope]'un listesinden [where]'e uyan girişleri kalıcı siler. Liste
  /// yoksa hiçbir şey yazılmaz. Silinen giriş sayısını verir.
  static Future<int> erase(
    String scope,
    bool Function(Map<String, dynamic> entry) where,
  ) => RecordErasureHook.guard<int>([recordId], () async {
    final current = readJournalListInScope(scope);
    if (current == null || current.isEmpty) return 0;
    final kept = [
      for (final e in current)
        if (!where(e)) e,
    ];
    final removed = current.length - kept.length;
    if (removed == 0) return 0;
    await putJournalListInScope(scope, kept);
    await RecordErasureHook.erased(recordId);
    return removed;
  });
}
