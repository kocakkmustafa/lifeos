// LIFE-099c2a — Hive veri yürütücüsü: gerçek Hive (geçici dizin), gidiş-dönüş,
// silme, commit -> Recovery uçtan uca (drift + hive adımlı plan), araya girme.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/hive_data_executor.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

class _World {
  int count = 0;
  int? crashAt;
  void tick() {
    if (crashAt == count) throw SimulatedCrash();
    count++;
  }
}

Future<Box<String>> _open(String n) => Hive.openBox<String>(n);

HiveDataExecutor _hx() => HiveDataExecutor(openBox: _open);

/// Çökme sayacı hive yazım/silmesinde de işler.
class _CrashHive extends HiveDataExecutor {
  _CrashHive(this.world, FakeExecutor others)
    : super(openBox: _open, others: others);
  final _World world;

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

const _hiveTarget = 'lifeos_box/rec/1';

WritePlan _plan({
  required String key,
  WriteOp op = WriteOp.create,
  Map<String, Object?> hivePayload = const {'v': 1, 'a': 'x'},
}) {
  final base = planOf(
    op == WriteOp.delete
        ? makeReq(op: op, key: key)
        : makeReq(key: key, amount: 321),
  );
  final steps = [
    base.steps[0],
    WriteStep(
      stepNo: 1,
      store: StoreKind.hive,
      op: op,
      target: _hiveTarget,
      payload: op == WriteOp.delete ? const {} : hivePayload,
    ),
  ];
  return WritePlan(
    steps: steps,
    undo: UndoPlan([
      for (final s in steps.reversed)
        UndoTarget(stepNo: s.stepNo, store: s.store, target: s.target),
    ]),
    journal: base.journal,
    idempotencyKey: base.idempotencyKey,
    expectedRevision: base.expectedRevision,
  );
}

void main() {
  late Directory dir;
  late AppDatabase db;
  late DriftWriteJournalStore store;
  late FakeExecutor drift;
  late _World world;

  void initHive() => Hive.init(dir.path);

  /// Süreç ölümü + yeniden açılış: Hive kapanır, aynı dizinden açılır.
  Future<void> restartHive() async {
    await Hive.close();
    initHive();
  }

  DriftJournalExecutor exec() => DriftJournalExecutor.unsealedForTest(
    journal: store,
    data: _CrashHive(world, drift),
    onJournalMutation: world.tick,
  );

  Future<Map<String, Object?>?> hiveGet() =>
      _hx().read(StoreKind.hive, _hiveTarget);

  setUp(() {
    dir = Directory.systemTemp.createTempSync('hv_');
    initHive();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    store = DriftWriteJournalStore(db);
    drift = FakeExecutor();
    world = _World();
  });
  tearDown(() async {
    await db.close();
    await Hive.close();
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  group('HiveDataExecutor', () {
    test('gidiş-dönüş: yük bire bir, yeniden açılışta da', () async {
      final h = _hx();
      final payload = {
        'n': 7,
        'i': 'ç ğ',
        'l': [1, 'a', null],
        'm': {'x': true},
        'z': null,
      };
      await h.write(StoreKind.hive, _hiveTarget, payload);
      expect(await h.read(StoreKind.hive, _hiveTarget), payload);
      await restartHive();
      expect(await _hx().read(StoreKind.hive, _hiveTarget), payload);
    });

    test(
      'yokken null; silme sonrası null; silinmişi silmek zararsız',
      () async {
        final h = _hx();
        expect(await h.read(StoreKind.hive, _hiveTarget), isNull);
        await h.write(StoreKind.hive, _hiveTarget, {'a': 1});
        await h.delete(StoreKind.hive, _hiveTarget);
        expect(await h.read(StoreKind.hive, _hiveTarget), isNull);
        await h.delete(StoreKind.hive, _hiveTarget);
        expect(await h.read(StoreKind.hive, _hiveTarget), isNull);
      },
    );

    test(
      'hedef biçimi: kutu/anahtar; anahtar / içerebilir; bozuk hata',
      () async {
        expect(HiveDataExecutor.parseTarget('b/k/1'), ('b', 'k/1'));
        for (final bad in ['', 'b', '/k', 'b/']) {
          expect(
            () => HiveDataExecutor.parseTarget(bad),
            throwsFormatException,
          );
        }
        await expectLater(
          _hx().write(StoreKind.hive, 'bozuk', {'a': 1}),
          throwsFormatException,
        );
      },
    );

    test(
      'hedef: ASCII dışı kutu/anahtar ve 256 karakter anahtar FormatException '
      '(Exception); 255 geçer',
      () async {
        for (final bad in [
          'kutu/çay',
          'küt/a',
          'b/${'k' * 256}',
          // Kutu adı yalnız [a-z0-9_]: büyük harf diskte takma ad olur.
          'Kutu/a',
          'ku-tu/a',
          'ku tu/a',
          'ku.tu/a',
        ]) {
          expect(
            () => HiveDataExecutor.parseTarget(bad),
            throwsA(isA<FormatException>()),
          );
        }
        expect(HiveDataExecutor.parseTarget('b/${'k' * 255}').$2.length, 255);
        await expectLater(
          _hx().write(StoreKind.hive, 'b/${'k' * 256}', {'a': 1}),
          throwsA(isA<FormatException>()),
        );
      },
    );

    test('read olmayan kutuyu açmaz (diskte dosya yaratmaz); '
        'değer nesne değilse FormatException', () async {
      var opens = 0;
      final h = HiveDataExecutor(
        openBox: (n) {
          opens++;
          return _open(n);
        },
      );
      expect(await h.read(StoreKind.hive, 'yokkutu/x'), isNull);
      expect(opens, 0);
      expect(dir.listSync(), isEmpty);
      final box = await Hive.openBox<String>('kb');
      await box.put('liste', '[1,2]');
      await expectLater(
        h.read(StoreKind.hive, 'kb/liste'),
        throwsA(isA<FormatException>()),
      );
    });

    test(
      'kutular ayrı; hive dışı depo others yoksa UnsupportedError',
      () async {
        final h = _hx();
        await h.write(StoreKind.hive, 'ka/x', {'a': 1});
        expect(await h.read(StoreKind.hive, 'kb/x'), isNull);
        await expectLater(
          h.read(StoreKind.drift, 'x'),
          throwsA(isA<UnsupportedError>()),
        );
        expect(
          () => h.putJournal(
            JournalEntry(
              journalId: 'j',
              ts: 1,
              source: WriteSource.chat,
              origin: WriteOrigin.confirmed,
              kind: 'movement',
              op: WriteOp.create,
              recordId: 'r',
              occurredAt: 1,
              status: JournalStatus.intent,
              stepCount: 1,
              schemaVersion: 1,
              inverseEnc: JournalEntry.emptyInverse,
            ),
          ),
          throwsA(isA<UnsupportedError>()),
        );
      },
    );
  });

  group('commit ve Recovery (drift + hive)', () {
    test(
      'commit iki depoya yazar; silme planı hive kaydını kaldırır',
      () async {
        final r = await WriteGate.commit(_plan(key: 'a'), exec());
        expect(r.status, WriteStatus.applied);
        expect(await hiveGet(), {'v': 1, 'a': 'x'});
        expect(drift.data, isNotEmpty);
        final d = await WriteGate.commit(
          _plan(key: 'd', op: WriteOp.delete),
          exec(),
        );
        expect(d.status, WriteStatus.applied);
        expect(await hiveGet(), isNull);
      },
    );

    for (final withPlan in [true, false]) {
      test(
        'çökme taraması (${withPlan ? "planlı ileri tamamlama" : "plansız geri alma"})',
        () async {
          final plan = _plan(key: 'c');
          // referans: çökmesiz toplam tık
          world.crashAt = null;
          await WriteGate.commit(plan, exec());
          final total = world.count;
          expect(total, greaterThanOrEqualTo(6));
          await db.close();
          await Hive.close();
          dir.deleteSync(recursive: true);

          for (var n = 0; n <= total; n++) {
            dir = Directory.systemTemp.createTempSync('hv_');
            initHive();
            db = AppDatabase.forTesting(NativeDatabase.memory());
            store = DriftWriteJournalStore(db);
            drift = FakeExecutor();
            world = _World()..crashAt = n;
            try {
              await WriteGate.commit(plan, exec());
            } on SimulatedCrash {
              // süreç ölümü
            }
            world.crashAt = null;
            await restartHive();
            await Recovery.run(exec(), (id) async => withPlan ? plan : null);

            final j = await store.getJournal(plan.journal.journalId);
            if (j == null) {
              expect(await hiveGet(), isNull, reason: 'n=$n günlüksüz');
              expect(drift.data, isEmpty, reason: 'n=$n');
            } else if (withPlan || j.status == JournalStatus.applied) {
              // (plansızda applied yalnız çökmesiz n=total turunda)
              expect(j.status, JournalStatus.applied, reason: 'n=$n');
              expect(await hiveGet(), {'v': 1, 'a': 'x'}, reason: 'n=$n');
              expect(drift.data, isNotEmpty, reason: 'n=$n');
            } else {
              expect(j.status, JournalStatus.rolledBack, reason: 'n=$n');
              expect(await hiveGet(), isNull, reason: 'n=$n');
              expect(drift.data, isEmpty, reason: 'n=$n');
            }
            expect(await store.journalByStatus(JournalStatus.intent), isEmpty);
            expect(
              await store.journalByStatus(JournalStatus.compensating),
              isEmpty,
            );
            await db.close();
            await Hive.close();
            dir.deleteSync(recursive: true);
          }
          // tearDown için tek bir canlı ortam bırak
          dir = Directory.systemTemp.createTempSync('hv_');
          initHive();
          db = AppDatabase.forTesting(NativeDatabase.memory());
        },
      );
    }

    test('geri alma önceki hive değerini geri yazar (update)', () async {
      await Hive.openBox<String>('lifeos_box');
      await _hx().write(StoreKind.hive, _hiveTarget, {'v': 0, 'a': 'eski'});
      final plan = _plan(key: 'u');
      await WriteGate.commit(plan, exec());
      expect(await hiveGet(), {'v': 1, 'a': 'x'});
      final j = (await store.getJournal(plan.journal.journalId))!;
      await store.putJournal(j.copyWith(status: JournalStatus.intent));
      await Recovery.run(exec(), (id) async => null);
      expect(await hiveGet(), {'v': 0, 'a': 'eski'});
      expect(
        (await store.getJournal(plan.journal.journalId))!.status,
        JournalStatus.rolledBack,
      );
    });

    test('araya girme (hive hedefi): geri alma yazmaz, satır failed', () async {
      final plan = _plan(key: 'i');
      await WriteGate.commit(plan, exec());
      final j = (await store.getJournal(plan.journal.journalId))!;
      await store.putJournal(j.copyWith(status: JournalStatus.intent));
      // başkası hive hedefini değiştirdi
      await _hx().write(StoreKind.hive, _hiveTarget, {'v': 99, 'a': 'baskasi'});
      final driftBefore = drift.snapshot();
      await Recovery.run(exec(), (id) async => null);
      expect(await hiveGet(), {'v': 99, 'a': 'baskasi'});
      expect(drift.snapshot(), driftBefore);
      expect(
        (await store.getJournal(plan.journal.journalId))!.status,
        JournalStatus.failed,
      );
    });

    test('araya girme (hive hedefi): planlı ileri tamamlama yazmaz', () async {
      final plan = _plan(key: 'r');
      // Her iki depo yazıldı, adım 1 işaretinde (mark1) çökme: intent kalır.
      world.crashAt = 4; // intent(0) w0(1) mark0(2) hive w1(3) -> 4 = mark1
      try {
        await WriteGate.commit(plan, exec());
      } on SimulatedCrash {
        // süreç ölümü
      }
      world.crashAt = null;
      // araya girme: hedef ne prior (null) ne written
      await _hx().write(StoreKind.hive, _hiveTarget, {'v': 99});
      await Recovery.run(exec(), (id) async => plan);
      expect(await hiveGet(), {'v': 99});
      expect(
        (await store.getJournal(plan.journal.journalId))!.status,
        JournalStatus.failed,
      );
    });
  });
}
