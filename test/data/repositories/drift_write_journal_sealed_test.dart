// LIFE-099c1 — günlük ters bilgisi AES-GCM + saklama. Gerçek zamanlayıcı yok:
// saat (now) enjekte edilir; ts değerleri elle verilir.
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/write_commit.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

List<int> _k(int seed) => List<int>.generate(32, (i) => (i * 3 + seed) & 0xFF);

AesGcmInverseCipher _cipher([int seed = 1]) =>
    AesGcmInverseCipher(() async => _k(seed));

bool _has(Uint8List hay, String needle) => latin1.decode(hay).contains(needle);

void main() {
  late AppDatabase db;
  late DriftWriteJournalStore store;
  late FakeExecutor data;

  DriftJournalExecutor exec([AesGcmInverseCipher? c]) => DriftJournalExecutor(
    journal: store,
    data: data,
    inverseCipher: c ?? _cipher(),
  );

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    store = DriftWriteJournalStore(db);
    data = FakeExecutor();
  });
  tearDown(() => db.close());

  Future<void> seedTwo() async {
    await WriteGate.commit(planOf(makeReq(key: 's')), exec());
    await WriteGate.commit(
      planOf(
        makeReq(
          op: WriteOp.update,
          key: 'u',
          previousRevision: 1,
          category: '$kSentinel-B',
        ),
      ),
      exec(),
    );
  }

  test('G1: sentinel düz sütunlarda ve inverseEnc baytlarında yok', () async {
    await seedTwo();
    final rows = await db.select(db.writeJournals).get();
    expect(rows, isNotEmpty);
    for (final r in rows) {
      final flat = [
        r.journalId,
        r.source,
        r.origin,
        r.kind,
        r.op,
        r.recordId,
        r.status,
      ].join('|');
      expect(flat.contains('SENTINEL'), isFalse);
      expect(_has(r.inverseEnc, 'SENTINEL'), isFalse);
      expect(_has(r.inverseEnc, 'amountMinor'), isFalse);
      expect(r.inverseEnc.length, greaterThan(28));
    }
  });

  test(
    'G2: yanlış anahtar ve yanlış journalId ile açılmaz (FormatException)',
    () async {
      await seedTwo();
      final j = (await store.journalByStatus(JournalStatus.applied)).last;
      final ok = await _cipher().open(
        j.inverseEnc,
        journalId: j.journalId,
        schemaVersion: j.schemaVersion,
      );
      expect(utf8.decode(ok), contains(kSentinel));
      await expectLater(
        _cipher(9).open(
          j.inverseEnc,
          journalId: j.journalId,
          schemaVersion: j.schemaVersion,
        ),
        throwsFormatException,
      );
      await expectLater(
        _cipher().open(
          j.inverseEnc,
          journalId: 'baska-journal',
          schemaVersion: j.schemaVersion,
        ),
        throwsFormatException,
      );
      await expectLater(
        _cipher().open(
          j.inverseEnc,
          journalId: j.journalId,
          schemaVersion: j.schemaVersion + 1,
        ),
        throwsFormatException,
      );
    },
  );

  test('gidiş-dönüş: commit sonra şifreli yoldan geri alma', () async {
    await seedTwo();
    final k = 'drift/$kRecId';
    String cur() => jsonEncode(data.data[k]);
    expect(cur(), contains('$kSentinel-B'));
    final j = (await store.journalByStatus(
      JournalStatus.applied,
    )).firstWhere((e) => e.op == WriteOp.update);
    await rollbackFromInverse(exec(), j);
    expect(cur(), isNot(contains('$kSentinel-B')));
    expect(cur(), contains(kSentinel));
  });

  test('yanlış anahtarlı Recovery satırı failed yapar, döngü sürer', () async {
    await WriteGate.commit(planOf(makeReq(key: 'a')), exec());
    final j = (await store.journalByStatus(JournalStatus.applied)).single;
    await store.putJournal(j.copyWith(status: JournalStatus.intent));
    final n = await Recovery.run(exec(_cipher(9)), (id) async => null);
    expect(n, 1);
    expect((await store.getJournal(j.journalId))!.status, JournalStatus.failed);
  });

  test('anahtar yokken commit hiçbir şey yazmaz', () async {
    final nokey = AesGcmInverseCipher(() async => throw StateError('yok'));
    final r = await WriteGate.commit(planOf(makeReq(key: 'x')), exec(nokey));
    expect(r.status, WriteStatus.rejected);
    expect(await db.select(db.writeJournals).get(), isEmpty);
    expect(await db.select(db.writeJournalSteps).get(), isEmpty);
    expect(data.mutations, 0);
    expect(data.data, isEmpty);
  });

  test(
    'geçici anahtar hatası satırı failed yapmaz; sonra yeniden denenir',
    () async {
      await WriteGate.commit(planOf(makeReq(key: 'a')), exec());
      await WriteGate.commit(
        planOf(makeReq(key: 'b', recordId: kRecId2)),
        exec(),
      );
      for (final j in await store.journalByStatus(JournalStatus.applied)) {
        await store.putJournal(j.copyWith(status: JournalStatus.intent));
      }
      var up = false;
      final flaky = AesGcmInverseCipher(() async {
        if (!up) throw StateError('anahtarlık kilitli');
        return _k(1);
      });
      final n = await Recovery.run(exec(flaky), (id) async => null);
      expect(n, 2);
      expect(await store.journalByStatus(JournalStatus.failed), isEmpty);
      expect(
        (await store.journalByStatus(JournalStatus.compensating)).length,
        2,
      );
      up = true;
      await Recovery.run(exec(flaky), (id) async => null);
      expect((await store.journalByStatus(JournalStatus.rolledBack)).length, 2);
    },
  );

  group('sürdürme mühürlü ters bilgiyle doğrulanır (LIFE-099a Codex P2)', () {
    Future<WritePlan> intentLeft() async {
      final plan = planOf(makeReq(key: 'a'));
      await WriteGate.commit(plan, exec());
      final j = (await store.journalByStatus(JournalStatus.applied)).single;
      await store.putJournal(j.copyWith(status: JournalStatus.intent));
      return plan;
    }

    test('uyan planla Recovery sürdürür: applied', () async {
      final plan = await intentLeft();
      await Recovery.run(exec(), (id) async => plan);
      expect(
        (await store.getJournal(plan.journal.journalId))!.status,
        JournalStatus.applied,
      );
      expect(data.data['drift/$kRecId'], isNotNull);
    });

    test('uyan planla commit sürdürür: applied', () async {
      final plan = await intentLeft();
      final r = await WriteGate.commit(plan, exec());
      expect(r.status, WriteStatus.applied);
      expect(
        (await store.getJournal(plan.journal.journalId))!.status,
        JournalStatus.applied,
      );
    });

    test('farklı planla commit: yeni plan yazılmaz, geri alınır', () async {
      await intentLeft();
      final other = planOf(makeReq(key: 'a', category: '$kSentinel-C'));
      final r = await WriteGate.commit(other, exec());
      expect(r.status, WriteStatus.rolledBack);
      expect(r.error, 'plan günlükle uyuşmuyor');
      expect(data.data['drift/$kRecId'], isNull);
      expect(jsonEncode(data.data), isNot(contains('$kSentinel-C')));
    });

    test('anahtar yokken sürdürme satıra dokunmaz (intent kalır)', () async {
      final plan = await intentLeft();
      final nokey = AesGcmInverseCipher(() async => throw StateError('yok'));
      final r = await WriteGate.commit(plan, exec(nokey));
      expect(r.status, WriteStatus.failed);
      expect(r.error, 'anahtar yok');
      expect(
        (await store.getJournal(plan.journal.journalId))!.status,
        JournalStatus.intent,
      );
    });
  });

  test('boş inverseEnc ile geri alma açık hata verir, veri değişmez', () async {
    await WriteGate.commit(planOf(makeReq(key: 'a')), exec());
    await store.purgeInverseOlderThan(
      const Duration(days: 30),
      now: DateTime.fromMillisecondsSinceEpoch(
        kNow + 31 * 24 * 3600 * 1000,
        isUtc: true,
      ),
    );
    final j = (await store.journalByStatus(JournalStatus.applied)).single;
    expect(j.inverseEnc, isEmpty);
    final before = jsonEncode(data.data);
    await expectLater(rollbackFromInverse(exec(), j), throwsFormatException);
    expect(jsonEncode(data.data), before);
  });

  test('şifre yalnız testte kapatılabilir: genel kurucu şifre taşır', () {
    expect(exec().inverseCipher, isNotNull);
    expect(
      DriftJournalExecutor.unsealedForTest(
        journal: store,
        data: data,
      ).inverseCipher,
      isNull,
    );
  });

  group('saklama', () {
    const day = 24 * 3600 * 1000;
    final now = DateTime.fromMillisecondsSinceEpoch(kNow, isUtc: true);

    JournalEntry row(String id, int ageDays, JournalStatus s, String rec) =>
        JournalEntry(
          journalId: id,
          ts: kNow - ageDays * day,
          source: WriteSource.chat,
          origin: WriteOrigin.confirmed,
          kind: 'movement',
          op: WriteOp.create,
          recordId: rec,
          occurredAt: kNow,
          status: s,
          stepCount: 1,
          schemaVersion: 1,
          inverseEnc: Uint8List.fromList(utf8.encode(kSentinel)),
        );

    test(
      '31 gün boşalır, 29 gün kalır, intent/compensating dokunulmaz',
      () async {
        await store.putJournal(row('old', 31, JournalStatus.applied, kRecId));
        await store.putJournal(
          row('oldrb', 31, JournalStatus.rolledBack, kRecId),
        );
        await store.putJournal(row('new', 29, JournalStatus.applied, kRecId));
        await store.putJournal(row('int', 40, JournalStatus.intent, kRecId));
        await store.putJournal(
          row('cmp', 40, JournalStatus.compensating, kRecId),
        );
        final n = await store.purgeInverseOlderThan(
          const Duration(days: 30),
          now: now,
        );
        expect(n, 2);
        Future<int> len(String id) async =>
            (await store.getJournal(id))!.inverseEnc.length;
        expect(await len('old'), 0);
        expect(await len('oldrb'), 0);
        expect(await len('new'), kSentinel.length);
        expect(await len('int'), kSentinel.length);
        expect(await len('cmp'), kSentinel.length);
        expect((await store.getJournal('old'))!.status, JournalStatus.applied);
      },
    );

    test('eraseRecordTrace sonrası sentinel ve kimlik yok', () async {
      await seedTwo();
      await store.putJournal(row('other', 1, JournalStatus.applied, kRecId2));
      final erased = {
        for (final r in await db.select(db.writeJournals).get())
          if (r.recordId == kRecId) r.journalId,
      };
      expect(erased, isNotEmpty);
      expect(await store.eraseRecordTrace(kRecId), erased.length);
      for (final r in await db.select(db.writeJournals).get()) {
        if (erased.contains(r.journalId)) {
          expect(r.inverseEnc, isEmpty);
          expect(r.recordId, isEmpty);
          expect(r.occurredAt, 0);
        } else {
          expect(r.inverseEnc, isNotEmpty);
          expect(r.recordId, kRecId2);
        }
      }
    });

    test(
      'a row of two records goes with either; a like id takes none',
      () async {
        Future<void> put(String id, List<String> ids) => store.putJournal(
          row(id, 1, JournalStatus.applied, journalRecordIdOf(ids)),
        );
        await put('ab', ['a_1', 'b']);
        await put('cd', ['c', 'd']);
        await put('x', ['ax1']);
        expect(await store.recordIdsInJournal(['a_1', 'b', 'd', 'a', 'ax1']), {
          'a_1',
          'b',
          'd',
          'ax1',
        });
        for (final like in ['a', '1', 'A_1', 'a%', '_']) {
          expect(await store.eraseRecordTrace(like), 0, reason: like);
        }
        expect(await store.eraseRecordTrace('a_1'), 1);
        expect((await store.getJournal('ab'))!.recordId, isEmpty);
        expect((await store.getJournal('ab'))!.inverseEnc, isEmpty);
        expect(await store.eraseRecordTrace('d'), 1);
        expect((await store.getJournal('cd'))!.inverseEnc, isEmpty);
        expect((await store.getJournal('x'))!.recordId, 'ax1');
      },
    );
  });
}
