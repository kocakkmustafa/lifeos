// LIFE-099c2b2 — erase/Recovery ortak kilidi: Recovery satırı kilit içinde
// yeniden okur; kalıcı silme + kanca aynı kayıt anahtarıyla serileşir.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'write_gate_test_support.dart';

/// Listeleme döndükten hemen sonra [afterList] çalışır (araya silme girer).
class _HookedExecutor extends FakeExecutor {
  Future<void> Function()? afterList;

  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus s) async {
    final r = await super.journalByStatus(s);
    final h = afterList;
    if (h != null && s == JournalStatus.compensating) {
      afterList = null;
      await h();
    }
    return r;
  }
}

/// Kalıcı silmenin günlük etkisi: ters bilgi boşalır, kayıt gider.
void _erase(FakeExecutor ex, String journalId) {
  ex.journals[journalId] = ex.journals[journalId]!.copyWith(
    inverseEnc: JournalEntry.emptyInverse,
  );
  ex.data.clear();
}

/// Kayıt, adım yazılmadan intent'te çökmüş durumda.
Future<(_HookedExecutor, WritePlan)> _crashedAtIntent() async {
  final plan = planOf(makeReq(key: 'e1'));
  final ex = _HookedExecutor()..crashAtMutation = 1;
  try {
    await WriteGate.commit(plan, ex);
  } on SimulatedCrash {
    // beklenen
  }
  ex.crashAtMutation = null;
  return (ex, plan);
}

void main() {
  tearDown(() {
    RecordErasureHook.locker = null;
    expect(writeGateLock.pendingKeyCount, 0);
  });

  test(
    '(a) listeleme sonrası silme araya girer: silinmiş kayıt yazılmaz',
    () async {
      final (ex, plan) = await _crashedAtIntent();
      expect(ex.journals['j-e1']!.status, JournalStatus.intent);
      ex.afterList = () async => _erase(ex, 'j-e1');
      // intent satırı listelenir; compensating listesi sonra okunur ve araya
      // silme girer.
      await Recovery.runDetailed(ex, (id) async => plan);
      expect(ex.data, isEmpty, reason: 'silinmiş kayıt geri yazılmamalı');
      expect(ex.writeLog, isEmpty);
      expect(ex.journals['j-e1']!.status, JournalStatus.failed);
      expect(ex.journals['j-e1']!.inverseEnc, isEmpty);
    },
  );

  test(
    '(b) silme guard\'ı tutarken Recovery bekler, sonra taze satırı görür',
    () async {
      final (ex, plan) = await _crashedAtIntent();
      RecordErasureHook.locker =
          <T>(Iterable<String> ids, Future<T> Function() body) =>
              writeGateLock.synchronized(ids.map(recordEraseLockKey), body);
      final inGuard = Completer<void>();
      final release = Completer<void>();
      final erasing = RecordErasureHook.guard([kRecId], () async {
        inGuard.complete();
        await release.future;
        _erase(ex, 'j-e1');
      });
      await inGuard.future;
      final recovery = Recovery.runDetailed(ex, (id) async => plan);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(ex.writeLog, isEmpty, reason: 'Recovery kilitte beklemeli');
      expect(ex.journals['j-e1']!.status, JournalStatus.intent);
      release.complete();
      await erasing;
      await recovery;
      expect(ex.writeLog, isEmpty);
      expect(ex.data, isEmpty);
      expect(ex.journals['j-e1']!.status, JournalStatus.failed);
    },
  );

  test(
    '(b2) silme guard\'ı tutarken normal commit erase: anahtarını bekler',
    () async {
      final ex = FakeExecutor();
      final plan = planOf(makeReq(key: 'c1'));
      RecordErasureHook.locker =
          <T>(Iterable<String> ids, Future<T> Function() body) =>
              writeGateLock.synchronized(ids.map(recordEraseLockKey), body);
      final inGuard = Completer<void>();
      final release = Completer<void>();
      final erasing = RecordErasureHook.guard([kRecId], () async {
        inGuard.complete();
        await release.future;
      });
      await inGuard.future;
      final commit = WriteGate.commit(plan, ex);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(ex.writeLog, isEmpty, reason: 'commit silmeyi beklemeli');
      expect(ex.journals, isEmpty);
      release.complete();
      await erasing;
      final r = await commit;
      expect(r.status, WriteStatus.applied);
      expect(ex.journals['j-c1']!.status, JournalStatus.applied);
    },
  );

  test(
    '(c) kilitleyici atanmamışken guard gövdeyi doğrudan çalıştırır',
    () async {
      RecordErasureHook.locker = null;
      var ran = 0;
      final v = await RecordErasureHook.guard(['x'], () async {
        ran++;
        return 7;
      });
      expect(v, 7);
      expect(ran, 1);
      expect(writeGateLock.pendingKeyCount, 0);
    },
  );

  // Gerekçe: Recovery yalnız intent/compensating işler (recovery.dart ~56-58);
  // applied satırın ters bilgisi yalnız 30 günlük saklamada boşalır
  // (drift_write_journal_store.dart ~104). Takip: YENİ-66.
  test('LIFE-099c2b2 K5: applied satır ters bilgisiyle varken Recovery '
      'hiçbir şeye dokunmaz', () async {
    final ex = FakeExecutor();
    final plan = planOf(makeReq(key: 'a1'));
    final r0 = await WriteGate.commit(plan, ex);
    expect(r0.status, WriteStatus.applied);
    final before = ex.journals['j-a1']!;
    expect(before.status, JournalStatus.applied);
    expect(before.inverseEnc, isNot(JournalEntry.emptyInverse));
    expect(before.inverseEnc, isNotEmpty);
    final dataBefore = ex.snapshot();
    final writesBefore = ex.writeLog.length;
    final deletesBefore = ex.deletes;

    final r = await Recovery.runDetailed(ex, (id) async => plan);

    expect(r.processed, 0);
    expect(ex.writeLog.length, writesBefore, reason: 'veri yazılmadı');
    expect(ex.deletes, deletesBefore, reason: 'veri silinmedi');
    expect(ex.snapshot(), dataBefore);
    expect(ex.journals['j-a1']!.status, JournalStatus.applied);
    expect(ex.journals['j-a1']!.inverseEnc, before.inverseEnc);
  });

  test('satır artık intent/compensating değilse dokunulmaz', () async {
    final (ex, plan) = await _crashedAtIntent();
    ex.afterList = () async {
      ex.journals['j-e1'] = ex.journals['j-e1']!.copyWith(
        status: JournalStatus.rolledBack,
      );
    };
    final r = await Recovery.runDetailed(ex, (id) async => plan);
    expect(ex.writeLog, isEmpty);
    expect(ex.journals['j-e1']!.status, JournalStatus.rolledBack);
    expect(r.skipped, 0);
  });
}
