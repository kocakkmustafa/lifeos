/// L2-041 — günlük listesinin (ana kutu, `<kapsam>::journal_entries`) tek
/// yazma kapısı girişi. Liste TEK kayıttır (eski depo böyle tutar ve sayan
/// odur): kimlik [recordIdFor] (sahibe bağlı: bir hesabın kalıcı silmesi
/// başka hesabın günlük satırlarına dokunmaz), hedef
/// `journal/<kapsam>/<kimlik>`. Akış [TrackerEntryGateWriter.commitRecord] ile
/// ORTAKTIR.
///
/// - [save]: bir girişi ekler ya da aynı kimlikli girişi değiştirir. Kapsam
///   çağıranda başta BİR KEZ alınır (günlük satırının sahibi o kapsamdır).
///   Yeni liste ASIL yazım anında, kilit içinde güncel listeden yeniden
///   kurulur: arada başka bir giriş yazıldıysa o kaybolmaz. Kapı yokken eski
///   yol (`HiveService.writeJournalEntries`, aynı kapsama).
/// - [erase]: bir girişi KALICI siler (sert silme, yaşam tarzı silmesiyle
///   aynı kural): kapıdan geçmez, çünkü günlük satırının geri alma verisi
///   silinen metni tutardı. Kayıt kilidi ve hesap bariyeri altında listeden
///   çıkarılır, sonra listenin bütün günlük satırlarının ters bilgisi
///   boşaltılır (önceki yazımların geri alma verisi de silinen metni
///   taşıyabilir). Silmeden ÖNCE planlanıp SONRA işlenen bir [save]'in
///   günlük satırı silinen metni planındaki yükte taşıyabilir: [save] bunu
///   görür ve işledikten sonra boşaltmayı yineler.
library;

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// The entry a change was asked for is no longer in the list. An
/// [Exception], so the gate takes the step back.
class JournalEntryGone implements Exception {
  const JournalEntryGone();
}

/// Güncel listeyi alır, yazılacak listeyi verir (girişleri biçimlendirme
/// çağıranındır).
typedef JournalListEdit =
    List<Map<String, dynamic>> Function(List<Map<String, dynamic>> current);

abstract final class JournalGateWriter {
  static const String kind = 'journal';
  static const String _box = TrackerHiveExecutor.journalBox;

  /// [scope]'un listesinin kayıt kimliği: `journal_entries@<sahip>`.
  static String recordIdFor(String scope) =>
      '${TrackerHiveExecutor.journalListId}@${ownerRefForScope(scope)}';

  /// Kalıcı silme sayacı (sahip kimliği → sayı); [save] işlem sırasında
  /// değiştiyse boşaltmayı yineler.
  static final Map<String, int> _erasures = {};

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
    final id = recordIdFor(scope);
    final erasuresBefore = _erasures[id] ?? 0;
    Map<String, dynamic> stored() => {'entries': edit(_current(scope))};
    await RecordErasureHook.stands({
      for (final e in edit(_current(scope)))
        if (e['id'] case final String entry) entry,
    }, ownerRefForScope(scope));
    final exists = readJournalListInScope(scope) != null;
    try {
      await TrackerEntryGateWriter.commitRecord(
        ex,
        box: _box,
        kind: kind,
        label: 'journal',
        scope: scope,
        id: id,
        stored: stored(),
        op: exists ? WriteOp.update : WriteOp.create,
        occurredAt: null,
        direct: () => putJournalListInScope(scope, edit(_current(scope))),
        freshStored: stored,
      );
    } finally {
      if ((_erasures[id] ?? 0) != erasuresBefore) {
        await RecordErasureHook.guard<void>([
          id,
        ], () => RecordErasureHook.erased(id));
      }
    }
  }

  /// L2-156 — adds [entry] (its `id` set) to [scope]'s list as ONE gated
  /// write under [idempotencyKey]: a repeated key answers duplicate and
  /// writes nothing; an entry with that id already in the list is not added
  /// again. Without a gate nothing is written ([WriteStatus.rejected]); a
  /// gate that refuses or fails writes nothing either ([WriteStatus.failed]),
  /// never the old way without a journal row.
  static Future<WriteResult> addKeyed(
    String scope,
    Map<String, dynamic> entry, {
    required String idempotencyKey,
    WriteSource source = WriteSource.import,
    int? occurredAt,
  }) async {
    final ex = TrackerEntryGateWriter.executor;
    if (ex == null) {
      return const WriteResult(status: WriteStatus.rejected, error: 'no_gate');
    }
    List<Map<String, dynamic>> edit(List<Map<String, dynamic>> current) => [
      for (final e in current)
        if (e['id'] != entry['id']) e,
      entry,
    ];
    final id = recordIdFor(scope);
    final erasuresBefore = _erasures[id] ?? 0;
    Map<String, dynamic> stored() => {'entries': edit(_current(scope))};
    if (entry['id'] case final String added) {
      await RecordErasureHook.stands({added}, ownerRefForScope(scope));
    }
    final exists = readJournalListInScope(scope) != null;
    // No old way here: an entry without its journal row could never be
    // undone, so a gate that refuses or fails writes nothing.
    var refused = false;
    try {
      final r = await TrackerEntryGateWriter.commitRecordResult(
        ex,
        idempotencyKey: idempotencyKey,
        box: _box,
        kind: kind,
        label: 'journal',
        scope: scope,
        id: id,
        stored: stored(),
        op: exists ? WriteOp.update : WriteOp.create,
        occurredAt: occurredAt,
        direct: () async => refused = true,
        freshStored: stored,
        source: source,
      );
      return refused
          ? const WriteResult(status: WriteStatus.failed, error: 'gate_refused')
          : r;
    } on StateError catch (e) {
      return WriteResult(status: WriteStatus.failed, error: '${e.runtimeType}');
    } finally {
      if ((_erasures[id] ?? 0) != erasuresBefore) {
        await RecordErasureHook.guard<void>([
          id,
        ], () => RecordErasureHook.erased(id));
      }
    }
  }

  /// L2-080 — changes the entry [entryId] of [scope]'s list ([edit]), or
  /// takes it out ([edit] null), as ONE gated write under [idempotencyKey]:
  /// the list is built from what it holds at the write, so every other entry
  /// stays, and the undo puts back this entry alone. An entry that is gone
  /// writes nothing (rejected 'gone').
  static Future<WriteResult> changeKeyed(
    String scope,
    String entryId, {
    required String idempotencyKey,
    Map<String, dynamic> Function(Map<String, dynamic> entry)? edit,
    WriteSource source = WriteSource.ui,
    int? occurredAt,
  }) async {
    final ex = TrackerEntryGateWriter.executor;
    if (ex == null) {
      return const WriteResult(status: WriteStatus.rejected, error: 'no_gate');
    }
    const refused = WriteResult(status: WriteStatus.rejected, error: 'gone');
    bool there() => _current(scope).any((e) => e['id'] == entryId);
    if (!there()) return refused;
    Map<String, dynamic> stored() => {
      'entries': [
        for (final e in _current(scope))
          if (e['id'] != entryId) e else if (edit != null) edit(e),
      ],
    };
    final id = recordIdFor(scope);
    final erasuresBefore = _erasures[id] ?? 0;
    var gone = false, direct = false;
    try {
      final r = await TrackerEntryGateWriter.commitRecordResult(
        ex,
        idempotencyKey: idempotencyKey,
        box: _box,
        kind: kind,
        label: 'journal',
        scope: scope,
        id: id,
        stored: stored(),
        op: WriteOp.update,
        occurredAt: occurredAt,
        direct: () async => direct = true,
        freshStored: stored,
        guardForward: () {
          if (there()) return;
          gone = true;
          throw const JournalEntryGone();
        },
        source: source,
      );
      if (gone) return refused;
      if (edit == null && r.ok && r.journalId != null && !r.duplicate) {
        await RecordErasureHook.taken(
          entryId,
          ownerRefForScope(scope),
          r.journalId!,
        );
      }
      return direct
          ? const WriteResult(status: WriteStatus.failed, error: 'gate_refused')
          : r;
    } on StateError catch (e) {
      return gone
          ? refused
          : WriteResult(status: WriteStatus.failed, error: '${e.runtimeType}');
    } finally {
      if ((_erasures[id] ?? 0) != erasuresBefore) {
        await RecordErasureHook.guard<void>([
          id,
        ], () => RecordErasureHook.erased(id));
      }
    }
  }

  /// [scope]'un listesinden [where]'e uyan girişleri kalıcı siler. Liste
  /// yoksa hiçbir şey yazılmaz. Silinen giriş sayısını verir.
  static Future<int> erase(
    String scope,
    bool Function(Map<String, dynamic> entry) where,
  ) {
    final id = recordIdFor(scope);
    return RecordErasureHook.guard<int>([id], () async {
      final current = readJournalListInScope(scope);
      if (current == null || current.isEmpty) return 0;
      final kept = [
        for (final e in current)
          if (!where(e)) e,
      ];
      final removed = current.length - kept.length;
      if (removed == 0) return 0;
      _erasures[id] = (_erasures[id] ?? 0) + 1;
      await RecordErasureHook.erasing([
        id,
        for (final e in current)
          if (e['id'] case final String entry when !kept.contains(e)) entry,
      ], ownerRef: ownerRefForScope(scope));
      await putJournalListInScope(scope, kept);
      await RecordErasureHook.erased(id);
      // An earlier copy can hold the entry in another list (a guest's).
      for (final e in current) {
        if (e['id'] case final String entry when !kept.contains(e)) {
          await RecordErasureHook.forgotten(
            entry,
            ownerRef: ownerRefForScope(scope),
          );
        }
      }
      return removed;
    });
  }
}
