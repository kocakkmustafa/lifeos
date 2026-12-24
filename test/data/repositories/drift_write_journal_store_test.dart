// LIFE-099b — Drift yazım günlüğü: gerçek geçici dosya veritabanında gidiş-dönüş,
// K3 çökme enjeksiyonu (kapat/yeniden aç/Recovery), telafi satırı, K4 idempotans
// ve v24→v25 eklemeli göç. Gerçek zamanlayıcı/sleep yok.
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/write_commit.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

/// Çökme sayacı: günlük/adım yazımı ve veri yazımı aynı sayaçta.
class _World {
  int count = 0;
  int? crashAt;
  void tick() {
    if (crashAt == count) throw SimulatedCrash();
    count++;
  }
}

/// Hive/Brain yerine geçen, süreç ölümünden etkilenmeyen bellek içi depo.
class _Data extends FakeExecutor {
  _Data(this.world);
  _World world;

  @override
  Future<void> write(StoreKind s, String t, Map<String, Object?> p) {
    world.tick();
    return super.write(s, t, p);
  }

  @override
  Future<void> delete(StoreKind s, String t) {
    world.tick();
    return super.delete(s, t);
  }
}

late Directory _dir;
late File _file;

AppDatabase _open() => AppDatabase.forTesting(NativeDatabase(_file));

DriftJournalExecutor _exec(AppDatabase db, _Data data, _World w) =>
    DriftJournalExecutor.unsealedForTest(
      journal: DriftWriteJournalStore(db),
      data: data,
      onJournalMutation: w.tick,
    );

Future<_Data> _seededData() async {
  final w = _World();
  final data = _Data(w);
  final db = _open();
  await WriteGate.commit(
    planOf(makeReq(key: 'seed', amount: 100)),
    _exec(db, data, w),
  );
  await db.close();
  return data;
}

void main() {
  setUp(() {
    _dir = Directory.systemTemp.createTempSync('wj_');
    _file = File('${_dir.path}/j.db');
  });
  tearDown(() {
    if (_dir.existsSync()) _dir.deleteSync(recursive: true);
  });

  test('L2-039: owner_ref and undo_of survive every later state update, also '
      'one that names no owner or another owner', () async {
    JournalEntry entry(
      JournalStatus st,
      String owner, {
      String? undoOf,
      String id = 'j-own',
    }) => JournalEntry(
      journalId: id,
      ts: kNow,
      source: WriteSource.ui,
      origin: WriteOrigin.confirmed,
      kind: 'movement',
      op: WriteOp.update,
      recordId: kRecId,
      occurredAt: kNow,
      status: st,
      stepCount: 1,
      schemaVersion: 1,
      inverseEnc: Uint8List.fromList([1, 2, 3]),
      ownerRef: owner,
      undoOf: undoOf,
    );
    final db = _open();
    addTearDown(db.close);
    final store = DriftWriteJournalStore(db);
    await store.putJournal(
      entry(JournalStatus.intent, 'acct:a', undoOf: 'j-first'),
    );
    await store.putJournal(entry(JournalStatus.compensating, ''));
    expect((await store.getJournal('j-own'))!.ownerRef, 'acct:a');
    await store.putJournal(entry(JournalStatus.rolledBack, 'acct:b'));
    final kept = (await store.getJournal('j-own'))!;
    expect(kept.status, JournalStatus.rolledBack);
    expect(kept.ownerRef, 'acct:a');
    expect(kept.undoOf, 'j-first');

    // A row written before the owner column (owner '') takes the first
    // owner that names one, and keeps it.
    await store.putJournal(entry(JournalStatus.intent, '', id: 'j-old'));
    await store.putJournal(entry(JournalStatus.applied, 'acct:a', id: 'j-old'));
    await store.putJournal(entry(JournalStatus.applied, 'acct:b', id: 'j-old'));
    expect((await store.getJournal('j-old'))!.ownerRef, 'acct:a');
  });

  test('schema is v25 and the journal tables start empty', () async {
    final db = _open();
    addTearDown(db.close);
    expect(db.schemaVersion, 28);
    for (final t in ['write_journals', 'write_journal_steps']) {
      final n = await db
          .customSelect('SELECT COUNT(*) AS n FROM $t')
          .getSingle();
      expect(n.read<int>('n'), 0, reason: t);
    }
    final idx = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type='index' "
          "AND name='idx_write_journals_status'",
        )
        .get();
    expect(idx, hasLength(1));
  });

  test(
    'gidiş-dönüş: tüm alanlar ve inverseEnc bayt bayt, yeniden açılışta',
    () async {
      final bytes = Uint8List.fromList([for (var i = 0; i < 256; i++) i]);
      final entries = [
        for (final (i, st) in JournalStatus.values.indexed)
          JournalEntry(
            journalId: 'j-$i',
            ts: kNow + i,
            source: WriteSource.values[i % WriteSource.values.length],
            origin: WriteOrigin.values[i % 2],
            kind: 'movement',
            op: WriteOp.values[i % 3],
            recordId: kRecId,
            occurredAt: kNow - 7 - i,
            status: st,
            stepCount: 2 + i,
            schemaVersion: 1,
            inverseEnc: i == 0 ? Uint8List(0) : bytes,
          ),
      ];
      var db = _open();
      var store = DriftWriteJournalStore(db);
      for (final e in entries) {
        await store.putJournal(e);
      }
      await store.markStepDone('k', 0);
      await store.markStepDone('k', 0); // tekrar: tek satır
      await db.close();

      db = _open();
      addTearDown(db.close);
      store = DriftWriteJournalStore(db);
      for (final e in entries) {
        final got = (await store.getJournal(e.journalId))!;
        expect(got.toJson(), e.toJson());
        expect(got.inverseEnc, e.inverseEnc);
        expect(
          (await store.journalByStatus(e.status)).map((x) => x.journalId),
          [e.journalId],
        );
      }
      expect(await store.getJournal('yok'), isNull);
      expect(await store.isStepDone('k', 0), isTrue);
      expect(await store.isStepDone('k', 1), isFalse);
      // upsert: durum güncellenir, satır çoğalmaz
      await store.putJournal(
        entries[0].copyWith(status: JournalStatus.applied),
      );
      expect(await store.journalByStatus(JournalStatus.intent), isEmpty);
      final n = await db
          .customSelect('SELECT COUNT(*) AS n FROM write_journals')
          .getSingle();
      expect(n.read<int>('n'), entries.length);
    },
  );

  group('K3 çökme enjeksiyonu: kapat, aynı dosyadan aç, Recovery', () {
    Future<void> sweep(WriteOp op, bool withPlan) async {
      // Yeni sözleşme: create kayıt yokken, update doğru önceki revizyonla
      // (tohum kaydı revizyon 1).
      final plan = planOf(
        makeReq(
          op: op,
          key: 'c',
          amount: 777,
          recordId: op == WriteOp.create ? kRecId2 : kRecId,
          previousRevision: op == WriteOp.update ? 1 : null,
        ),
      );
      // Çökmesiz referanslar
      final refData = await _seededData();
      final initial = refData.snapshot();
      final w0 = _World();
      refData.world = w0;
      final refDb = _open();
      final refEx = _exec(refDb, refData, w0);
      await WriteGate.commit(plan, refEx);
      final applied = refData.snapshot();
      final total = w0.count;
      await refDb.close();
      _file.deleteSync();
      expect(total, greaterThanOrEqualTo(6));

      for (var n = 0; n <= total; n++) {
        if (_file.existsSync()) _file.deleteSync();
        final data = await _seededData();
        final w = _World();
        data.world = w;
        var db = _open();
        w.crashAt = n;
        try {
          await WriteGate.commit(plan, _exec(db, data, w));
        } on SimulatedCrash {
          // süreç ölümü
        }
        await db.close(); // süreç ölür
        w.crashAt = null;

        db = _open(); // aynı dosyadan yeniden açılış
        final ex = _exec(db, data, w);
        await Recovery.run(ex, (id) async => withPlan ? plan : null);
        final j = await ex.getJournal('j-c');
        final snap = data.snapshot();
        if (j == null) {
          expect(snap, initial, reason: 'n=$n günlüksüz');
        } else if (j.status == JournalStatus.applied) {
          expect(snap, applied, reason: 'n=$n applied');
        } else {
          expect(j.status, JournalStatus.rolledBack, reason: 'n=$n');
          expect(snap, initial, reason: 'n=$n rolledBack');
        }
        if (withPlan && j != null) {
          expect(j.status, JournalStatus.applied, reason: 'n=$n');
        }
        expect(await ex.journalByStatus(JournalStatus.intent), isEmpty);
        expect(await ex.journalByStatus(JournalStatus.compensating), isEmpty);
        // çift kayıt 0: bir günlük satırı en çok
        final c = await db
            .customSelect(
              "SELECT COUNT(*) AS n FROM write_journals WHERE journal_id='j-c'",
            )
            .getSingle();
        expect(c.read<int>('n'), lessThanOrEqualTo(1));
        await db.close();
      }
    }

    for (final op in WriteOp.values) {
      test(
        '${op.name}: planla tamamlanır ya da geri alınır',
        () => sweep(op, true),
      );
      test('${op.name}: plansız geri alınır', () => sweep(op, false));
    }
  });

  test(
    'compensating satırı yeniden açılışta geri alınır (plan olsa da)',
    () async {
      final plan = planOf(
        makeReq(op: WriteOp.update, key: 'u', amount: 999, previousRevision: 1),
      );
      final data = await _seededData();
      final initial = data.snapshot();
      final w = _World();
      data.world = w;
      var db = _open();
      final ex = _exec(db, data, w);
      // adım 0 uygulandı ve telafi başladı: günlük compensating, veri yarım
      final prior = [
        for (final s in plan.steps)
          {
            'stepNo': s.stepNo,
            'store': s.store.name,
            'target': s.target,
            'prior': await data.read(s.store, s.target),
          },
      ];
      final intent = plan.journal.copyWith(
        status: JournalStatus.intent,
        inverseEnc: encodeInverse(prior),
      );
      await ex.putJournal(intent);
      await data.write(
        plan.steps[0].store,
        plan.steps[0].target,
        plan.steps[0].payload,
      );
      await ex.putJournal(intent.copyWith(status: JournalStatus.compensating));
      expect(data.snapshot(), isNot(initial));
      await db.close();

      db = _open();
      addTearDown(db.close);
      final n = await Recovery.run(_exec(db, data, w), (id) async => plan);
      expect(n, 1);
      expect(data.snapshot(), initial);
      final j = await DriftWriteJournalStore(
        db,
      ).getJournal(plan.journal.journalId);
      expect(j!.status, JournalStatus.rolledBack);
    },
  );

  test(
    'bozuk/ileri sürüm satırı Recovery\'yi düşürmez: sağlam satır kurtarılır',
    () async {
      final plan = planOf(makeReq(key: 'ok', amount: 11));
      final w = _World();
      final data = _Data(w);
      final db = _open();
      addTearDown(db.close);
      final ex = _exec(db, data, w);
      // Gerçek commit intent'i her zaman dolu ters bilgi taşır (boş = silinmiş).
      // Sağlam satır: commit'in yazdığı gibi tam ters bilgi (prior + written);
      // sürdürme yalnız günlüğe birebir uyan planla olur (LIFE-099a Codex P2).
      final inverse = [
        for (final s in plan.steps)
          {
            'stepNo': s.stepNo,
            'store': s.store.name,
            'target': s.target,
            'prior': await data.read(s.store, s.target),
            'written': s.op == WriteOp.delete ? null : s.payload,
          },
      ];
      await ex.putJournal(
        plan.journal.copyWith(
          status: JournalStatus.intent,
          inverseEnc: encodeInverse(inverse),
        ),
      );
      Future<void> raw(
        String id,
        String source,
        String status,
      ) => db.customStatement(
        'INSERT INTO write_journals (journal_id, ts, source, origin, kind, '
        'op, record_id, occurred_at, status, step_count, schema_version, '
        "inverse_enc) VALUES ('$id', 1, '$source', 'confirmed', 'movement', "
        "'create', 'r', 1, '$status', 1, 1, x'')",
      );
      await raw('j-bozuk-kaynak', 'yeni_kaynak', 'intent');
      await raw('j-bozuk-durum', 'chat', 'gelecek_durum');
      expect(
        (await ex.journalByStatus(
          JournalStatus.intent,
        )).map((j) => j.journalId),
        [plan.journal.journalId],
      );
      final n = await Recovery.run(ex, (id) async => plan);
      expect(n, 1);
      expect(
        (await ex.getJournal(plan.journal.journalId))!.status,
        JournalStatus.applied,
      );
      // bozuk satırlar silinmedi
      final c = await db
          .customSelect('SELECT COUNT(*) AS n FROM write_journals')
          .getSingle();
      expect(c.read<int>('n'), 3);
    },
  );

  test(
    'K4 idempotans yeniden açılış sonrası: tek kayıt, tek günlük satırı',
    () async {
      final plan = planOf(makeReq(key: 'dup', amount: 321));
      final w = _World();
      final data = _Data(w);
      var db = _open();
      final first = await WriteGate.commit(plan, _exec(db, data, w));
      expect(first.status, WriteStatus.applied);
      final writes = data.writes;
      final snap = data.snapshot();
      await db.close();

      db = _open();
      addTearDown(db.close);
      final again = await WriteGate.commit(plan, _exec(db, data, w));
      expect(again.duplicate, isTrue);
      expect(again.status, WriteStatus.applied);
      expect(data.writes, writes);
      expect(data.snapshot(), snap);
      final store = DriftWriteJournalStore(db);
      for (final s in plan.steps) {
        expect(await store.isStepDone(plan.idempotencyKey, s.stepNo), isTrue);
      }
      final n = await db
          .customSelect('SELECT COUNT(*) AS n FROM write_journals')
          .getSingle();
      expect(n.read<int>('n'), 1);
    },
  );

  test(
    'adım işareti yeniden açılışta kalıcıdır: yarım intent adımı tekrar yazmaz',
    () async {
      final plan = planOf(makeReq(key: 'half', amount: 55));
      final w = _World();
      final data = _Data(w);
      var db = _open();
      // intent(0) + adım0 write(1) + mark(2) sonra adım1 write'ta çök (3)
      w.crashAt = 3;
      try {
        await WriteGate.commit(plan, _exec(db, data, w));
      } on SimulatedCrash {
        // süreç ölümü
      }
      await db.close();
      w.crashAt = null;
      expect(data.writes, 1);

      db = _open();
      addTearDown(db.close);
      await Recovery.run(_exec(db, data, w), (id) async => plan);
      // adım 0 işaretliydi: yeniden yazılmadı; yalnız adım 1 eklendi
      expect(data.writes, 2);
      final j = await DriftWriteJournalStore(
        db,
      ).getJournal(plan.journal.journalId);
      expect(j!.status, JournalStatus.applied);
    },
  );

  test(
    'v24 database with old data upgrades to v25 without touching any row',
    () async {
      final first = _open();
      await first.customSelect('SELECT 1').get();
      await first.customStatement(
        "INSERT INTO app_settings (theme_mode, reduce_motion, "
        "onboarding_completed) VALUES ('dark', 1, 1), ('light', 0, 0)",
      );
      await first.customStatement('DROP TABLE write_journals');
      await first.customStatement('DROP TABLE write_journal_steps');
      await first.customStatement('PRAGMA user_version = 24');
      final before = await _digest(first);
      expect(before['app_settings'], hasLength(2));
      expect(before.containsKey('write_journals'), isFalse);
      await first.close();

      final second = _open();
      addTearDown(second.close);
      for (final t in ['write_journals', 'write_journal_steps']) {
        final n = await second
            .customSelect('SELECT COUNT(*) AS n FROM $t')
            .getSingle();
        expect(n.read<int>('n'), 0, reason: t);
      }
      final v = await second.customSelect('PRAGMA user_version').getSingle();
      expect(v.data.values.single, 28);
      expect(await _digest(second), before);
      final idx = await second
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='index' "
            "AND name='idx_write_journals_status'",
          )
          .get();
      expect(idx, hasLength(1));
      final integrity = await second
          .customSelect('PRAGMA integrity_check')
          .getSingle();
      expect(integrity.data.values.single, 'ok');
      // yeni tablo hemen kullanılabilir
      await DriftWriteJournalStore(second).markStepDone('x', 0);
      expect(await DriftWriteJournalStore(second).isStepDone('x', 0), isTrue);
    },
  );
}

Future<Map<String, List<String>>> _digest(AppDatabase db) async {
  final tables = await db
      .customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%' "
        "AND name NOT IN ('write_journals','write_journal_steps') "
        'ORDER BY name',
      )
      .get();
  final out = <String, List<String>>{};
  for (final t in tables) {
    final name = t.read<String>('name');
    final rows = await db.customSelect('SELECT * FROM "$name"').get();
    out[name] = [for (final r in rows) r.data.toString()]..sort();
  }
  return out;
}
