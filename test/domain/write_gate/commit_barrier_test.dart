// YENİ-66b — kapı commit'i hesap değişimi bariyerinin sayacına girer:
// süren commit bitmeden kapsam değişmez; kapı kapalıyken başlayan commit
// kilit almadan geçişi bekler; Recovery sayaca girmez.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'write_gate_test_support.dart';

/// İlk `write` çağrısında [entered] tamamlanır, [release] beklenir.
class _BlockingExecutor extends FakeExecutor {
  final Completer<void> entered = Completer<void>();
  final Completer<void> release = Completer<void>();
  bool block = true;

  @override
  Future<void> write(StoreKind s, String t, Map<String, Object?> p) async {
    if (block) {
      block = false;
      entered.complete();
      await release.future;
    }
    return super.write(s, t, p);
  }
}

void main() {
  setUp(() {
    AccountSwitchBarrier.debugReset();
    WriteGateBarrier.hold = AccountSwitchBarrier.hold;
    AccountSwitchBarrier.switchTo('a');
  });

  tearDown(() {
    WriteGateBarrier.hold = null;
    AccountSwitchBarrier.debugReset();
    ScopeService.setCurrentUserId(null);
    expect(writeGateLock.pendingKeyCount, 0);
  });

  test('süren commit bitmeden hesap geçişi uygulanmaz', () async {
    final ex = _BlockingExecutor();
    final commit = WriteGate.commit(planOf(makeReq(key: 'b1')), ex);
    await ex.entered.future;
    expect(AccountSwitchBarrier.activeCount, 1);

    final sw = AccountSwitchBarrier.switchTo('b');
    expect(sw, isA<Future<void>>(), reason: 'süren commit varken beklemeli');
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(ScopeService.currentUserId(), 'a');

    ex.release.complete();
    final r = await commit;
    expect(r.status, WriteStatus.applied);
    await sw;
    expect(ScopeService.currentUserId(), 'b');
    expect(AccountSwitchBarrier.timeoutCount, 0);
    expect(AccountSwitchBarrier.activeCount, 0);
  });

  test('kapı kapalıyken başlayan commit kilit almadan geçişi bekler', () async {
    final release = Completer<void>();
    final erasing = AccountSwitchBarrier.hold(() => release.future);
    final sw = AccountSwitchBarrier.switchTo('b');

    final ex = FakeExecutor();
    String? scopeAtWrite;
    final commit = WriteGate.commit(planOf(makeReq(key: 'b2')), ex).then((r) {
      scopeAtWrite = ScopeService.currentUserId();
      return r;
    });
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(ex.journals, isEmpty, reason: 'commit kapıda beklemeli');
    expect(
      writeGateLock.pendingKeyCount,
      0,
      reason: 'kapıda bekleyen commit kilit tutmaz',
    );

    release.complete();
    await erasing;
    await sw;
    final r = await commit;
    expect(r.status, WriteStatus.applied);
    expect(scopeAtWrite, 'b');
    expect(ex.journals['j-b2']!.status, JournalStatus.applied);
  });

  test('bariyer kancası yokken commit beklemez', () async {
    WriteGateBarrier.hold = null;
    final ex = _BlockingExecutor();
    final commit = WriteGate.commit(planOf(makeReq(key: 'b3')), ex);
    await ex.entered.future;
    expect(AccountSwitchBarrier.activeCount, 0);
    expect(AccountSwitchBarrier.switchTo('b'), isNot(isA<Future<void>>()));
    ex.release.complete();
    expect((await commit).status, WriteStatus.applied);
  });

  test('Recovery sayaca girmez: süren Recovery geçişi bekletmez', () async {
    final plan = planOf(makeReq(key: 'b4'));
    final ex = _BlockingExecutor()..block = false;
    ex.crashAtMutation = 1;
    try {
      await WriteGate.commit(plan, ex);
    } on SimulatedCrash {
      // beklenen: intent yazıldı, adım yazılmadı
    }
    ex.crashAtMutation = null;
    expect(ex.journals['j-b4']!.status, JournalStatus.intent);

    ex.block = true;
    final recovery = Recovery.runDetailed(ex, (id) async => plan);
    await ex.entered.future;
    expect(AccountSwitchBarrier.activeCount, 0);
    expect(
      AccountSwitchBarrier.switchTo('b'),
      isNot(isA<Future<void>>()),
      reason: 'Recovery geçişi geciktirmez',
    );
    expect(ScopeService.currentUserId(), 'b');
    ex.release.complete();
    await recovery;
    expect(ex.journals['j-b4']!.status, JournalStatus.applied);
  });

  test('hold içindeki commit kapı kapalıyken kilitlenmez (iç içe)', () async {
    final ex = FakeExecutor();
    final go = Completer<void>();
    final outer = AccountSwitchBarrier.hold(() async {
      await go.future;
      return WriteGate.commit(planOf(makeReq(key: 'b5')), ex);
    });
    final sw = AccountSwitchBarrier.switchTo('b');
    go.complete();
    final r = await outer.timeout(const Duration(seconds: 1));
    expect(r.status, WriteStatus.applied);
    await sw;
    expect(ScopeService.currentUserId(), 'b');
    expect(AccountSwitchBarrier.timeoutCount, 0);
  });
}
