// LIFE-099c2a — #496 incelemesi DÜŞÜK-2: mühürlü satırda anahtar yokken
// resume/_rollback yolları ve araya girme (geri alma ve resume).
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/write_commit.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

List<int> _k() => List<int>.generate(32, (i) => (i * 3 + 1) & 0xFF);

void main() {
  late AppDatabase db;
  late DriftWriteJournalStore store;
  late FakeExecutor data;
  var keyUp = true;

  DriftJournalExecutor exec() => DriftJournalExecutor(
    journal: store,
    data: data,
    inverseCipher: AesGcmInverseCipher(() async {
      if (!keyUp) throw StateError('anahtarlık kilitli');
      return _k();
    }),
  );

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    store = DriftWriteJournalStore(db);
    data = FakeExecutor();
    keyUp = true;
  });
  tearDown(() => db.close());

  final driftKey = 'drift/$kRecId';

  /// Mühürlü satırı commit ile üretir, sonra "yazım hiç olmamış intent"e çevirir
  /// (veri ve adım işaretleri silinir): çökmeden sonraki yarım satır benzetimi.
  Future<(WritePlan, JournalEntry)> sealedIntentFresh() async {
    final plan = planOf(makeReq(key: 'a'));
    await WriteGate.commit(plan, exec());
    final j = (await store.getJournal(plan.journal.journalId))!;
    expect(j.inverseEnc, isNotEmpty);
    final intent = j.copyWith(status: JournalStatus.intent);
    await store.putJournal(intent);
    await db.delete(db.writeJournalSteps).go();
    data.data.clear();
    data.writeLog.clear();
    return (plan, intent);
  }

  /// Mühürlü satırı "plan yazıldı, intent kaldı" durumuna getirir.
  Future<(WritePlan, JournalEntry)> sealedIntentWritten() async {
    final plan = planOf(makeReq(key: 'a'));
    await WriteGate.commit(plan, exec());
    final j = (await store.getJournal(plan.journal.journalId))!;
    final intent = j.copyWith(status: JournalStatus.intent);
    await store.putJournal(intent);
    data.writeLog.clear();
    return (plan, intent);
  }

  void interfere() {
    final cur = Map<String, Object?>.from(data.data[driftKey]!);
    cur['revision'] = 9;
    data.data[driftKey] = cur;
    data.writeLog.clear();
  }

  test('(a) planlı Recovery + anahtar yok: satır intent kalır, yazım yok; '
      'anahtar gelince tamamlanır', () async {
    final (plan, intent) = await sealedIntentFresh();
    keyUp = false;
    final n = await Recovery.run(exec(), (id) async => plan);
    expect(n, 1);
    expect(
      (await store.getJournal(intent.journalId))!.status,
      JournalStatus.intent,
    );
    expect(data.writeLog, isEmpty);
    expect(data.data, isEmpty);

    // commit sürdürme yolu da aynı: 'anahtar yok', satıra dokunulmaz
    final r = await WriteGate.commit(plan, exec());
    expect(r.status, WriteStatus.failed);
    expect(r.error, 'anahtar yok');
    expect(
      (await store.getJournal(intent.journalId))!.status,
      JournalStatus.intent,
    );
    expect(data.writeLog, isEmpty);

    keyUp = true;
    await Recovery.run(exec(), (id) async => plan);
    expect(
      (await store.getJournal(intent.journalId))!.status,
      JournalStatus.applied,
    );
    expect(data.data.containsKey(driftKey), isTrue);
  });

  test('(b) _rollback: adım hatası + anahtar yok -> compensating, '
      "'anahtar yok'; anahtar gelince geri alınır", () async {
    // seal anında anahtar var; ikinci write hata verir ve anahtar düşer.
    final plan = planOf(makeReq(key: 'b'));
    data.failWriteNo = 1;
    final cipher = AesGcmInverseCipher(() async {
      if (data.writes >= 2) throw StateError('anahtarlık kilitli');
      return _k();
    });
    final ex = DriftJournalExecutor(
      journal: store,
      data: data,
      inverseCipher: cipher,
    );
    final r = await WriteGate.commit(plan, ex);
    expect(r.status, WriteStatus.failed);
    expect(r.error, 'anahtar yok');
    expect(
      (await store.getJournal(plan.journal.journalId))!.status,
      JournalStatus.compensating,
    );
    expect(data.data.containsKey(driftKey), isTrue); // adım 0 yazılı kaldı

    keyUp = true;
    await Recovery.run(exec(), (id) async => null);
    expect(
      (await store.getJournal(plan.journal.journalId))!.status,
      JournalStatus.rolledBack,
    );
    expect(data.data, isEmpty);
  });

  test('(c) mühürlü satırda araya girme: geri alma RollbackInterference, '
      'yazım yok', () async {
    final (_, intent) = await sealedIntentWritten();
    interfere();
    await expectLater(
      rollbackFromInverse(exec(), intent),
      throwsA(isA<RollbackInterference>()),
    );
    expect(data.writeLog, isEmpty);
    final snap = data.snapshot();
    await Recovery.run(exec(), (id) async => null);
    expect(
      (await store.getJournal(intent.journalId))!.status,
      JournalStatus.failed,
    );
    expect(data.writeLog, isEmpty);
    expect(data.snapshot(), snap);
  });

  test(
    "(d) mühürlü + resume araya girme: 'araya yazım girdi', yazım yok",
    () async {
      final (plan, intent) = await sealedIntentWritten();
      interfere();
      final r = await WriteGate.commit(plan, exec()); // mevcut intent: resume
      expect(r.status, WriteStatus.failed);
      expect(r.error, 'araya yazım girdi');
      expect(data.writeLog, isEmpty);
      expect(
        (await store.getJournal(intent.journalId))!.status,
        JournalStatus.failed,
      );
    },
  );
}
