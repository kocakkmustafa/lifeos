import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';
import 'package:lifeos/domain/registry/registry_validator.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/write_commit.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'write_gate_test_support.dart';

Future<FakeExecutor> seeded() async {
  final ex = FakeExecutor();
  await WriteGate.commit(planOf(makeReq(key: 'seed', amount: 100)), ex);
  return ex;
}

/// The steps of [plan] written straight into the stores, without a journal
/// row: a writer outside the gate.
Future<void> writeOutsideGate(WritePlan plan, FakeExecutor ex) async {
  for (final st in plan.steps) {
    if (st.op == WriteOp.delete) {
      await ex.delete(st.store, st.target);
    } else {
      await ex.write(st.store, st.target, st.payload);
    }
  }
}

void main() {
  group('plan', () {
    test('saflık: aynı girdi aynı JSON', () {
      final a = jsonEncode(planOf(makeReq()).toJson());
      final b = jsonEncode(planOf(makeReq()).toJson());
      expect(a, b);
    });

    test('JSON gidiş-dönüş (istek, plan, günlük, sonuç)', () {
      final r = makeReq();
      expect(
        jsonEncode(WriteRequest.fromJson(r.toJson()).toJson()),
        jsonEncode(r.toJson()),
      );
      final p = planOf(r);
      final back = WritePlan.fromJson(
        jsonDecode(jsonEncode(p.toJson())) as Map<String, Object?>,
      );
      expect(jsonEncode(back.toJson()), jsonEncode(p.toJson()));
      const res = WriteResult(status: WriteStatus.applied, journalId: 'j');
      expect(WriteResult.fromJson(res.toJson()).toJson(), res.toJson());
    });

    test('registry doğrulayıcısı geçersiz isteği reddeder', () {
      final bad = makeReq(amount: -5);
      final res = WriteGate.plan(bad, kCtx);
      expect(res.ok, isFalse);
      expect(res.violations, contains(WriteViolation.invalidRecord));
      expect(res.registryViolations, isNotEmpty);
      expect(WriteGate.plan(makeReq(recordId: 'x'), kCtx).ok, isFalse);
      expect(WriteGate.plan(makeReq(key: ' '), kCtx).ok, isFalse);
    });

    test('onaysız AI kökeni reddedilir; onaylı AI geçer', () {
      final r = WriteGate.plan(
        makeReq(source: WriteSource.ai, origin: WriteOrigin.unconfirmed),
        kCtx,
      );
      expect(r.violations, [WriteViolation.unconfirmedAiOrigin]);
      expect(
        WriteGate.plan(
          makeReq(source: WriteSource.ai, origin: WriteOrigin.confirmed),
          kCtx,
        ).ok,
        isTrue,
      );
    });

    test('günlük düz alanlarında değer yok', () {
      final j = planOf(makeReq()).journal;
      expect(jsonEncode(j.toFlatJson()), isNot(contains(kSentinel)));
      expect(jsonEncode(j.toFlatJson()), isNot(contains('1250')));
      expect(j.toFlatJson().containsKey('inverseEnc'), isFalse);
    });

    test(
      'commit sonrası günlükte düz alanlarda değer yok (güncellemede de)',
      () async {
        final ex = await seeded();
        await WriteGate.commit(
          planOf(
            makeReq(
              op: WriteOp.update,
              key: 'u',
              category: 'X-ESKI',
              previousRevision: 1,
            ),
          ),
          ex,
        );
        for (final j in ex.journals.values) {
          expect(jsonEncode(j.toFlatJson()), isNot(contains(kSentinel)));
          expect(jsonEncode(j.toFlatJson()), isNot(contains('X-ESKI')));
        }
      },
    );
  });

  group('update revizyonu (bulgu 2)', () {
    test('update revizyon = önceki + 1 ve validateTransition geçer', () {
      final p = planOf(
        makeReq(op: WriteOp.update, key: 'u', previousRevision: 4),
      );
      final j = p.steps[0].payload;
      final env = RegistryEnvelope(
        id: j['id']! as String,
        ownerRef: j['ownerRef']! as String,
        kind: j['kind']! as String,
        kindVersion: j['kindVersion']! as int,
        occurredAt: j['occurredAt']! as int,
        recordedAt: j['recordedAt']! as int,
        localDay: j['localDay']! as String,
        utcOffsetMinutes: j['utcOffsetMinutes']! as int,
        source: RegistrySource.userStated,
        revision: j['revision']! as int,
        payload: Map<String, Object?>.from(j['payload']! as Map),
      );
      expect(env.revision, 5);
      expect(p.expectedRevision, 4);
      expect(
        RegistryValidator(
          nowMs: () => kNow,
        ).validateTransition(env.copyWith(revision: 4), env),
        isEmpty,
      );
    });

    test('önceki revizyon bilinmeden update reddedilir', () {
      final r = WriteGate.plan(makeReq(op: WriteOp.update, key: 'u'), kCtx);
      expect(r.ok, isFalse);
      expect(r.violations, [WriteViolation.unknownPreviousRevision]);
    });

    test('commit anında bayat revizyon: hiçbir şey yazılmaz', () async {
      final ex = await seeded(); // depoda revizyon 1
      final before = ex.snapshot();
      final mut = ex.mutations;
      final r = await WriteGate.commit(
        planOf(makeReq(op: WriteOp.update, key: 'u', previousRevision: 3)),
        ex,
      );
      expect(r.status, WriteStatus.rejected);
      expect(r.error, 'çakışma');
      expect(ex.snapshot(), before);
      expect(ex.mutations, mut);
      expect(ex.journals.containsKey('j-u'), isFalse);
    });

    test('create: kayıt zaten varsa çakışma, yazım yok', () async {
      final ex = await seeded();
      final mut = ex.mutations;
      final r = await WriteGate.commit(planOf(makeReq(key: 'k2')), ex);
      expect(r.status, WriteStatus.rejected);
      expect(ex.mutations, mut);
    });

    test(
      'farklı ownerRef ya da kind ile update reddedilir, yazım yok',
      () async {
        for (final owner in [true, false]) {
          final ex = await seeded();
          final before = ex.snapshot();
          final mut = ex.mutations;
          final base = makeReq(
            op: WriteOp.update,
            key: 'x${owner ? 'o' : 'k'}',
            previousRevision: 1,
          );
          final req = WriteRequest(
            kind: owner ? base.kind : 'event',
            op: base.op,
            recordId: base.recordId,
            fields: owner ? base.fields : const {'title': 'x'},
            source: base.source,
            origin: base.origin,
            occurredAt: base.occurredAt,
            ownerRef: owner ? 'baska-sahip' : base.ownerRef,
            idempotencyKey: base.idempotencyKey,
            previousRevision: 1,
          );
          final pr = WriteGate.plan(req, kCtx);
          expect(pr.ok, isTrue, reason: 'plan geçerli olmalı: owner=$owner');
          final r = await WriteGate.commit(pr.plan!, ex);
          expect(r.status, WriteStatus.rejected, reason: 'owner=$owner');
          expect(ex.snapshot(), before);
          expect(ex.mutations, mut);
        }
      },
    );

    test('saklı zarftan eski recordedAt ile update reddedilir', () async {
      final ex = await seeded();
      final before = ex.snapshot();
      final old = WriteGate.plan(
        makeReq(op: WriteOp.update, key: 'old', previousRevision: 1),
        const WriteContext(nowMs: kNow - 1000, utcOffsetMinutes: 180),
      );
      final r = await WriteGate.commit(old.plan!, ex);
      expect(r.status, WriteStatus.rejected);
      expect(ex.snapshot(), before);
    });

    test('applied işaretleme hatası: telafi, veri geri, rolledBack', () async {
      final ex = FakeExecutor()..failJournalStatus = JournalStatus.applied;
      final r = await WriteGate.commit(planOf(makeReq(key: 'ap')), ex);
      expect(r.status, WriteStatus.rolledBack);
      expect(ex.data, isEmpty);
      expect(ex.journals['j-ap']!.status, JournalStatus.rolledBack);
    });

    test('applied ve telafi işaretleri de yazılamazsa dürüst failed', () async {
      // putJournal 0: intent; 1: applied (hata) ve sonrası hepsi hata.
      final ex = FakeExecutor()..breakJournalFrom = 1;
      final r = await WriteGate.commit(planOf(makeReq(key: 'ap2')), ex);
      expect(r.status, WriteStatus.failed);
      expect(ex.journals['j-ap2']!.status, JournalStatus.intent);
    });

    test('update başarılı: depoda revizyon 2', () async {
      final ex = await seeded();
      final r = await WriteGate.commit(
        planOf(makeReq(op: WriteOp.update, key: 'u', previousRevision: 1)),
        ex,
      );
      expect(r.ok, isTrue);
      expect(ex.data['drift/$kRecId']!['revision'], 2);
    });
  });

  group('eşzamanlılık (K4, K5)', () {
    test(
      'K5: aynı kayda eşzamanlı iki update sıralı, kayıp güncelleme yok',
      () async {
        final ex = await seeded();
        final a = WriteGate.commit(
          planOf(
            makeReq(
              op: WriteOp.update,
              key: 'ua',
              amount: 111,
              previousRevision: 1,
            ),
          ),
          ex,
        );
        final b = WriteGate.commit(
          planOf(
            makeReq(
              op: WriteOp.update,
              key: 'ub',
              amount: 222,
              previousRevision: 1,
            ),
          ),
          ex,
        );
        final rs = await Future.wait([a, b]);
        expect(rs.map((r) => r.status).toList(), [
          WriteStatus.applied,
          WriteStatus.rejected,
        ]);
        final rec = ex.data['drift/$kRecId']!;
        expect(rec['revision'], 2);
        expect((rec['payload']! as Map)['amountMinor'], 111);
        expect(ex.journals.containsKey('j-ub'), isFalse);
      },
    );

    test(
      'K4: eşzamanlı aynı idempotencyKey tek kayıt, tek günlük satırı',
      () async {
        final ex = FakeExecutor();
        final p = planOf(makeReq(key: 'same'));
        final rs = await Future.wait([
          WriteGate.commit(p, ex),
          WriteGate.commit(p, ex),
        ]);
        expect(rs.where((r) => r.duplicate).length, 1);
        expect(rs.every((r) => r.ok), isTrue);
        expect(ex.journals.length, 1);
        expect(ex.writeLog.length, 2); // drift + brain, bir kez
      },
    );
  });

  group('commit', () {
    test('idempotency: aynı anahtar iki kez tek yazım', () async {
      final ex = FakeExecutor();
      final p = planOf(makeReq());
      final a = await WriteGate.commit(p, ex);
      final mut = ex.mutations;
      final b = await WriteGate.commit(p, ex);
      expect(a.ok, isTrue);
      expect(b.ok && b.duplicate, isTrue);
      expect(ex.mutations, mut);
      expect(ex.journals.length, 1);
      expect(ex.data.length, 2);
    });

    test(
      'adım k\'da çökme sonrası aynı planla commit: sürdürülür, çift kayıt yok',
      () async {
        final ex = FakeExecutor()
          ..crashAtMutation = 3; // 1. adım yazıldı, 2. yok
        final p = planOf(makeReq(key: 'cr'));
        await expectLater(
          WriteGate.commit(p, ex),
          throwsA(isA<SimulatedCrash>()),
        );
        expect(ex.journals['j-cr']!.status, JournalStatus.intent);
        ex.crashAtMutation = null;
        final r = await WriteGate.commit(p, ex);
        expect(r.status, WriteStatus.applied);
        expect(ex.journals.length, 1);
        expect(ex.data.length, 2);
        expect(ex.writeLog.length, 2); // her adım tam bir kez yazıldı
      },
    );

    test('adım hatasında telafi: depo başlangıca eşit (create)', () async {
      final ex = FakeExecutor()..failWriteNo = 1;
      final r = await WriteGate.commit(planOf(makeReq()), ex);
      expect(r.status, WriteStatus.rolledBack);
      expect(ex.data, isEmpty);
      expect(ex.journals['j-k1']!.status, JournalStatus.rolledBack);
    });

    test('adım hatasında telafi: önceki değer geri gelir (update)', () async {
      final ex = await seeded();
      final before = ex.snapshot();
      ex.failWriteNo = ex.writes + 1; // 2. adımda hata
      final r = await WriteGate.commit(
        planOf(
          makeReq(
            op: WriteOp.update,
            key: 'u',
            amount: 999,
            previousRevision: 1,
          ),
        ),
        ex,
      );
      expect(r.status, WriteStatus.rolledBack);
      expect(ex.snapshot(), before);
    });

    test('silme: 2. adımda hata enjekte, kayıt geri gelir', () async {
      final ex = await seeded();
      final before = ex.snapshot();
      ex.failDeleteNo = ex.deletes + 1;
      final r = await WriteGate.commit(
        planOf(makeReq(op: WriteOp.delete, key: 'd')),
        ex,
      );
      expect(r.status, WriteStatus.rolledBack);
      expect(ex.snapshot(), before);
      expect(ex.journals['j-d']!.status, JournalStatus.rolledBack);
    });

    test('silme başarılı: depo boş', () async {
      final ex = await seeded();
      final r = await WriteGate.commit(
        planOf(makeReq(op: WriteOp.delete, key: 'd')),
        ex,
      );
      expect(r.ok, isTrue);
      expect(ex.data, isEmpty);
    });

    test('silme planı: bilinmeyen tür ve boş sahip reddedilir', () {
      final base = makeReq(op: WriteOp.delete);
      final unknown = WriteRequest.fromJson({
        ...base.toJson(),
        'kind': 'yok_tur',
      });
      final r1 = WriteGate.plan(unknown, kCtx);
      expect(r1.ok, isFalse);
      expect(r1.registryViolations, contains(RegistryViolation.unknownKind));
      final noOwner = WriteRequest.fromJson({
        ...base.toJson(),
        'ownerRef': ' ',
      });
      final r2 = WriteGate.plan(noOwner, kCtx);
      expect(r2.registryViolations, contains(RegistryViolation.emptyOwnerRef));
    });

    test('günlük fromJson bilinmeyen enumda FormatException', () {
      final j = Map<String, Object?>.from(planOf(makeReq()).journal.toJson());
      j['status'] = 'bilinmeyen';
      expect(() => JournalEntry.fromJson(j), throwsFormatException);
    });
  });

  group('recovery', () {
    // Her mutasyon sınırında çökme + Recovery: yarım yazım 0, çift kayıt 0.
    Future<void> sweep(WriteOp op, bool withPlan) async {
      final plan = planOf(
        makeReq(
          op: op,
          key: 'c',
          amount: 777,
          previousRevision: op == WriteOp.update ? 1 : null,
        ),
      );
      final clean = await seeded();
      final initial = clean.snapshot();
      final base = clean.mutations;
      await WriteGate.commit(plan, clean);
      final applied = clean.snapshot();
      final total = clean.mutations - base;
      for (var n = 0; n <= total; n++) {
        final ex = await seeded();
        ex.crashAtMutation = ex.mutations + n;
        try {
          await WriteGate.commit(plan, ex);
        } on SimulatedCrash {
          // beklenen
        }
        ex.crashAtMutation = null;
        await Recovery.run(ex, (id) async => withPlan ? plan : null);
        final j = ex.journals['j-c'];
        final snap = ex.snapshot();
        if (j == null) {
          expect(snap, initial, reason: 'n=$n günlüksüz');
        } else if (j.status == JournalStatus.applied) {
          expect(snap, applied, reason: 'n=$n applied');
        } else {
          expect(j.status, JournalStatus.rolledBack, reason: 'n=$n');
          expect(snap, initial, reason: 'n=$n rolledBack');
        }
        expect(await ex.journalByStatus(JournalStatus.intent), isEmpty);
        expect(await ex.journalByStatus(JournalStatus.compensating), isEmpty);
        if (withPlan && j != null) {
          expect(j.status, JournalStatus.applied);
        }
        if (!withPlan && j != null && n < total) {
          expect(j.status, isNot(JournalStatus.applied));
        }
      }
    }

    for (final op in WriteOp.values) {
      test('çökme taraması ${op.name}, planla tamamlar', () => sweep(op, true));
      test(
        'çökme taraması ${op.name}, plansız geri alır',
        () => sweep(op, false),
      );
    }

    for (final op in WriteOp.values) {
      test(
        'telafi ortasında her noktada çökme (${op.name}): yarım yazım 0',
        () async {
          final plan = planOf(
            makeReq(
              op: op,
              key: 'c',
              amount: 777,
              previousRevision: op == WriteOp.update ? 1 : null,
            ),
          );
          final clean = await seeded();
          final initial = clean.snapshot();
          await WriteGate.commit(plan, clean);
          final applied = clean.snapshot();
          for (var k = 0; k <= 9; k++) {
            final ex = await seeded();
            // 2. adım hatası, telafi başlar
            if (op == WriteOp.delete) {
              ex.failDeleteNo = ex.deletes + 1;
            } else {
              ex.failWriteNo = ex.writes + 1;
            }
            ex.crashAtMutation = ex.mutations + k;
            try {
              await WriteGate.commit(plan, ex);
            } on SimulatedCrash {
              // telafi içinde çökme
            }
            ex.crashAtMutation = null;
            await Recovery.run(ex, (id) async => plan);
            final j = ex.journals['j-c'];
            expect(await ex.journalByStatus(JournalStatus.intent), isEmpty);
            expect(
              await ex.journalByStatus(JournalStatus.compensating),
              isEmpty,
            );
            if (j == null) {
              expect(ex.snapshot(), initial, reason: 'k=$k günlüksüz');
              continue;
            }
            if (j.status == JournalStatus.applied) {
              expect(ex.snapshot(), applied, reason: 'k=$k applied');
            } else {
              expect(j.status, JournalStatus.rolledBack, reason: 'k=$k');
              expect(ex.snapshot(), initial, reason: 'k=$k rolledBack');
            }
            // 5. mutasyondan sonra (compensating yazıldı) sonuç geri alma olmalı.
            if (k >= 5) {
              expect(j.status, JournalStatus.rolledBack, reason: 'k=$k');
            }
          }
        },
      );
    }

    test('bozuk inverseEnc: satır failed, sonraki satır işlenir', () async {
      final ex = FakeExecutor();
      final good = planOf(makeReq(key: 'g', recordId: kRecId2));
      ex.crashAtMutation = 3;
      try {
        await WriteGate.commit(good, ex);
      } on SimulatedCrash {
        // beklenen
      }
      ex.crashAtMutation = null;
      final goodRow = ex.journals['j-g']!;
      ex.journals.clear();
      final badBytes = [
        utf8.encode('{bozuk'),
        utf8.encode('[1]'),
        utf8.encode('[{"store":"yok","target":"x","prior":null}]'),
        utf8.encode('[{"store":"drift","target":5,"prior":null}]'),
        utf8.encode('[{"store":"drift","target":"x","prior":3}]'),
      ];
      for (var i = 0; i < badBytes.length; i++) {
        ex.journals['j-b$i'] = planOf(
          makeReq(key: 'b$i'),
        ).journal.copyWith(inverseEnc: Uint8List.fromList(badBytes[i]));
      }
      ex.journals['j-g'] = goodRow;
      final n = await Recovery.run(ex, (id) async => null);
      expect(n, badBytes.length + 1);
      for (var i = 0; i < badBytes.length; i++) {
        expect(ex.journals['j-b$i']!.status, JournalStatus.failed);
      }
      expect(ex.journals['j-g']!.status, JournalStatus.rolledBack);
      expect(await ex.journalByStatus(JournalStatus.compensating), isEmpty);
    });

    test('adım düzeyi idempotency: işaretli adım yeniden yazılmaz', () async {
      final plan = planOf(makeReq(key: 'c', amount: 777));
      final entry =
          '${StoreKind.drift.name}/$kRecId|${jsonEncode(plan.steps[0].payload)}';
      // 0: intent, 1: yaz0, 2: işaret0, 3: yaz1. 3'te çök: adım 0 işaretli.
      final marked = FakeExecutor()..crashAtMutation = 3;
      try {
        await WriteGate.commit(plan, marked);
      } on SimulatedCrash {
        // beklenen
      }
      marked.crashAtMutation = null;
      await Recovery.run(marked, (id) async => plan);
      expect(marked.writeLog.where((e) => e == entry).length, 1);
      expect(marked.journals['j-c']!.status, JournalStatus.applied);
      // 2'de çök: işaretlemeden önce; yeniden yazım ayrı sayılır (idempotent put).
      final unmarked = FakeExecutor()..crashAtMutation = 2;
      try {
        await WriteGate.commit(plan, unmarked);
      } on SimulatedCrash {
        // beklenen
      }
      unmarked.crashAtMutation = null;
      await Recovery.run(unmarked, (id) async => plan);
      expect(unmarked.writeLog.where((e) => e == entry).length, 2);
      expect(unmarked.snapshot(), marked.snapshot());
    });

    test('telafi hatası: satır failed, döngü sürer', () async {
      final ex = FakeExecutor();
      for (final k in ['c1', 'c2']) {
        final p = planOf(
          makeReq(key: k, recordId: k == 'c1' ? kRecId : kRecId2),
        );
        ex.crashAtMutation = ex.mutations + 3;
        try {
          await WriteGate.commit(p, ex);
        } on SimulatedCrash {
          // beklenen
        }
        ex.crashAtMutation = null;
      }
      ex.breakStores = true;
      final n = await Recovery.run(ex, (id) async => null);
      expect(n, 2);
      expect(ex.journals['j-c1']!.status, JournalStatus.failed);
      expect(ex.journals['j-c2']!.status, JournalStatus.failed);
    });

    test('eşleşmeyen plan kullanılmaz: geri alınır', () async {
      final ex = FakeExecutor()..crashAtMutation = 3;
      final plan = planOf(makeReq(key: 'c'));
      try {
        await WriteGate.commit(plan, ex);
      } on SimulatedCrash {
        // beklenen
      }
      ex.crashAtMutation = null;
      final other = planOf(makeReq(key: 'baska'));
      await Recovery.run(ex, (id) async => other);
      expect(ex.journals['j-c']!.status, JournalStatus.rolledBack);
      expect(ex.data, isEmpty);
    });
  });

  group('koşullu geri alma (araya giren yazım)', () {
    // Seed rev 1; 'a' güncellemesi (rev 2) brain adımında çöker: j-a intent.
    Future<FakeExecutor> crashedUpdate() async {
      final ex = await seeded();
      ex.crashAtMutation = ex.mutations + 3;
      try {
        await WriteGate.commit(
          planOf(
            makeReq(
              op: WriteOp.update,
              key: 'a',
              amount: 777,
              previousRevision: 1,
            ),
          ),
          ex,
        );
      } on SimulatedCrash {
        // beklenen
      }
      ex.crashAtMutation = null;
      expect(ex.journals['j-a']!.status, JournalStatus.intent);
      return ex;
    }

    // L2-039: through the gate a write resolves an open row of its record
    // first (open_step_test.dart); a write in between is now one outside the
    // gate (an old direct path), which Recovery must not overwrite.
    Future<void> interleave(FakeExecutor ex) async {
      await writeOutsideGate(
        planOf(
          makeReq(
            op: WriteOp.update,
            key: 'b',
            amount: 888,
            previousRevision: 2,
          ),
        ),
        ex,
      );
      expect(ex.data['drift/$kRecId']!['revision'], 3);
    }

    for (final st in [JournalStatus.intent, JournalStatus.compensating]) {
      test(
        'araya yeni yazım girdi (${st.name}): ezilmez, satır failed',
        () async {
          final ex = await crashedUpdate();
          await interleave(ex);
          ex.journals['j-a'] = ex.journals['j-a']!.copyWith(status: st);
          final drift = jsonEncode(ex.data['drift/$kRecId']);
          await Recovery.run(ex, (id) async => null);
          expect(ex.journals['j-a']!.status, JournalStatus.failed);
          expect(jsonEncode(ex.data['drift/$kRecId']), drift);
          expect(ex.data['drift/$kRecId']!['revision'], 3);
          expect(
            ex.writeLog.where((e) => e.contains('"revision":1')),
            hasLength(1),
          );
        },
      );
    }

    test('araya yazım girmedi: eski davranış, geri alınır', () async {
      final ex = await crashedUpdate();
      final initial = (await seeded()).snapshot();
      await Recovery.run(ex, (id) async => null);
      expect(ex.journals['j-a']!.status, JournalStatus.rolledBack);
      expect(ex.snapshot(), initial);
    });

    test('written alanı olmayan eski satır: koşulsuz geri alınır', () async {
      final ex = await crashedUpdate();
      await interleave(ex);
      final j = ex.journals['j-a']!;
      final legacy = [
        for (final e in decodeInverse(j.inverseEnc)) {...e}..remove('written'),
      ];
      ex.journals['j-a'] = j.copyWith(inverseEnc: encodeInverse(legacy));
      await Recovery.run(ex, (id) async => null);
      expect(ex.journals['j-a']!.status, JournalStatus.rolledBack);
      expect(ex.data['drift/$kRecId']!['revision'], 1);
    });
  });

  group('hep-ya-hiç ve ileri ön denetim (tur 2)', () {
    // 'a' create: n. mutasyondan önce çöker (5: ikisi yazıldı, applied yok;
    // 2: yalnız drift yazıldı, işaret yok). Sonra 'b' update araya girer.
    Future<FakeExecutor> crashedCreateThenInterleave(int crashAt) async {
      final ex = FakeExecutor()..crashAtMutation = crashAt;
      try {
        await WriteGate.commit(planOf(makeReq(key: 'a')), ex);
      } on SimulatedCrash {
        // beklenen
      }
      ex.crashAtMutation = null;
      expect(ex.journals['j-a']!.status, JournalStatus.intent);
      // L2-039: the write in between comes from outside the gate (through
      // the gate it would resolve the open row first).
      await writeOutsideGate(
        planOf(
          makeReq(
            op: WriteOp.update,
            key: 'b',
            amount: 888,
            previousRevision: 1,
          ),
        ),
        ex,
      );
      return ex;
    }

    test('kısmi araya girme: drift araya girildi, brain written: hiçbiri '
        'değişmez, satır failed; ikinci Recovery idempotent', () async {
      final ex = await crashedCreateThenInterleave(5);
      final before = ex.snapshot();
      final writes = ex.writeLog.length;
      final mut = ex.mutations;
      expect(await Recovery.run(ex, (id) async => null), 1);
      expect(ex.journals['j-a']!.status, JournalStatus.failed);
      expect(ex.snapshot(), before);
      expect(ex.data.containsKey('brain/$kRecId'), isTrue);
      expect(ex.writeLog.length, writes);
      // 4: ikinci Recovery: işlenecek satır yok, ek yazım yok.
      final m2 = ex.mutations;
      expect(await Recovery.run(ex, (id) async => null), 0);
      expect(ex.snapshot(), before);
      expect(ex.mutations, m2);
      expect(ex.journals['j-a']!.status, JournalStatus.failed);
      expect(m2, greaterThan(mut)); // yalnız failed işareti yazılmıştı
    });

    test('planlı Recovery ileri tamamlama: araya girme, hiçbir şey yazılmaz, '
        'failed', () async {
      final ex = await crashedCreateThenInterleave(2);
      final before = ex.snapshot();
      final writes = ex.writeLog.length;
      final plan = planOf(makeReq(key: 'a'));
      expect(await Recovery.run(ex, (id) async => plan), 1);
      expect(ex.journals['j-a']!.status, JournalStatus.failed);
      expect(ex.snapshot(), before);
      expect(ex.writeLog.length, writes);
    });

    test(
      'commit sürdürme yolu: araya girme, hiçbir şey yazılmaz, failed',
      () async {
        final ex = await crashedCreateThenInterleave(2);
        final before = ex.snapshot();
        final writes = ex.writeLog.length;
        final r = await WriteGate.commit(planOf(makeReq(key: 'a')), ex);
        expect(r.status, WriteStatus.failed);
        expect(ex.journals['j-a']!.status, JournalStatus.failed);
        expect(ex.snapshot(), before);
        expect(ex.writeLog.length, writes);
      },
    );

    test(
      'araya girme yoksa planlı Recovery ve commit sürdürme tamamlar',
      () async {
        for (final viaCommit in [false, true]) {
          final ex = FakeExecutor()..crashAtMutation = 2;
          final plan = planOf(makeReq(key: 'a'));
          try {
            await WriteGate.commit(plan, ex);
          } on SimulatedCrash {
            // beklenen
          }
          ex.crashAtMutation = null;
          if (viaCommit) {
            expect((await WriteGate.commit(plan, ex)).ok, isTrue);
          } else {
            await Recovery.run(ex, (id) async => plan);
          }
          expect(ex.journals['j-a']!.status, JournalStatus.applied);
          expect(ex.data.keys, {'drift/$kRecId', 'brain/$kRecId'});
        }
      },
    );

    test('delete (written=null) ve create (prior=null) written ile geri '
        'alınır', () async {
      final del = await seeded();
      final initial = del.snapshot();
      del.crashAtMutation = del.mutations + 3; // drift silindi, brain değil
      try {
        await WriteGate.commit(
          planOf(makeReq(op: WriteOp.delete, key: 'a')),
          del,
        );
      } on SimulatedCrash {
        // beklenen
      }
      del.crashAtMutation = null;
      expect(del.data.containsKey('drift/$kRecId'), isFalse);
      await Recovery.run(del, (id) async => null);
      expect(del.journals['j-a']!.status, JournalStatus.rolledBack);
      expect(del.snapshot(), initial);

      final cr = FakeExecutor()..crashAtMutation = 5; // ikisi de yazıldı
      try {
        await WriteGate.commit(planOf(makeReq(key: 'a')), cr);
      } on SimulatedCrash {
        // beklenen
      }
      cr.crashAtMutation = null;
      expect(cr.data.keys, hasLength(2));
      await Recovery.run(cr, (id) async => null);
      expect(cr.journals['j-a']!.status, JournalStatus.rolledBack);
      expect(cr.data, isEmpty);
    });
  });

  group('ön denetimde geçici okuma hatası (tur 3)', () {
    Future<FakeExecutor> crashed() async {
      final ex = FakeExecutor()..crashAtMutation = 2; // drift yazıldı
      try {
        await WriteGate.commit(planOf(makeReq(key: 'a')), ex);
      } on SimulatedCrash {
        // beklenen
      }
      ex.crashAtMutation = null;
      return ex;
    }

    test(
      'planlı Recovery: okuma hatası satıra dokunmaz, sonra tamamlar',
      () async {
        final ex = await crashed();
        final before = ex.snapshot();
        final writes = ex.writeLog.length;
        final plan = planOf(makeReq(key: 'a'));
        ex.breakReads = true;
        expect(await Recovery.run(ex, (id) async => plan), 1);
        expect(ex.journals['j-a']!.status, JournalStatus.intent);
        expect(ex.snapshot(), before);
        expect(ex.writeLog.length, writes);
        ex.breakReads = false;
        expect(await Recovery.run(ex, (id) async => plan), 1);
        expect(ex.journals['j-a']!.status, JournalStatus.applied);
        expect(ex.data.keys, {'drift/$kRecId', 'brain/$kRecId'});
      },
    );

    test('commit sürdürme: okuma hatası failed, satır intent kalır', () async {
      final ex = await crashed();
      final before = ex.snapshot();
      ex.breakReads = true;
      final r = await WriteGate.commit(planOf(makeReq(key: 'a')), ex);
      expect(r.status, WriteStatus.failed);
      expect(r.error, 'okuma hatası');
      expect(ex.journals['j-a']!.status, JournalStatus.intent);
      expect(ex.snapshot(), before);
    });

    test('plansız Recovery geri alma: okuma hatası, satır compensating '
        'kalır, sonra geri alır', () async {
      final ex = await crashed();
      final before = ex.snapshot();
      ex.breakReads = true;
      expect(await Recovery.run(ex, (id) async => null), 1);
      expect(ex.journals['j-a']!.status, JournalStatus.compensating);
      expect(ex.snapshot(), before);
      ex.breakReads = false;
      expect(await Recovery.run(ex, (id) async => null), 1);
      expect(ex.journals['j-a']!.status, JournalStatus.rolledBack);
      expect(ex.data, isEmpty);
    });
  });

  group('eksik testler (inceleme koşulları)', () {
    test('recordedAt eşit olan update kabul edilir', () async {
      final ex = await seeded();
      expect(ex.data['drift/$kRecId']!['recordedAt'], kNow);
      final r = await WriteGate.commit(
        planOf(makeReq(op: WriteOp.update, key: 'eq', previousRevision: 1)),
        ex,
      );
      expect(r.status, WriteStatus.applied);
      expect(ex.data['drift/$kRecId']!['revision'], 2);
      expect(ex.data['drift/$kRecId']!['recordedAt'], kNow);
    });

    test('saklı zarf yok ya da bozuk: rejected, hiçbir şey yazılmaz', () async {
      final empty = FakeExecutor();
      final r0 = await WriteGate.commit(
        planOf(makeReq(op: WriteOp.update, key: 'u0', previousRevision: 1)),
        empty,
      );
      expect(r0.status, WriteStatus.rejected);
      expect(empty.mutations, 0);
      expect(empty.journals, isEmpty);

      final bads = <String, void Function(Map<String, Object?>)>{
        'id': (m) => m['id'] = kRecId2,
        'ownerRef': (m) => m['ownerRef'] = 'baska',
        'kind': (m) => m['kind'] = 'event',
        'revision string': (m) => m['revision'] = '1',
        'revision yok': (m) => m.remove('revision'),
      };
      for (final e in bads.entries) {
        final ex = await seeded();
        e.value(ex.data['drift/$kRecId']!);
        final before = ex.snapshot();
        final mut = ex.mutations;
        final r = await WriteGate.commit(
          planOf(makeReq(op: WriteOp.update, key: 'u', previousRevision: 1)),
          ex,
        );
        expect(r.status, WriteStatus.rejected, reason: e.key);
        expect(ex.snapshot(), before, reason: e.key);
        expect(ex.mutations, mut, reason: e.key);
        expect(ex.journals.containsKey('j-u'), isFalse, reason: e.key);
      }
    });

    test('breakJournalFrom=1: veri yarım kalır, Recovery sonra çözer', () async {
      final ex = FakeExecutor()..breakJournalFrom = 1;
      final plan = planOf(makeReq(key: 'bj'));
      final r = await WriteGate.commit(plan, ex);
      // applied, ardından compensating işareti yazılamaz: telafi hiç başlamaz.
      expect(r.status, WriteStatus.failed);
      expect(r.error, 'telafi hatası');
      expect(ex.journals['j-bj']!.status, JournalStatus.intent);
      expect(ex.data.keys, {'drift/$kRecId', 'brain/$kRecId'});
      expect(ex.done, {'bj/0', 'bj/1'});

      // Plansız Recovery: geri alır (hedefler planın yazdığı durumda).
      final a = FakeExecutor()
        ..data.addAll({
          for (final e in ex.data.entries) e.key: {...e.value},
        })
        ..journals.addAll(ex.journals);
      expect(await Recovery.run(a, (id) async => null), 1);
      expect(a.journals['j-bj']!.status, JournalStatus.rolledBack);
      expect(a.data, isEmpty);
      // Planlı Recovery: ileri tamamlar, veri kalır.
      final b = FakeExecutor()
        ..data.addAll({
          for (final e in ex.data.entries) e.key: {...e.value},
        })
        ..journals.addAll(ex.journals);
      expect(await Recovery.run(b, (id) async => plan), 1);
      expect(b.journals['j-bj']!.status, JournalStatus.applied);
      expect(b.data.keys, {'drift/$kRecId', 'brain/$kRecId'});
    });

    test('intent öncesi okuma hatası: failed, hiçbir şey yazılmaz', () async {
      for (final op in WriteOp.values) {
        final ex = await seeded();
        final before = ex.snapshot();
        final mut = ex.mutations;
        ex.breakReads = true;
        final r = await WriteGate.commit(
          planOf(
            makeReq(
              op: op,
              key: 'rd${op.name}',
              recordId: op == WriteOp.create ? kRecId2 : kRecId,
              previousRevision: op == WriteOp.update ? 1 : null,
            ),
          ),
          ex,
        );
        expect(r.status, WriteStatus.failed, reason: op.name);
        expect(r.error, 'okuma hatası');
        ex.breakReads = false;
        expect(ex.snapshot(), before, reason: op.name);
        expect(ex.mutations, mut, reason: op.name);
        expect(ex.journals.keys, ['j-seed']);
      }
    });
  });

  group('sürdürülen plan günlükle doğrulanır (Codex P2)', () {
    // Aynı istek ve anahtar, ama sonradan üretildiği için recordedAt farklı.
    WritePlan laterPlan(String key) => WriteGate.plan(
      makeReq(key: key),
      const WriteContext(nowMs: kNow + 60000, utcOffsetMinutes: 180),
    ).plan!;

    Future<FakeExecutor> crashed(int at) async {
      final ex = FakeExecutor()..crashAtMutation = at;
      try {
        await WriteGate.commit(planOf(makeReq(key: 'm')), ex);
      } on SimulatedCrash {
        // beklenen
      }
      ex.crashAtMutation = null;
      return ex;
    }

    for (final at in [1, 2]) {
      // 1: adım 0'dan önce; 2: adım 0 yazıldı, işaret yok.
      test('commit: farklı recordedAt\'li plan yürütülmez, geri alınır '
          '(çökme @$at)', () async {
        final ex = await crashed(at);
        expect(ex.journals['j-m']!.status, JournalStatus.intent);
        final logged = ex.writeLog.length;
        final r = await WriteGate.commit(laterPlan('m'), ex);
        expect(r.status, WriteStatus.rolledBack);
        expect(r.error, 'plan günlükle uyuşmuyor');
        expect(ex.writeLog.length, logged); // yeni plan hiç yazmadı
        expect(ex.writeLog.any((w) => w.contains('${kNow + 60000}')), isFalse);
        expect(ex.data, isEmpty); // özgün prior (boş)
        expect(ex.journals['j-m']!.status, JournalStatus.rolledBack);
      });

      test(
        'Recovery: farklı plan kullanılmaz, geri alınır (çökme @$at)',
        () async {
          final ex = await crashed(at);
          final logged = ex.writeLog.length;
          expect(await Recovery.run(ex, (id) async => laterPlan('m')), 1);
          expect(ex.writeLog.length, logged);
          expect(ex.data, isEmpty);
          expect(ex.journals['j-m']!.status, JournalStatus.rolledBack);
        },
      );
    }

    test('uyuşan planla sürdürme applied olur', () async {
      final ex = await crashed(1);
      final r = await WriteGate.commit(planOf(makeReq(key: 'm')), ex);
      expect(r.status, WriteStatus.applied);
      expect(ex.journals['j-m']!.status, JournalStatus.applied);
      expect(ex.data.keys, {'drift/$kRecId', 'brain/$kRecId'});
    });

    // Günlüğün ters bilgisini dönüştürür (uyuşmazlık / eski satır benzetimi).
    void tamper(
      FakeExecutor ex,
      List<Map<String, Object?>> Function(List<Map<String, Object?>>) f,
    ) {
      final j = ex.journals['j-m']!;
      ex.journals['j-m'] = j.copyWith(
        inverseEnc: encodeInverse(f(decodeInverse(j.inverseEnc))),
      );
    }

    void expectMismatchRolledBack(FakeExecutor ex, WriteResult r, int logged) {
      expect(r.status, WriteStatus.rolledBack);
      expect(r.error, 'plan günlükle uyuşmuyor');
      expect(ex.writeLog.length, logged); // yeni plan hiç yazmadı
      expect(ex.data, isEmpty);
      expect(ex.journals['j-m']!.status, JournalStatus.rolledBack);
    }

    test(
      'farklı kayıt kimliği (hedef): rolledBack, yeni plan yazılmaz',
      () async {
        final ex = await crashed(1);
        final logged = ex.writeLog.length;
        final r = await WriteGate.commit(
          planOf(makeReq(key: 'm', recordId: kRecId2)),
          ex,
        );
        expectMismatchRolledBack(ex, r, logged);
        expect(ex.writeLog.any((w) => w.contains(kRecId2)), isFalse);
      },
    );

    test('farklı adım sayısı: rolledBack, yeni plan yazılmaz', () async {
      final ex = await crashed(1);
      tamper(ex, (e) => e.take(1).toList());
      final logged = ex.writeLog.length;
      final r = await WriteGate.commit(planOf(makeReq(key: 'm')), ex);
      expectMismatchRolledBack(ex, r, logged);
    });

    test('farklı op (günlük write, plan delete): rolledBack', () async {
      final ex = await crashed(1);
      final logged = ex.writeLog.length;
      final r = await WriteGate.commit(
        planOf(makeReq(op: WriteOp.delete, key: 'm')),
        ex,
      );
      expectMismatchRolledBack(ex, r, logged);
    });

    test('farklı op (günlük delete, plan write): rolledBack', () async {
      final ex = await seeded();
      final before = ex.snapshot();
      ex.crashAtMutation = ex.mutations + 1; // intent yazıldı, silme yok
      try {
        await WriteGate.commit(
          planOf(makeReq(op: WriteOp.delete, key: 'm')),
          ex,
        );
      } on SimulatedCrash {
        // beklenen
      }
      ex.crashAtMutation = null;
      final logged = ex.writeLog.length;
      final r = await WriteGate.commit(
        planOf(makeReq(key: 'm', amount: 7)),
        ex,
      );
      expect(r.status, WriteStatus.rolledBack);
      expect(r.error, 'plan günlükle uyuşmuyor');
      expect(ex.writeLog.length, logged);
      expect(ex.snapshot(), before);
      expect(ex.journals['j-m']!.status, JournalStatus.rolledBack);
    });

    group('written anahtarı olmayan eski satır (bilinçli davranış)', () {
      // Birebir uyan plan bile ileri tamamlanmaz; geri alınır.
      Future<FakeExecutor> oldRow() async {
        final ex = await crashed(2); // drift yazıldı
        tamper(
          ex,
          (e) => [
            for (final m in e) {...m}..remove('written'),
          ],
        );
        expect(ex.data.keys, {'drift/$kRecId'});
        return ex;
      }

      test('commit: ileri tamamlanmaz, geri alınır', () async {
        final ex = await oldRow();
        final logged = ex.writeLog.length;
        final r = await WriteGate.commit(planOf(makeReq(key: 'm')), ex);
        expectMismatchRolledBack(ex, r, logged);
      });

      test('Recovery: ileri tamamlanmaz, geri alınır', () async {
        final ex = await oldRow();
        final logged = ex.writeLog.length;
        expect(
          await Recovery.run(ex, (id) async => planOf(makeReq(key: 'm'))),
          1,
        );
        expect(ex.writeLog.length, logged);
        expect(ex.data, isEmpty);
        expect(ex.journals['j-m']!.status, JournalStatus.rolledBack);
      });
    });

    test('uyuşmazlık + geri alma okuma hatası: failed, satır compensating '
        'kalır', () async {
      final ex = await crashed(2);
      ex.breakReads = true;
      final logged = ex.writeLog.length;
      final r = await WriteGate.commit(laterPlan('m'), ex);
      expect(r.status, WriteStatus.failed);
      expect(r.error, 'okuma hatası');
      expect(ex.writeLog.length, logged);
      expect(ex.journals['j-m']!.status, JournalStatus.compensating);
    });

    test('uyuşmazlık + araya giren yazım: failed, araya giren yazım '
        'ezilmez', () async {
      final ex = await crashed(2);
      final other = <String, Object?>{
        'id': kRecId,
        'revision': 9,
        'recordedAt': 5,
      };
      ex.data['drift/$kRecId'] = other;
      final logged = ex.writeLog.length;
      final r = await WriteGate.commit(laterPlan('m'), ex);
      expect(r.status, WriteStatus.failed);
      expect(ex.writeLog.length, logged);
      expect(ex.data['drift/$kRecId'], other);
      expect(ex.journals['j-m']!.status, JournalStatus.failed);
    });

    test('delete planıyla uyuşan sürdürme applied olur', () async {
      final ex = await seeded();
      ex.crashAtMutation = ex.mutations + 1; // intent yazıldı, silme yok
      try {
        await WriteGate.commit(
          planOf(makeReq(op: WriteOp.delete, key: 'm')),
          ex,
        );
      } on SimulatedCrash {
        // beklenen
      }
      ex.crashAtMutation = null;
      expect(ex.data.keys, {'drift/$kRecId', 'brain/$kRecId'});
      final r = await WriteGate.commit(
        planOf(makeReq(op: WriteOp.delete, key: 'm')),
        ex,
      );
      expect(r.status, WriteStatus.applied);
      expect(ex.data, isEmpty);
      expect(ex.journals['j-m']!.status, JournalStatus.applied);
    });
  });
}
