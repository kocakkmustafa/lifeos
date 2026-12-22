// YENİ-66a — hesap değişimi bariyeri: süren kalıcı silme bitmeden kapsam
// geçmez; geçiş bekleme süresi aşılınca yine geçer; geçiş sırasında başlayan
// silme yeni hesapta başlar.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';

void main() {
  setUp(() {
    AccountSwitchBarrier.debugReset();
    ScopeService.setCurrentUserId(null);
  });
  tearDown(AccountSwitchBarrier.debugReset);

  test('süren iş yokken geçiş eşzamanlı uygulanır', () {
    final gen = ScopeService.generation;
    final r = AccountSwitchBarrier.switchTo('a');
    expect(r, isNot(isA<Future<void>>()));
    expect(ScopeService.currentUserId(), 'a');
    expect(ScopeService.generation, gen + 1);
  });

  test('süren silme bitene dek kapsam geçmez', () async {
    AccountSwitchBarrier.switchTo('a');
    final release = Completer<void>();
    String? scopeInside;
    final hold = AccountSwitchBarrier.hold(() async {
      await release.future;
      scopeInside = ScopeService.currentUserId();
    });
    await Future<void>.delayed(Duration.zero);
    final sw = AccountSwitchBarrier.switchTo('b');
    expect(sw, isA<Future<void>>());
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(ScopeService.currentUserId(), 'a');
    release.complete();
    await hold;
    await sw;
    expect(scopeInside, 'a');
    expect(ScopeService.currentUserId(), 'b');
    expect(AccountSwitchBarrier.timeoutCount, 0);
  });

  test(
    'geçiş beklerken başlayan iş geçişten sonra yeni hesapta başlar',
    () async {
      AccountSwitchBarrier.switchTo('a');
      final release = Completer<void>();
      final first = AccountSwitchBarrier.hold(() => release.future);
      await Future<void>.delayed(Duration.zero);
      final sw = AccountSwitchBarrier.switchTo('b');
      String? seen;
      final second = AccountSwitchBarrier.hold(() async {
        seen = ScopeService.currentUserId();
      });
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(seen, isNull, reason: 'kapı kapalıyken yeni iş başlamaz');
      release.complete();
      await Future.wait([first, sw as Future<void>, second]);
      expect(seen, 'b');
    },
  );

  test('bekleme süresi aşılınca geçiş yine uygulanır ve sayılır', () async {
    AccountSwitchBarrier.timeout = const Duration(milliseconds: 30);
    AccountSwitchBarrier.switchTo('a');
    final never = Completer<void>();
    unawaited(AccountSwitchBarrier.hold(() => never.future));
    await Future<void>.delayed(Duration.zero);
    await AccountSwitchBarrier.switchTo('b');
    expect(ScopeService.currentUserId(), 'b');
    expect(AccountSwitchBarrier.timeoutCount, 1);
    never.complete();
  });

  test('takılı hold zaman aşımından sonra terk edilir: sonraki geçiş '
      'eşzamanlı, geç biten hold sayacı bozmaz', () async {
    AccountSwitchBarrier.timeout = const Duration(milliseconds: 30);
    AccountSwitchBarrier.switchTo('a');
    final stuck = Completer<void>();
    final h = AccountSwitchBarrier.hold(() => stuck.future);
    await Future<void>.delayed(Duration.zero);
    await AccountSwitchBarrier.switchTo('b');
    expect(AccountSwitchBarrier.timeoutCount, 1);
    expect(AccountSwitchBarrier.activeCount, 0);
    expect(AccountSwitchBarrier.switchTo('a'), isNot(isA<Future<void>>()));
    expect(ScopeService.currentUserId(), 'a');
    stuck.complete();
    await h;
    expect(AccountSwitchBarrier.activeCount, 0);
    final release = Completer<void>();
    final h2 = AccountSwitchBarrier.hold(() => release.future);
    await Future<void>.delayed(Duration.zero);
    expect(AccountSwitchBarrier.activeCount, 1);
    release.complete();
    await h2;
    expect(AccountSwitchBarrier.timeoutCount, 1);
  });

  test('force geçiş beklemez ve kuyruktaki eski geçişleri düşürür', () async {
    AccountSwitchBarrier.switchTo('a');
    final release = Completer<void>();
    final h = AccountSwitchBarrier.hold(() => release.future);
    await Future<void>.delayed(Duration.zero);
    final queued = AccountSwitchBarrier.switchTo('b');
    final forced = AccountSwitchBarrier.switchTo(null, force: true);
    expect(forced, isNot(isA<Future<void>>()));
    expect(ScopeService.currentUserId(), isNull);
    release.complete();
    await h;
    await queued;
    expect(ScopeService.currentUserId(), isNull, reason: 'eski geçiş düştü');
    expect(AccountSwitchBarrier.timeoutCount, 0);
  });

  test('hold bittikten sonra bölgesinde koşan iş içeride sayılmaz', () async {
    AccountSwitchBarrier.switchTo('a');
    late Zone leaked;
    await AccountSwitchBarrier.hold(() async => leaked = Zone.current);
    // Hold bölgesinde başlamış (unawaited/Timer) iş, hold bittikten sonra koşar.
    Object? error;
    leaked.run(() {
      try {
        AccountSwitchBarrier.switchTo('b');
      } catch (e) {
        error = e;
      }
    });
    expect(error, isNull, reason: 'bitmiş hold bölgesi switchTo engellemez');
    expect(ScopeService.currentUserId(), 'b');
    // Bitmiş bölgedeki guard yeniden sayılır (bariyeri atlamaz).
    final release = Completer<void>();
    final h = leaked.run(() => AccountSwitchBarrier.hold(() => release.future));
    await Future<void>.delayed(Duration.zero);
    expect(AccountSwitchBarrier.activeCount, 1);
    release.complete();
    await h;
  });

  test('iç içe hold kapı kapanırken kilitlenmez', () async {
    AccountSwitchBarrier.switchTo('a');
    final release = Completer<void>();
    var innerRan = false;
    final outer = AccountSwitchBarrier.hold(() async {
      await release.future;
      await AccountSwitchBarrier.hold(() async => innerRan = true);
    });
    await Future<void>.delayed(Duration.zero);
    final sw = AccountSwitchBarrier.switchTo('b');
    release.complete();
    await outer.timeout(const Duration(seconds: 1));
    await (sw as Future<void>).timeout(const Duration(seconds: 1));
    expect(innerRan, isTrue);
    expect(AccountSwitchBarrier.timeoutCount, 0);
  });

  test('hold içinden geçiş istenemez', () async {
    await expectLater(
      AccountSwitchBarrier.hold(() async => AccountSwitchBarrier.switchTo('b')),
      throwsStateError,
    );
  });

  test('gövde fırlatsa da sayaç düşer', () async {
    AccountSwitchBarrier.switchTo('a');
    await expectLater(
      AccountSwitchBarrier.hold<void>(() async => throw StateError('x')),
      throwsStateError,
    );
    expect(AccountSwitchBarrier.activeCount, 0);
    expect(AccountSwitchBarrier.switchTo('b'), isNot(isA<Future<void>>()));
  });

  test('ardışık geçişler sırayla uygulanır (A → B → A)', () async {
    AccountSwitchBarrier.switchTo('a');
    final release = Completer<void>();
    final h = AccountSwitchBarrier.hold(() => release.future);
    await Future<void>.delayed(Duration.zero);
    final seen = <String?>[];
    void listener() => seen.add(ScopeService.currentUserId());
    ScopeService.changes.addListener(listener);
    addTearDown(() => ScopeService.changes.removeListener(listener));
    final s1 = AccountSwitchBarrier.switchTo('b');
    final s2 = AccountSwitchBarrier.switchTo('a');
    expect(s2, isA<Future<void>>(), reason: 'öncekinin ardına sıralanır');
    release.complete();
    await h;
    await s1;
    await s2;
    expect(seen, ['b', 'a']);
  });

  test('RecordErasureHook.guard bariyeri tutar', () async {
    AccountSwitchBarrier.switchTo('a');
    final release = Completer<void>();
    final g = RecordErasureHook.guard<void>(['x'], () => release.future);
    await Future<void>.delayed(Duration.zero);
    expect(AccountSwitchBarrier.activeCount, 1);
    final sw = AccountSwitchBarrier.switchTo('b');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(ScopeService.currentUserId(), 'a');
    release.complete();
    await g;
    await sw;
    expect(ScopeService.currentUserId(), 'b');
  });

  test('whenApplied: süren iş yokken aynı karede, yeni kapsamla koşar', () {
    String? seen;
    AccountSwitchBarrier.whenApplied(
      AccountSwitchBarrier.switchTo('a'),
      () => seen = ScopeService.currentUserId(),
    );
    expect(seen, 'a', reason: 'açılış: eşzamanlı, bekleme yok');
  });

  test('YENİ-66c onSwitched: kapsam değişince çağrılır, geçişi bekletmez; '
      'belirteç yenilemede ve güvenli silmede çağrılmaz', () {
    final calls = <String?>[];
    AccountSwitchBarrier.onSwitched = () async {
      calls.add(ScopeService.currentUserId());
      await Completer<void>().future; // hiç bitmeyen tamamlama
    };
    expect(AccountSwitchBarrier.switchTo('a'), isNot(isA<Future<void>>()));
    AccountSwitchBarrier.switchTo('a'); // belirteç yenileme
    AccountSwitchBarrier.switchTo(null, force: true);
    expect(calls, ['a']);
  });

  test(
    'YENİ-66c: arka arkaya iki geçiş, ikisinde de tamamlanacak iş var: '
    'işler geçiş sırasıyla ve beklemeden koşar (widget son hesabı bilir)',
    () async {
      final slowForB = Completer<void>();
      AccountSwitchBarrier.onSwitched = () async {
        if (ScopeService.currentUserId() == 'b') await slowForB.future;
      };
      for (final busy in [false, true]) {
        AccountSwitchBarrier.switchTo('a');
        final release = Completer<void>();
        final h = busy ? AccountSwitchBarrier.hold(() => release.future) : null;
        final order = <String>[];
        for (final u in ['b', 'c']) {
          AccountSwitchBarrier.whenApplied(
            AccountSwitchBarrier.switchTo(u),
            () => order.add(u),
          );
        }
        if (!busy) expect(order, ['b', 'c'], reason: 'aynı karede');
        release.complete();
        await h;
        await pumpEventQueue();
        expect(order, ['b', 'c'], reason: 'süren iş: $busy');
        expect(ScopeService.currentUserId(), 'c');
      }
      slowForB.complete();
    },
  );

  test('whenApplied: geçiş beklerken işi geçiş uygulanınca koşar', () async {
    AccountSwitchBarrier.switchTo('a');
    final release = Completer<void>();
    final h = AccountSwitchBarrier.hold(() => release.future);
    final seen = <String?>[];
    final sw = AccountSwitchBarrier.switchTo('b');
    AccountSwitchBarrier.whenApplied(
      sw,
      () => seen.add(ScopeService.currentUserId()),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(seen, isEmpty, reason: 'eski kapsamda koşmaz');
    release.complete();
    await h;
    await sw;
    await Future<void>.delayed(Duration.zero);
    expect(seen, ['b']);
  });

  test('app.dart oturum geçişlerini whenApplied ile sıralar', () {
    final src = File('lib/app/app.dart').readAsStringSync();
    final calls = RegExp(
      r'_afterSwitch\(\s*AccountSwitchBarrier\.switchTo\(',
    ).allMatches(src);
    expect(calls.length, 2, reason: 'açılış + auth dinleyicisi');
    expect(
      src.contains('AccountSwitchBarrier.whenApplied(switched, then)'),
      isTrue,
    );
  });

  test('mimari: lib içinde setCurrentUserId yalnız bariyerden çağrılır', () {
    const allowed = {
      'lib/core/services/scope_service.dart',
      'lib/core/services/account_switch_barrier.dart',
    };
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final path = f.path.replaceAll(r'\', '/');
      if (allowed.contains(path)) continue;
      if (f.readAsStringSync().contains('setCurrentUserId(')) {
        offenders.add(path);
      }
    }
    expect(offenders, isEmpty);
  });
}
