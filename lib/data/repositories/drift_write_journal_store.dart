/// LIFE-099b — yazım günlüğünün Drift deposu (StoreExecutor'ın günlük
/// yöntemleri). Veri yöntemleri (read/write/delete) bu dilimde YOK; veri
/// yürütücüsüyle birleştirme [DriftJournalExecutor] ile yapılır.
library;

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_erasure_debts.dart';
import 'package:lifeos/domain/write_gate/inverse_cipher.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// What a journal row says without its undo data.
final class JournalTrace {
  const JournalTrace({
    required this.journalId,
    required this.records,
    required this.ownerRef,
    required this.kind,
    required this.ts,
    required this.applied,
    required this.open,
    required this.deletes,
  });

  final String journalId;
  final Set<String> records;
  final String ownerRef;
  final String kind;
  final int ts;
  final bool applied;

  /// The write has not ended yet.
  final bool open;
  final bool deletes;
}

/// L2-045: a journal row that an erasure writes is not newer than the note of
/// that erasure, which moves on with it in the same transaction.
Future<void> noteErasureRow(
  AppDatabase db,
  String recordId,
  String ownerRef,
  int ts,
) async {
  final own = {
    for (final id in recordIdsOfJournal(recordId))
      if (RecordErasureHook.belongsToErasure(id, ownerRef)) id,
  };
  if (own.isEmpty) return;
  await LegacyErasureDebts(db).cutFollows(own, ownerRef, ts);
}

class DriftWriteJournalStore {
  DriftWriteJournalStore(this._db);

  final AppDatabase _db;

  Future<void> putJournal(JournalEntry e) => _db.transaction(() async {
    // Silinmiş (boş) ters bilgi ve kimlik geri yazılmaz: Recovery arka planda
    // bellekteki eski satırla durum güncellerken araya giren kalıcı silme
    // kaybolmasın.
    final existing = await (_db.select(
      _db.writeJournals,
    )..where((t) => t.journalId.equals(e.journalId))).getSingleOrNull();
    final inverse = existing != null && existing.inverseEnc.isEmpty
        ? Uint8List(0)
        : e.inverseEnc;
    final erased = existing != null && existing.recordId.isEmpty;
    await _db
        .into(_db.writeJournals)
        .insertOnConflictUpdate(
          WriteJournalsCompanion.insert(
            journalId: e.journalId,
            ts: e.ts,
            source: e.source.name,
            origin: e.origin.name,
            kind: e.kind,
            op: e.op.name,
            recordId: erased ? '' : e.recordId,
            occurredAt: erased ? 0 : e.occurredAt,
            status: e.status.name,
            stepCount: e.stepCount,
            schemaVersion: e.schemaVersion,
            inverseEnc: inverse,
            // L2-038: the owner is written once; a later state update never
            // clears it.
            ownerRef:
                existing != null &&
                    (existing.ownerRef.isNotEmpty || e.ownerRef.isEmpty)
                ? const Value.absent()
                : Value(e.ownerRef),
            // L2-039: like the owner, written once and never cleared.
            undoOf: e.undoOf == null && existing != null
                ? const Value.absent()
                : Value(e.undoOf),
          ),
        );
    if (existing != null) return;
    await noteErasureRow(_db, e.recordId, e.ownerRef, e.ts);
  });

  Future<JournalEntry?> getJournal(String journalId) async {
    final row = await (_db.select(
      _db.writeJournals,
    )..where((t) => t.journalId.equals(journalId))).getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  Future<List<JournalEntry>> journalByStatus(JournalStatus status) async {
    final rows =
        await (_db.select(_db.writeJournals)
              ..where((t) => t.status.equals(status.name))
              ..orderBy([
                (t) => OrderingTerm.asc(t.ts),
                (t) => OrderingTerm.asc(t.journalId),
              ]))
            .get();
    // Bozuk/ileri sürüm satırı (bilinmeyen source/origin/op) atlanır; tek
    // satır tüm Recovery'yi düşürmesin. Satır silinmez, değer yazılmaz.
    final out = <JournalEntry>[];
    for (final r in rows) {
      try {
        out.add(_fromRow(r));
      } on FormatException {
        continue;
      }
    }
    return out;
  }

  Future<bool> isStepDone(String idempotencyKey, int stepNo) async {
    final row =
        await (_db.select(_db.writeJournalSteps)..where(
              (t) =>
                  t.idempotencyKey.equals(idempotencyKey) &
                  t.stepNo.equals(stepNo),
            ))
            .getSingleOrNull();
    return row != null;
  }

  Future<void> markStepDone(String idempotencyKey, int stepNo) async {
    await _db
        .into(_db.writeJournalSteps)
        .insertOnConflictUpdate(
          WriteJournalStepsCompanion.insert(
            idempotencyKey: idempotencyKey,
            stepNo: stepNo,
          ),
        );
  }

  /// Saklama (LIFE-099 yol satırı): süresi dolan uygulanmış/geri alınmış/
  /// başarısız satırların `inverseEnc` baytı boşaltılır. Satır meta (kimlik,
  /// durum, zaman) KALIR: denetim izi sürer, yalnız önceki değer gider.
  /// `intent`/`compensating` satırlarına dokunulmaz. Boşaltılan satır sayısı.
  ///
  /// L2-045: a deletion that could be undone until now is over with it; the
  /// copy of the old store is told in the same step.
  Future<int> purgeInverseOlderThan(Duration maxAge, {required DateTime now}) {
    final cutoff = now.millisecondsSinceEpoch - maxAge.inMilliseconds;
    return _db.transaction(() async {
      final debts = LegacyErasureDebts(_db);
      if (await debts.wanted) {
        for (final e in (await _overAt(cutoff)).entries) {
          await debts.note(LegacyDebtSort.over, e.value, e.key);
        }
      }
      return _purge(cutoff);
    });
  }

  /// The deletions whose undo data ends with [cutoff], by owner. Whether one
  /// is still the last thing known about its record is asked when the note is
  /// settled ([LegacyErasureDebts.proofOf]).
  Future<Map<String, Set<String>>> _overAt(int cutoff) async {
    final j = _db.writeJournals;
    final q = _db.selectOnly(j, distinct: true)
      ..addColumns([j.recordId, j.ownerRef])
      ..where(
        j.ts.isSmallerThanValue(cutoff) &
            j.status.equals(JournalStatus.applied.name) &
            j.op.equals(WriteOp.delete.name) &
            j.recordId.equals('').not() &
            j.inverseEnc.equals(Uint8List(0)).not(),
      );
    final out = <String, Set<String>>{};
    for (final r in await q.get()) {
      (out[r.read<String>(j.ownerRef)!] ??= {}).addAll(
        recordIdsOfJournal(r.read(j.recordId)!),
      );
    }
    return out;
  }

  Future<int> _purge(int cutoff) {
    return (_db.update(_db.writeJournals)..where(
          (t) =>
              t.ts.isSmallerThanValue(cutoff) &
              t.status.isIn([
                JournalStatus.applied.name,
                JournalStatus.rolledBack.name,
                JournalStatus.failed.name,
              ]) &
              t.inverseEnc.equals(Uint8List(0)).not(),
        ))
        .write(WriteJournalsCompanion(inverseEnc: Value(Uint8List(0))));
  }

  /// Kayıt kalıcı silinince o kaydın bütün günlük satırları (her durumda) tek
  /// güncellemede kimliksiz ize döner: ters bilgi, kayıt kimliği ve olay zamanı
  /// boşalır. Kalan: ne zaman, hangi kaynaktan, hangi tür/işlem, hangi sonuç.
  ///
  /// L2-039: with [ownerRef] only the rows of that owner and rows without an
  /// owner (`''`, written before the owner column) are emptied; rows of
  /// another owner with the same record id keep their undo data. Null: every
  /// row of the id. A row that names several records goes with any of them.
  Future<int> eraseRecordTrace(String recordId, {String? ownerRef}) =>
      (_db.update(_db.writeJournals)..where(
            (t) =>
                (t.recordId.equals(recordId) | _names(t, recordId)) &
                (ownerRef == null
                    ? const Constant(true)
                    : t.ownerRef.isIn([ownerRef, ''])),
          ))
          .write(
            WriteJournalsCompanion(
              inverseEnc: Value(Uint8List(0)),
              recordId: const Value(''),
              occurredAt: const Value(0),
            ),
          );

  /// Every row of [ownerRef], whose account is being deleted: with the
  /// records goes what an undo would bring back (L2-094). Count of the rows.
  Future<int> deleteOwner(String ownerRef) => (_db.delete(
    _db.writeJournals,
  )..where((t) => t.ownerRef.equals(ownerRef))).go();

  /// Empties, like [eraseRecordTrace], the rows [theirs] picks (by journal
  /// id) out of those of [owners], oldest first. With [finishedOnly] a write
  /// still under way keeps its row, and nothing is asked while no row holds
  /// undo data.
  Future<int> eraseTracesOf(
    Set<String> owners,
    Future<Set<String>> Function(List<JournalTrace> rows) theirs, {
    bool finishedOnly = false,
  }) => _db.transaction(() async {
    final j = _db.writeJournals;
    final empty = j.inverseEnc.equals(Uint8List(0));
    final q = _db.selectOnly(j)
      ..addColumns([
        j.journalId,
        j.recordId,
        j.ownerRef,
        j.kind,
        j.op,
        j.status,
        j.ts,
        empty,
      ])
      ..where(j.ownerRef.isIn(owners) & j.recordId.equals('').not())
      ..orderBy([OrderingTerm.asc(j.ts), OrderingTerm.asc(j.rowId)]);
    final found = await q.get();
    if (found.isEmpty ||
        finishedOnly && found.every((r) => r.read(empty) ?? false)) {
      return 0;
    }
    final rows = [
      for (final r in found)
        JournalTrace(
          journalId: r.read(j.journalId)!,
          records: recordIdsOfJournal(r.read(j.recordId)!),
          ownerRef: r.read(j.ownerRef)!,
          kind: r.read(j.kind)!,
          ts: r.read(j.ts)!,
          applied: r.read(j.status) == JournalStatus.applied.name,
          open: {
            JournalStatus.intent.name,
            JournalStatus.compensating.name,
          }.contains(r.read(j.status)),
          deletes: r.read(j.op) == WriteOp.delete.name,
        ),
    ];
    final gone = await theirs(rows);
    var emptied = 0;
    for (final row in rows) {
      if (!gone.contains(row.journalId) || finishedOnly && row.open) continue;
      emptied +=
          await (_db.update(
            j,
          )..where((t) => t.journalId.equals(row.journalId))).write(
            WriteJournalsCompanion(
              inverseEnc: Value(Uint8List(0)),
              recordId: const Value(''),
              occurredAt: const Value(0),
            ),
          );
    }
    return emptied;
  });

  /// Which records the rows of [ownerRef] name, with their kind.
  Future<Set<(String, String)>> recordsNamedBy(String ownerRef) async {
    final j = _db.writeJournals;
    final q = _db.selectOnly(j, distinct: true)
      ..addColumns([j.kind, j.recordId])
      ..where(j.ownerRef.equals(ownerRef) & j.recordId.equals('').not());
    return {
      for (final r in await q.get())
        for (final id in recordIdsOfJournal(r.read(j.recordId)!))
          (r.read(j.kind)!, id),
    };
  }

  /// Everything, also rows that name no owner and the marks of done steps.
  /// Only for an erase after which nobody has records on this phone.
  Future<void> deleteAll() => _db.transaction(() async {
    await _db.delete(_db.writeJournals).go();
    await _db.delete(_db.writeJournalSteps).go();
  });

  /// The row names [recordId] among several records.
  static Expression<bool> _names($WriteJournalsTable t, String recordId) {
    const edge = Constant(kJournalIdSeparator);
    return FunctionCallExpression<int>('instr', [
      edge + t.recordId + edge,
      Constant('$kJournalIdSeparator$recordId$kJournalIdSeparator'),
    ]).isBiggerThanValue(0);
  }

  /// L2-151: an APPLIED row that undoes [journalId] exists (the entry was
  /// undone). An undo that failed or was rolled back never counts.
  Future<bool> hasUndoOf(String journalId) async =>
      await (_db.select(_db.writeJournals)
            ..where(
              (t) =>
                  t.undoOf.equals(journalId) &
                  t.status.equals(JournalStatus.applied.name),
            )
            ..limit(1))
          .getSingleOrNull() !=
      null;

  /// [ids] içinden, günlükte HÂLÂ satırı bulunan kayıt kimlikleri (yalnız
  /// `recordId` okunur). Kalıcı silme süpürmesini sınırlar; parçalı sorgu
  /// (SQLite değişken sınırı).
  Future<Set<String>> recordIdsInJournal(Iterable<String> ids) async {
    final all = ids.toSet().toList();
    final found = <String>{};
    for (var i = 0; i < all.length; i += 500) {
      final chunk = all.sublist(i, i + 500 > all.length ? all.length : i + 500);
      final q = _db.selectOnly(_db.writeJournals, distinct: true)
        ..addColumns([_db.writeJournals.recordId])
        ..where(_db.writeJournals.recordId.isIn(chunk));
      for (final row in await q.get()) {
        found.add(row.read(_db.writeJournals.recordId)!);
      }
    }
    // Rows that name several records.
    final id = _db.writeJournals.recordId;
    final joined = _db.selectOnly(_db.writeJournals, distinct: true)
      ..addColumns([id])
      ..where(
        FunctionCallExpression<int>('instr', [
          id,
          const Constant(kJournalIdSeparator),
        ]).isBiggerThanValue(0),
      );
    final asked = all.toSet();
    for (final row in await joined.get()) {
      found.addAll(recordIdsOfJournal(row.read(id)!).where(asked.contains));
    }
    return found;
  }

  static T _by<T extends Enum>(List<T> values, String n) => values.firstWhere(
    (v) => v.name == n,
    orElse: () => throw FormatException('bilinmeyen değer: $n'),
  );

  static JournalEntry _fromRow(WriteJournalRow r) => JournalEntry(
    journalId: r.journalId,
    ts: r.ts,
    source: _by(WriteSource.values, r.source),
    origin: _by(WriteOrigin.values, r.origin),
    kind: r.kind,
    op: _by(WriteOp.values, r.op),
    recordId: r.recordId,
    occurredAt: r.occurredAt,
    status: _by(JournalStatus.values, r.status),
    stepCount: r.stepCount,
    schemaVersion: r.schemaVersion,
    inverseEnc: r.inverseEnc,
    ownerRef: r.ownerRef,
    undoOf: r.undoOf,
  );
}

/// Günlük yöntemleri [journal] deposuna, veri yöntemleri [data] yürütücüsüne
/// giden bileşik yürütücü. Gerçek veri yürütücüleri sonraki dilimdedir.
class DriftJournalExecutor implements StoreExecutor, InverseCipherHolder {
  /// Üretim kurucusu: şifre ZORUNLU (null verilemez).
  DriftJournalExecutor({
    required this.journal,
    required this.data,
    required InverseCipher this.inverseCipher,
    this.onJournalMutation,
  });

  /// Şifresiz eski yol: YALNIZ testte.
  @visibleForTesting
  DriftJournalExecutor.unsealedForTest({
    required this.journal,
    required this.data,
    this.onJournalMutation,
  }) : inverseCipher = null;

  @override
  final InverseCipher? inverseCipher;

  final DriftWriteJournalStore journal;
  final StoreExecutor data;

  /// Test kancası: her günlük/adım yazımından ÖNCE çağrılır (çökme enjeksiyonu).
  final void Function()? onJournalMutation;

  @override
  Future<Map<String, Object?>?> read(StoreKind store, String target) =>
      data.read(store, target);

  @override
  Future<void> write(
    StoreKind store,
    String target,
    Map<String, Object?> payload,
  ) => data.write(store, target, payload);

  @override
  Future<void> delete(StoreKind store, String target) =>
      data.delete(store, target);

  @override
  Future<void> putJournal(JournalEntry entry) {
    onJournalMutation?.call();
    return journal.putJournal(entry);
  }

  @override
  Future<JournalEntry?> getJournal(String journalId) =>
      journal.getJournal(journalId);

  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus status) =>
      journal.journalByStatus(status);

  @override
  Future<bool> isStepDone(String idempotencyKey, int stepNo) =>
      journal.isStepDone(idempotencyKey, stepNo);

  @override
  Future<void> markStepDone(String idempotencyKey, int stepNo) {
    onJournalMutation?.call();
    return journal.markStepDone(idempotencyKey, stepNo);
  }
}
