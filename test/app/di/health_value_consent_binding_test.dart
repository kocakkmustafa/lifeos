// L2-173 — the question before the first health value: asked once, the answer
// is written for the person who was asked, "Not now" keeps everything else
// going and is said in words, the app's start binds it.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/di/health_value_consent_binding.dart';
import 'package:lifeos/app/routes/consent_route_path.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/features/privacy/consent/health_value_sheet.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _Remote implements ConsentRemote {
  int calls = 0;
  @override
  Future<void> put({
    required String consentVersion,
    required List<String> scope,
    required String account,
  }) async => calls++;
  @override
  Future<void> delete({required String account}) async => calls++;
}

void main() {
  late InMemoryConsentStore store;
  late _Remote remote;
  late String? account;

  setUp(() {
    store = InMemoryConsentStore();
    remote = _Remote();
    account = null;
    ScopeService.setCurrentUserId(null);
  });
  tearDown(() {
    HealthValueConsent.gate = null;
    ScopeService.setCurrentUserId(null);
  });

  Future<void> pump(WidgetTester tester) async {
    // Inside the test: the queues belong to its clock.
    ConsentService.debugResetQueues();
    final key = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: key,
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold()),
        GoRoute(
          path: consentCenterPath,
          builder: (_, _) => const Scaffold(body: Text('permissions')),
        ),
      ],
    );
    addTearDown(router.dispose);
    late WidgetRef root;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          consentStoreProvider.overrideWithValue(store),
          consentAccountIdProvider.overrideWith((_) => account),
          consentRemoteProvider.overrideWithValue(remote),
          consentEffectsProvider.overrideWithValue(const NoConsentEffects()),
        ],
        child: Consumer(
          builder: (_, ref, _) {
            root = ref;
            return MaterialApp.router(
              routerConfig: router,
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    bindHealthValueConsent(root.read, navigator: () => key.currentContext);
  }

  final sheet = find.byType(HealthValueSheet);
  final allow = find.byKey(const ValueKey('health-value-allow'));
  final notNow = find.byKey(const ValueKey('health-value-notnow'));
  final l = lookupAppLocalizations(const Locale('en'));

  testWidgets('a guest: two saves at once, one question; yes is kept for the '
      'guest alone, without the network, and never asked again', (
    tester,
  ) async {
    await pump(tester);
    final first = HealthValueConsent.given();
    final second = HealthValueConsent.given();
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
    expect(find.text(l.healthConsentAskTitle), findsOneWidget);
    expect(find.text(l.consentHealthBody), findsOneWidget);
    expect(store.read(), ConsentSnapshot.empty, reason: 'nothing before yes');
    await tester.tap(allow);
    await tester.pumpAndSettle();
    expect((await first, await second), (true, true));
    final e = store.read().log.single;
    expect(
      (e.purpose, e.accountId, e.granted, e.source),
      (ConsentPurpose.health, null, true, 'health.value'),
    );
    expect(await HealthValueConsent.given(), isTrue);
    expect(sheet, findsNothing);
    expect(remote.calls, 0);
    // An account that signs in later has not agreed to anything.
    ScopeService.setCurrentUserId('user-a');
    expect(HealthValueConsent.blocks('user-a'), isTrue);
  });

  testWidgets('"Not now": no record, said with a way to the permissions; the '
      'next save asks nothing and says it again', (tester) async {
    await pump(tester);
    final first = HealthValueConsent.given();
    await tester.pumpAndSettle();
    await tester.tap(notNow);
    await tester.pumpAndSettle();
    expect(await first, isFalse);
    expect(store.read(), ConsentSnapshot.empty);
    expect(find.text(l.healthConsentRefused), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text(l.healthConsentRefused), findsNothing);
    expect(await HealthValueConsent.given(), isFalse);
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(find.text(l.healthConsentRefused), findsOneWidget);
    await tester.tap(find.text(l.consentCardOpen));
    await tester.pumpAndSettle();
    expect(find.text('permissions'), findsOneWidget);
  });

  testWidgets('a tap beside the question is no consent', (tester) async {
    await pump(tester);
    final asked = HealthValueConsent.given();
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(await asked, isFalse);
    expect(store.read(), ConsentSnapshot.empty);
  });

  testWidgets('the account changed while the question stood open: the yes is '
      'written for nobody', (tester) async {
    account = 'user-a';
    ScopeService.setCurrentUserId('user-a');
    await pump(tester);
    final asked = HealthValueConsent.given('user-a');
    await tester.pumpAndSettle();
    ScopeService.setCurrentUserId('user-b');
    await tester.tap(allow);
    await tester.pumpAndSettle();
    expect(await asked, isFalse);
    expect(store.read(), ConsentSnapshot.empty);
  });

  testWidgets('an account: an older agreement does not count, the new one '
      'does; a withdrawal closes at once', (tester) async {
    account = 'user-a';
    ScopeService.setCurrentUserId('user-a');
    store = InMemoryConsentStore(
      initial: ConsentSnapshot([
        ConsentEntry(
          purpose: ConsentPurpose.health,
          granted: true,
          textVersion: 'health-v1',
          scopeVersion: 1,
          decidedAt: DateTime.utc(2026, 12, 1),
          source: 'old',
          accountId: 'user-a',
        ),
      ]),
    );
    await pump(tester);
    final asked = HealthValueConsent.given();
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
    await tester.tap(allow);
    await tester.pumpAndSettle();
    expect(await asked, isTrue);
    expect(store.read().log.last.accountId, 'user-a');
    await store.write(
      store.read().withWithdrawal(
        ConsentPurpose.health,
        at: DateTime.utc(2026, 12, 2),
        source: 'test',
        accountId: 'user-a',
      ),
    );
    expect(HealthValueConsent.blocks('user-a'), isTrue);
  });

  testWidgets('the question fits a small phone with large letters in every '
      'language', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final locale in AppLocalizations.supportedLocales) {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(locale),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const Scaffold(body: HealthValueSheet()),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$locale');
      await tester.ensureVisible(notNow);
      expect(notNow, findsOneWidget, reason: '$locale');
    }
  });

  test('the root of the app binds it before any screen', () {
    final app = File('lib/app/app.dart').readAsStringSync();
    final init = app.substring(app.indexOf('void initState()'));
    expect(
      init.substring(0, init.indexOf('\n  }')),
      contains('bindHealthValueConsent('),
    );
  });
}
