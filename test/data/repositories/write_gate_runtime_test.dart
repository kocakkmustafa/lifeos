// LIFE-099c2b1 — açılış bağlaması, kalıcı silmede ters bilgi temizliği,
// Error'lu purge ve erase sonrası Recovery.
import 'dart:async';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/hive_data_executor.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/data/repositories/write/body_record_writes.dart';
import 'package:lifeos/data/repositories/write/person_card_writes.dart';
import 'package:lifeos/data/repositories/write/brain_rows.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/data/repositories/write_gate_startup.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../domain/write_gate/write_gate_test_support.dart';
import 'package:lifeos/application/story/kinds/asset_kind.dart'
    show AssetEntityDirectory;
import 'package:lifeos/application/story/story_origin_store.dart';

class _ErrorPurgeStore extends DriftWriteJournalStore {
  _ErrorPurgeStore(super.db);
  @override
  Future<int> purgeInverseOlderThan(Duration maxAge, {required DateTime now}) =>
      throw StateError('purge Error');
}

void main() {
  late AppDatabase db;
  late DriftWriteJournalStore store;
  late FakeExecutor data;
  final now = DateTime.fromMillisecondsSinceEpoch(kNow, isUtc: true);

  DriftJournalExecutor exec() =>
      DriftJournalExecutor.unsealedForTest(journal: store, data: data);

  setUp(() {
    WriteGateRuntime.resetForTest();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    store = DriftWriteJournalStore(db);
    data = FakeExecutor();
  });
  tearDown(() async {
    WriteGateRuntime.resetForTest();
    expect(JournaledWriters.current, isNull);
    await db.close();
  });

  Future<WritePlan> committedPlan(String key) async {
    final plan = planOf(makeReq(key: key));
    await WriteGate.commit(plan, exec());
    return plan;
  }

  test('açılış bağlaması: tutucu kurulur, kanca bağlanır, tanı satırı '
      'değer içermez, ikinci çağrı yok sayılır', () async {
    final lines = <String>[];
    final rt = WriteGateRuntime(
      journal: store,
      executor: exec(),
      planFor: (_) async => null,
    );
    final r = await startWriteGateRuntime(
      db,
      runtimeOverride: rt,
      clock: () => now,
      diag: lines.add,
    );
    expect(r, isNotNull);
    expect(WriteGateRuntime.current, same(rt));
    expect(RecordErasureHook.handler, isNotNull);
    // L2-083: a story names the owner's people from their own cards;
    // L2-067: the owner's things join them (the asset directory wraps the
    // people directory; its own test reads both through the real start).
    expect(EntityDirectories.current, isA<AssetEntityDirectory>());
    expect(TrackerEntryGateWriter.executor, same(rt.executor));
    // L2-039: the writers of the main database get their gate at the start.
    expect(JournaledWriters.current, isA<DriftJournaledWriter>());
    expect(lines.single, startsWith('write_gate_startup: ok'));
    expect(
      await startWriteGateRuntime(db, runtimeOverride: rt, diag: lines.add),
      isNull,
    );
    expect(lines, hasLength(1));
  });

  test('açılış hatası yakalanır: fırlatmaz, yalnız tür adı yazılır', () async {
    final lines = <String>[];
    final rt = WriteGateRuntime(
      journal: _ErrorPurgeStore(db),
      executor: _ThrowingExec(),
      planFor: (_) async => null,
    );
    final r = await startWriteGateRuntime(
      db,
      runtimeOverride: rt,
      clock: () => now,
      diag: lines.add,
    );
    expect(r, isNull);
    expect(lines.single, startsWith('write_gate_startup: hata '));
  });

  test('purge Error atarsa purgeFailed true ve Recovery yine koşar', () async {
    final plan = await committedPlan('p');
    final done = (await store.getJournal(plan.journal.journalId))!;
    await store.putJournal(done.copyWith(status: JournalStatus.intent));
    await db.delete(db.writeJournalSteps).go();
    data.data.clear();
    final r = await runWriteGateStartup(
      journal: _ErrorPurgeStore(db),
      executor: exec(),
      planFor: (_) async => plan,
      now: now,
    );
    expect(r.purgeFailed, isTrue);
    expect(r.processedRows, 1);
    expect(
      (await store.getJournal(plan.journal.journalId))!.status,
      JournalStatus.applied,
    );
  });

  test(
    'kalıcı silme kancası ters bilgiyi siler; işleyici yoksa sessiz',
    () async {
      await RecordErasureHook.erased('x'); // işleyici yok: fırlatmaz
      final plan = await committedPlan('e');
      final id = plan.journal.journalId;
      expect((await store.getJournal(id))!.inverseEnc, isNotEmpty);
      final rt = WriteGateRuntime(
        journal: store,
        executor: exec(),
        planFor: (_) async => null,
      );
      await startWriteGateRuntime(db, runtimeOverride: rt, clock: () => now);
      await RecordErasureHook.erased(plan.journal.recordId);
      expect((await store.getJournal(id))!.inverseEnc, isEmpty);
    },
  );

  test(
    'L2-039: an erasure empties only the erasing owner\'s rows (and rows '
    'without an owner); another account\'s undo data of the same id stays',
    () async {
      JournalEntry row(String id, String owner) => JournalEntry(
        journalId: id,
        ts: kNow,
        source: WriteSource.ui,
        origin: WriteOrigin.confirmed,
        kind: 'lifestyle_factor',
        op: WriteOp.update,
        recordId: 'lf_2026-12-23',
        occurredAt: kNow,
        status: JournalStatus.applied,
        stepCount: 1,
        schemaVersion: 1,
        inverseEnc: Uint8List.fromList([7, 7, 7]),
        ownerRef: owner,
      );
      await store.putJournal(row('j-a', 'acct:a'));
      await store.putJournal(row('j-b', 'acct:b'));
      await store.putJournal(row('j-old', ''));
      final rt = WriteGateRuntime(
        journal: store,
        executor: exec(),
        planFor: (_) async => null,
      );
      await startWriteGateRuntime(db, runtimeOverride: rt, clock: () => now);
      ScopeService.setCurrentUserId('a');
      addTearDown(() => ScopeService.setCurrentUserId(null));
      Future<bool> emptied(String id) async =>
          (await store.getJournal(id))!.inverseEnc.isEmpty;

      await RecordErasureHook.erased('lf_2026-12-23');
      expect(await emptied('j-a'), isTrue);
      expect(await emptied('j-old'), isTrue);
      expect(await emptied('j-b'), isFalse);
      expect((await store.getJournal('j-b'))!.recordId, 'lf_2026-12-23');

      // The old one-argument handler takes the active owner too.
      await store.putJournal(row('j-a2', 'acct:a'));
      await RecordErasureHook.handler!('lf_2026-12-23');
      expect(await emptied('j-a2'), isTrue);
      expect(await emptied('j-b'), isFalse);

      await RecordErasureHook.erased('lf_2026-12-23', ownerRef: 'acct:b');
      expect(await emptied('j-b'), isTrue);
      // Without an owner the store still empties every row of the id.
      await store.putJournal(row('j-c', 'acct:c'));
      await store.eraseRecordTrace('lf_2026-12-23');
      expect(await emptied('j-c'), isTrue);
    },
  );

  test('erase sonrası Recovery silinmiş kaydı yeniden yazmaz, satır '
      'failed', () async {
    final plan = await committedPlan('r');
    final id = plan.journal.journalId;
    final done = (await store.getJournal(id))!;
    await store.putJournal(done.copyWith(status: JournalStatus.intent));
    await db.delete(db.writeJournalSteps).go();
    await store.eraseRecordTrace(done.recordId);
    data.data.clear(); // kayıt silinmiş
    final n = await Recovery.run(exec(), (_) async => plan);
    expect(n, 1);
    expect((await store.getJournal(id))!.status, JournalStatus.failed);
    expect(data.data, isEmpty, reason: 'silinmiş kayıt yeniden yazılmamalı');
  });

  Future<void> toIntent(DriftWriteJournalStore s, WritePlan plan) async {
    final j = (await s.getJournal(plan.journal.journalId))!;
    await s.putJournal(j.copyWith(status: JournalStatus.intent));
  }

  test('iki farklı DB örneği: ikincisinde tutucu, kanca ve Recovery yeni '
      'DB\'ye gider', () async {
    final db2 = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db2.close);
    final store2 = DriftWriteJournalStore(db2);
    final data2 = FakeExecutor();
    final ex2 = DriftJournalExecutor.unsealedForTest(
      journal: store2,
      data: data2,
    );
    final plan = planOf(makeReq(key: 'n2'));
    await WriteGate.commit(plan, ex2);
    await toIntent(store2, plan); // yarım satır yalnız yeni DB'de

    await startWriteGateRuntime(
      db,
      runtimeOverride: WriteGateRuntime(
        journal: store,
        executor: exec(),
        planFor: (_) async => null,
      ),
      clock: () => now,
      diag: (_) {},
    );
    final rt2 = WriteGateRuntime(
      journal: store2,
      executor: ex2,
      planFor: (_) async => null,
    );
    final r = await startWriteGateRuntime(
      db2,
      runtimeOverride: rt2,
      clock: () => now,
      diag: (_) {},
    );
    expect(r, isNotNull);
    expect(r!.processedRows, 1);
    expect(WriteGateRuntime.current, same(rt2));
    expect(
      (await store2.getJournal(plan.journal.journalId))!.status,
      JournalStatus.rolledBack,
    );
    await RecordErasureHook.erased(plan.journal.recordId);
    expect(
      (await store2.getJournal(plan.journal.journalId))!.inverseEnc,
      isEmpty,
    );
  });

  test('forDatabase bileşimi: veri yürütücüsü zinciri, izci hedefi '
      'TrackerHiveExecutor\'da (LIFE-099c2b4, L2-044, L2-077, L2-083)', () async {
    final rt = WriteGateRuntime.forDatabase(db);
    final dataEx = (rt.executor as DriftJournalExecutor).data;
    // The whole chain, link by link: person cards, body, health day entries,
    // brain, tracker.
    expect(dataEx, isA<PersonCardHiveExecutor>());
    final body = (dataEx as PersonCardHiveExecutor).others;
    expect(body, isA<BodyRecordHiveExecutor>());
    final health = (body as BodyRecordHiveExecutor).others;
    expect(health, isA<HealthEntryHiveExecutor>());
    final brain = (health as HealthEntryHiveExecutor).others;
    expect(brain, isA<BrainRowsExecutor>());
    final tracker = (brain as BrainRowsExecutor).others;
    expect(tracker, isA<TrackerHiveExecutor>());
    // izci hedefi (kapsam/kimlik eksik) izci yürütücüsünde yakalanır...
    await expectLater(
      dataEx.read(StoreKind.hive, 'tracker_entries/yalnizanahtar'),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('izci'),
        ),
      ),
    );
    // ...izci olmayan depo `others`a (HiveDataExecutor: others'ı yok →
    // UnsupportedError) gider; FakeExecutor ya da izci yolu olsaydı fırlamazdı.
    await expectLater(
      dataEx.read(StoreKind.drift, 'x/y'),
      throwsA(isA<UnsupportedError>()),
    );
    expect((tracker as TrackerHiveExecutor).others, isA<HiveDataExecutor>());
  });

  test('forDatabase hatasından sonra sonraki çağrı yeniden dener', () async {
    final lines = <String>[];
    final first = await startWriteGateRuntime(
      db,
      build: (_) => throw StateError('kurulamadı'),
      diag: lines.add,
    );
    expect(first, isNull);
    expect(WriteGateRuntime.current, isNull);
    expect(lines.single, startsWith('write_gate_startup: hata '));
    final second = await startWriteGateRuntime(
      db,
      build: (_) => WriteGateRuntime(
        journal: store,
        executor: exec(),
        planFor: (_) async => null,
      ),
      clock: () => now,
      diag: lines.add,
    );
    expect(second, isNotNull);
    expect(WriteGateRuntime.current, isNotNull);
  });

  test('erase, Recovery okuması ile yazması arasına girer: ters bilgi geri '
      'gelmez', () async {
    final plan = await committedPlan('race');
    await toIntent(store, plan);
    final racing = _RacingExec(exec(), () async {
      await store.eraseRecordTrace(plan.journal.recordId);
    });
    await Recovery.run(racing, (_) async => null);
    final row = (await store.getJournal(plan.journal.journalId))!;
    expect(row.status, JournalStatus.rolledBack);
    expect(row.inverseEnc, isEmpty);
  });

  test(
    'Recovery: ilk satır Error atarsa kuyruk tıkanmaz, ikincisi işlenir',
    () async {
      final a = await committedPlan('a');
      final b = planOf(makeReq(key: 'b', recordId: kRecId2));
      await WriteGate.commit(b, exec());
      await toIntent(store, a);
      await toIntent(store, b);
      final n = await Recovery.run(exec(), (id) async {
        if (id == a.journal.journalId) throw UnsupportedError('yürütücü yok');
        return null;
      });
      expect(n, 1, reason: 'atlanan satır işlenmiş sayılmaz');
      expect(
        (await store.getJournal(a.journal.journalId))!.status,
        JournalStatus.intent,
      );
      expect(
        (await store.getJournal(b.journal.journalId))!.status,
        JournalStatus.rolledBack,
      );
    },
  );

  test('açılış sonucu: Error ile atlanan satır skippedRows/skipTypes ile '
      'görünür, işlenmiş sayılmaz', () async {
    final a = await committedPlan('a');
    final b = planOf(makeReq(key: 'b', recordId: kRecId2));
    await WriteGate.commit(b, exec());
    await toIntent(store, a);
    await toIntent(store, b);
    final r = await runWriteGateStartup(
      journal: store,
      executor: exec(),
      planFor: (id) async {
        if (id == a.journal.journalId) throw UnsupportedError('yok');
        return null;
      },
      now: DateTime.now(),
    );
    expect(r.processedRows, 1);
    expect(r.skippedRows, 1);
    expect(r.skipTypes, ['UnsupportedError']);
    expect(r.purgeFailed, isFalse);
  });

  test('listelemeden SONRA erase, silme satırı: geri alma silinmiş veriyi '
      'diriltmez, satır failed', () async {
    await WriteGate.commit(planOf(makeReq(key: 'seed', amount: 100)), exec());
    final del = planOf(makeReq(op: WriteOp.delete, key: 'd'));
    await WriteGate.commit(del, exec());
    expect(data.data, isEmpty);
    await toIntent(store, del);
    final inner = exec();
    final racing = _ListRaceExec(inner, () async {
      await store.eraseRecordTrace(del.journal.recordId);
    });
    final rep = await Recovery.runDetailed(racing, (_) async => null);
    expect(rep.processed, 1);
    expect(
      (await store.getJournal(del.journal.journalId))!.status,
      JournalStatus.failed,
    );
    expect(data.data, isEmpty, reason: 'silinmiş kayıt geri yazılmamalı');
  });

  test('DI\'nın kurduğu locker recordEraseLockKey anahtarlarıyla '
      'writeGateLock\'u gerçekten tutar', () async {
    await startWriteGateRuntime(
      db,
      runtimeOverride: WriteGateRuntime(
        journal: store,
        executor: exec(),
        planFor: (_) async => null,
      ),
      clock: () => now,
      diag: (_) {},
    );
    final inside = Completer<void>();
    final release = Completer<void>();
    final holder = RecordErasureHook.guard<void>(['rec-1', 'rec-2'], () async {
      inside.complete();
      await release.future;
    });
    await inside.future;
    expect(writeGateLock.pendingKeyCount, greaterThanOrEqualTo(2));
    final got = <String>[];
    final waiters = [
      for (final id in ['rec-1', 'rec-2'])
        writeGateLock.synchronized([
          recordEraseLockKey(id),
        ], () async => got.add(id)),
    ];
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(got, isEmpty, reason: 'iki anahtar da tutulmalı');
    release.complete();
    await holder;
    await Future.wait(waiters);
    expect(got, unorderedEquals(['rec-1', 'rec-2']));
  });

  test(
    'yeni DB için kurulum hatası: eski DB\'ye bağlı kanca/tutucu düşer',
    () async {
      await startWriteGateRuntime(
        db,
        runtimeOverride: WriteGateRuntime(
          journal: store,
          executor: exec(),
          planFor: (_) async => null,
        ),
        clock: () => now,
        diag: (_) {},
      );
      expect(RecordErasureHook.handler, isNotNull);
      expect(RecordErasureHook.locker, isNotNull);
      expect(TrackerEntryGateWriter.executor, isNotNull);
      // YENİ-66b: commit bariyeri DB'ye bağlı değil; kurulum düşse de kalır.
      expect(WriteGateBarrier.hold, isNotNull);
      final db2 = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db2.close);
      await startWriteGateRuntime(
        db2,
        build: (_) => throw StateError('x'),
        diag: (_) {},
      );
      expect(WriteGateRuntime.current, isNull);
      expect(RecordErasureHook.handler, isNull);
      expect(RecordErasureHook.locker, isNull);
      // LIFE-099c2b4: kapalı DB'nin yürütücüsüne izci yazımı gitmez.
      expect(TrackerEntryGateWriter.executor, isNull);
      expect(WriteGateBarrier.hold, isNotNull);
      WriteGateRuntime.resetForTest();
      expect(WriteGateBarrier.hold, isNull);
    },
  );

  test('anahtar yokken (InverseKeyUnavailable) satır bozulmaz', () async {
    final good = AesGcmInverseCipher(() async => List.filled(32, 7));
    final sealed = DriftJournalExecutor(
      journal: store,
      data: data,
      inverseCipher: good,
    );
    final plan = planOf(makeReq(key: 'k'));
    await WriteGate.commit(plan, sealed);
    await toIntent(store, plan);
    final before = (await store.getJournal(plan.journal.journalId))!;
    final noKey = DriftJournalExecutor(
      journal: store,
      data: data,
      inverseCipher: AesGcmInverseCipher(() async => throw StateError('yok')),
    );
    await Recovery.run(noKey, (_) async => null);
    final after = (await store.getJournal(plan.journal.journalId))!;
    // compensating = sonraki açılışta yeniden denenir; failed/rolledBack DEĞİL.
    expect(after.status, JournalStatus.compensating);
    expect(after.inverseEnc, before.inverseEnc);
  });
}

/// `journalByStatus` listeledikten SONRA [afterList] çalışır (araya erase).
class _ListRaceExec extends DriftJournalExecutor {
  _ListRaceExec(DriftJournalExecutor inner, this.afterList)
    : super.unsealedForTest(journal: inner.journal, data: inner.data);
  final Future<void> Function() afterList;
  bool _done = false;
  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus status) async {
    final r = await super.journalByStatus(status);
    if (status == JournalStatus.compensating && !_done) {
      _done = true;
      await afterList();
    }
    return r;
  }
}

/// İlk günlük yazımından ÖNCE [onFirstPut] çalıştırır (araya giren erase).
class _RacingExec extends DriftJournalExecutor {
  _RacingExec(DriftJournalExecutor inner, this.onFirstPut)
    : super.unsealedForTest(journal: inner.journal, data: inner.data);
  final Future<void> Function() onFirstPut;
  bool _done = false;
  @override
  Future<void> putJournal(JournalEntry entry) async {
    if (!_done) {
      _done = true;
      await onFirstPut();
    }
    return super.putJournal(entry);
  }
}

class _ThrowingExec extends DriftJournalExecutor {
  _ThrowingExec()
    : super.unsealedForTest(
        journal: DriftWriteJournalStore(
          AppDatabase.forTesting(NativeDatabase.memory()),
        ),
        data: FakeExecutor(),
      );
  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus status) =>
      throw StateError('x');
}
