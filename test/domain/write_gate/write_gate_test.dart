import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'write_gate_test_support.dart';

Future<FakeExecutor> seeded() async {
  final ex = FakeExecutor();
  await WriteGate.commit(planOf(makeReq(key: 'seed', amount: 100)), ex);
  return ex;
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
          planOf(makeReq(op: WriteOp.update, key: 'u', category: 'X-ESKI')),
          ex,
        );
        for (final j in ex.journals.values) {
          expect(jsonEncode(j.toFlatJson()), isNot(contains(kSentinel)));
          expect(jsonEncode(j.toFlatJson()), isNot(contains('X-ESKI')));
        }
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
        planOf(makeReq(op: WriteOp.update, key: 'u', amount: 999)),
        ex,
      );
      expect(r.status, WriteStatus.rolledBack);
      expect(ex.snapshot(), before);
    });

    test('silme sonrası hata: kayıt geri gelir', () async {
      final ex = await seeded();
      final before = ex.snapshot();
      await WriteGate.commit(planOf(makeReq(op: WriteOp.delete, key: 'd')), ex);
      expect(ex.data, isEmpty);
      final ex2 = await seeded();
      expect(ex2.snapshot(), before);
    });
  });

  group('recovery', () {
    // Her mutasyon sınırında çökme + Recovery: yarım yazım 0, çift kayıt 0.
    Future<void> sweep(WriteOp op, bool withPlan) async {
      final plan = planOf(makeReq(op: op, key: 'c', amount: 777));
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
        if (withPlan && j != null) {
          expect(j.status, JournalStatus.applied);
        }
        if (!withPlan && j != null && n < total) {
          expect(j.status, isNot(JournalStatus.applied));
        }
      }
    }

    for (final op in [WriteOp.create, WriteOp.update]) {
      test('çökme taraması ${op.name}, planla tamamlar', () => sweep(op, true));
      test(
        'çökme taraması ${op.name}, plansız geri alır',
        () => sweep(op, false),
      );
    }
  });
}
