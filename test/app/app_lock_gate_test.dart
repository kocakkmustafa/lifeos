// F5.1 — uygulama kilidi kapısı sözleşmesi.
import 'dart:async';

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/app_lock_gate.dart';
import 'package:lifeos/app/di/app_lock_providers.dart';
import 'package:lifeos/core/security/app_lock.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _FakeAuth implements AppLockAuthenticator {
  _FakeAuth({this.can = true, List<AppLockOutcome>? outcomes})
    : _outcomes = outcomes ?? [AppLockOutcome.success];

  bool can;
  final List<AppLockOutcome> _outcomes;
  int calls = 0;
  final reasons = <String>[];

  @override
  Future<bool> canAuthenticate() async => can;

  @override
  Future<AppLockOutcome> authenticate(String reason) async {
    reasons.add(reason);
    calls++;
    return _outcomes.length > 1 ? _outcomes.removeAt(0) : _outcomes.first;
  }
}

/// Sonucu test elle verene kadar bekleyen doğrulayıcı (istem uçuşta).
class _HeldAuth implements AppLockAuthenticator {
  int calls = 0;
  Completer<AppLockOutcome>? _pending;

  void finish(AppLockOutcome outcome) => _pending!.complete(outcome);

  @override
  Future<bool> canAuthenticate() async => true;

  @override
  Future<AppLockOutcome> authenticate(String reason) {
    calls++;
    return (_pending = Completer<AppLockOutcome>()).future;
  }
}

const _secret = 'özel içerik';

Widget _harness(AppLockAuthenticator auth, {DateTime Function()? clock}) =>
    ProviderScope(
      overrides: [appLockAuthenticatorProvider.overrideWithValue(auth)],
      child: MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AppLockGate(
          clock: clock,
          child: const Scaffold(body: Text(_secret)),
        ),
      ),
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
}

void main() {
  testWidgets('kilit kapalıyken içerik doğrudan görünür, doğrulama istenmez', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final auth = _FakeAuth();
    await tester.pumpWidget(_harness(auth));
    await _settle(tester);
    expect(find.text(_secret), findsOneWidget);
    expect(find.text('LifeOS kilitli'), findsNothing);
    expect(auth.calls, 0);
  });

  testWidgets('soğuk açılışta kilitlenir; başarılı doğrulama açar', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({AppLockPreferences.key: true});
    final auth = _FakeAuth();
    await tester.pumpWidget(_harness(auth));
    await _settle(tester);
    expect(auth.calls, 1);
    expect(auth.reasons.single, isNotEmpty);
    expect(find.text(_secret), findsOneWidget);
    expect(find.text('LifeOS kilitli'), findsNothing);
  });

  testWidgets('başarısız doğrulamada içerik gizli kalır; tekrar denenebilir', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({AppLockPreferences.key: true});
    final auth = _FakeAuth(
      outcomes: [AppLockOutcome.failed, AppLockOutcome.success],
    );
    await tester.pumpWidget(_harness(auth));
    await _settle(tester);
    expect(find.text('LifeOS kilitli'), findsOneWidget);
    // Offstage içerik boyanmaz ve bulunamaz.
    expect(find.text(_secret), findsNothing);

    await tester.tap(find.text('Kilidi aç'));
    await _settle(tester);
    expect(auth.calls, 2);
    expect(find.text(_secret), findsOneWidget);
  });

  testWidgets('cihazda doğrulama yoksa kullanıcı dışarıda kalmaz', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({AppLockPreferences.key: true});
    final auth = _FakeAuth(can: false);
    await tester.pumpWidget(_harness(auth));
    await _settle(tester);
    expect(find.text(_secret), findsOneWidget);
    expect(auth.calls, 0);
  });

  testWidgets('kısa arka plan kilitlemez; süre aşılınca kilitler', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({AppLockPreferences.key: true});
    var now = DateTime(2026, 10, 31, 12);
    final auth = _FakeAuth(
      outcomes: [
        AppLockOutcome.success,
        AppLockOutcome.failed,
        AppLockOutcome.failed,
      ],
    );
    await tester.pumpWidget(_harness(auth, clock: () => now));
    await _settle(tester);
    expect(find.text(_secret), findsOneWidget);
    expect(auth.calls, 1);

    final binding = tester.binding;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    now = now.add(const Duration(seconds: 10));
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _settle(tester);
    expect(find.text(_secret), findsOneWidget, reason: 'grace içinde');
    expect(auth.calls, 1);

    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    now = now.add(kAppLockGrace);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _settle(tester);
    expect(auth.calls, 2);
    expect(find.text('LifeOS kilitli'), findsOneWidget);
    expect(find.text(_secret), findsNothing);
  });

  final cover = find.byKey(const ValueKey('app-privacy-cover'));

  void asPlatform(TargetPlatform p) {
    debugDefaultTargetPlatformOverride = p;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
  }

  testWidgets(
    'iOS kilit kapalı: inactive örtü YOK (diyalog/arama), resumed içerik görünür',
    (tester) async {
      asPlatform(TargetPlatform.iOS);
      SharedPreferences.setMockInitialValues({});
      final auth = _FakeAuth();
      await tester.pumpWidget(_harness(auth));
      await _settle(tester);
      expect(cover, findsNothing);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(
        cover,
        findsNothing,
        reason: 'izin diyaloğu/arama boş ekran yapmaz',
      );

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(cover, findsNothing);
      expect(find.text(_secret), findsOneWidget);
      expect(auth.calls, 0);
      debugDefaultTargetPlatformOverride = null;
    },
  );

  testWidgets(
    'örtü semantik düğüm taşımaz; örtü varken içerik semantiği durur',
    (tester) async {
      SharedPreferences.setMockInitialValues({AppLockPreferences.key: true});
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_harness(_FakeAuth()));
      await _settle(tester);
      expect(find.semantics.byLabel(_secret), findsOneWidget);

      final binding = tester.binding;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(cover, findsOneWidget);
      expect(find.semantics.byLabel(_secret), findsOneWidget);
      expect(
        find.ancestor(of: cover, matching: find.byType(ExcludeSemantics)),
        findsWidgets,
      );
      expect(
        find.descendant(of: cover, matching: find.byType(Text)),
        findsNothing,
      );
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(find.semantics.byLabel(_secret), findsOneWidget);
      handle.dispose();
    },
  );

  testWidgets(
    'Android kilit açık: inactive geçişinden sonraki ilk pump örtüyü çizer '
    '(kare zorlaması yok); resumed kaldırır',
    (tester) async {
      asPlatform(TargetPlatform.android);
      SharedPreferences.setMockInitialValues({AppLockPreferences.key: true});
      final auth = _FakeAuth();
      await tester.pumpWidget(_harness(auth));
      await _settle(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(cover, findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(cover, findsNothing);
      expect(auth.calls, 1);
      debugDefaultTargetPlatformOverride = null;
    },
  );

  testWidgets(
    'Android kilit kapalı: inactive örtü çizmez (en iyi çaba sınırı)',
    (tester) async {
      asPlatform(TargetPlatform.android);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(_harness(_FakeAuth()));
      await _settle(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(cover, findsNothing);
      debugDefaultTargetPlatformOverride = null;
    },
  );

  testWidgets(
    'iOS kilit açık: inactive→resumed örtüyü açar/kapatır, yeni istem yok',
    (tester) async {
      asPlatform(TargetPlatform.iOS);
      SharedPreferences.setMockInitialValues({AppLockPreferences.key: true});
      final auth = _FakeAuth();
      await tester.pumpWidget(_harness(auth));
      await _settle(tester);
      expect(auth.calls, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(cover, findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _settle(tester);
      expect(cover, findsNothing);
      expect(auth.calls, 1);
      expect(find.text(_secret), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    },
  );

  testWidgets(
    'kilitliyken inactive: örtü yok, kilit ekranı kalır; resumed yeni istem açmaz',
    (tester) async {
      asPlatform(TargetPlatform.iOS);
      SharedPreferences.setMockInitialValues({AppLockPreferences.key: true});
      final auth = _FakeAuth(outcomes: [AppLockOutcome.failed]);
      await tester.pumpWidget(_harness(auth));
      await _settle(tester);
      expect(find.text('LifeOS kilitli'), findsOneWidget);
      expect(auth.calls, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(cover, findsNothing);
      expect(find.text('LifeOS kilitli'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _settle(tester);
      expect(auth.calls, 1, reason: 'relock değil: istem döngüsü yok');
      expect(find.text('LifeOS kilitli'), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    },
  );

  testWidgets('kilit açıkken süre aşılan dönüşte örtü yerine kilit ekranı', (
    tester,
  ) async {
    asPlatform(TargetPlatform.iOS);
    SharedPreferences.setMockInitialValues({AppLockPreferences.key: true});
    var now = DateTime(2026, 12, 11, 12);
    final auth = _FakeAuth(
      outcomes: [AppLockOutcome.success, AppLockOutcome.failed],
    );
    await tester.pumpWidget(_harness(auth, clock: () => now));
    await _settle(tester);

    final binding = tester.binding;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(cover, findsOneWidget);
    now = now.add(kAppLockGrace);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _settle(tester);
    expect(cover, findsNothing);
    expect(find.text('LifeOS kilitli'), findsOneWidget);
    expect(find.text(_secret), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });

  // L2-027: 30 saniye ön planın İLK kaybında başlar, `inactive` dahil
  // (Android son uygulamalar listesi `paused` vermeden dönebilir).
  group('L2-027 inactive süre sayar', () {
    testWidgets('inactive 30 sn\'den uzun, sonra resumed: kilitler', (
      tester,
    ) async {
      asPlatform(TargetPlatform.android);
      SharedPreferences.setMockInitialValues({AppLockPreferences.key: true});
      var now = DateTime(2026, 12, 24, 19);
      final auth = _FakeAuth(
        outcomes: [AppLockOutcome.success, AppLockOutcome.failed],
      );
      await tester.pumpWidget(_harness(auth, clock: () => now));
      await _settle(tester);
      expect(auth.calls, 1);

      final binding = tester.binding;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      now = now.add(kAppLockGrace + const Duration(seconds: 10));
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _settle(tester);
      expect(auth.calls, 2);
      expect(find.text('LifeOS kilitli'), findsOneWidget);
      expect(find.text(_secret), findsNothing);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('inactive 30 sn\'den kısa: kilitlemez', (tester) async {
      asPlatform(TargetPlatform.android);
      SharedPreferences.setMockInitialValues({AppLockPreferences.key: true});
      var now = DateTime(2026, 12, 24, 19);
      final auth = _FakeAuth();
      await tester.pumpWidget(_harness(auth, clock: () => now));
      await _settle(tester);

      final binding = tester.binding;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      now = now.add(kAppLockGrace - const Duration(seconds: 1));
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _settle(tester);
      expect(auth.calls, 1);
      expect(find.text('LifeOS kilitli'), findsNothing);
      expect(find.text(_secret), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets(
      'kendi istemimiz sırasında inactive süre saymaz; iptal ikinci istem açmaz',
      (tester) async {
        asPlatform(TargetPlatform.iOS);
        SharedPreferences.setMockInitialValues({AppLockPreferences.key: true});
        var now = DateTime(2026, 12, 24, 19);
        final auth = _HeldAuth();
        await tester.pumpWidget(_harness(auth, clock: () => now));
        await _settle(tester);
        expect(auth.calls, 1, reason: 'soğuk açılış istemi uçuşta');

        // Face ID / PIN ekranı uygulamayı inactive yapar, kullanıcı uzun
        // bekler ve iptal eder; sonra resumed gelir.
        final binding = tester.binding;
        binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        await tester.pump();
        now = now.add(kAppLockGrace + const Duration(seconds: 20));
        auth.finish(AppLockOutcome.failed);
        await tester.pump();
        binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await _settle(tester);
        expect(auth.calls, 1, reason: 'istem döngüsü yok');
        expect(find.text('LifeOS kilitli'), findsOneWidget);

        // Ters sıra: sonuç resumed'dan SONRA gelir. Burada döngüyü
        // `_tryUnlock`'ın uçuş koruması da önler; bu yarı sıranın kendisini
        // sabitler, inactive korumasını yukarıdaki yarı kanıtlar.
        await tester.tap(find.text('Kilidi aç'));
        await tester.pump();
        expect(auth.calls, 2);
        binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        now = now.add(kAppLockGrace + const Duration(seconds: 5));
        binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pump();
        auth.finish(AppLockOutcome.failed);
        await _settle(tester);
        expect(auth.calls, 2, reason: 'istem döngüsü yok');
        expect(find.text('LifeOS kilitli'), findsOneWidget);
        debugDefaultTargetPlatformOverride = null;
      },
    );

    testWidgets('inactive sonra paused: süre ilk andan sayılır', (
      tester,
    ) async {
      asPlatform(TargetPlatform.android);
      SharedPreferences.setMockInitialValues({AppLockPreferences.key: true});
      var now = DateTime(2026, 12, 24, 19);
      final auth = _FakeAuth(
        outcomes: [AppLockOutcome.success, AppLockOutcome.failed],
      );
      await tester.pumpWidget(_harness(auth, clock: () => now));
      await _settle(tester);

      final binding = tester.binding;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      now = now.add(const Duration(seconds: 20));
      binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      now = now.add(const Duration(seconds: 15));
      binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _settle(tester);
      expect(
        auth.calls,
        2,
        reason: '35 sn ilk inactive\'ten, 15 sn paused\'dan',
      );
      expect(find.text('LifeOS kilitli'), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });
  });

  test('tercih kalıcıdır', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(await container.read(appLockEnabledProvider.future), isFalse);
    await container.read(appLockEnabledProvider.notifier).setEnabled(true);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(AppLockPreferences.key), isTrue);
    expect(container.read(appLockEnabledProvider).value, isTrue);
  });
}
