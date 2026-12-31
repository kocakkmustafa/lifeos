// L2-173 — the question before the first health value: asked once, the answer
// is written for the person who was asked, "Not now" keeps everything else
// going and is said in words, the app's start binds it.
import 'dart:async';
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
import 'package:lifeos/core/privacy/health_consent_report.dart';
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

/// The server's record of the decisions: answers, refuses, or stays silent
/// until the 15 seconds of the real call are over.
class _Record implements ConsentDecisions {
  bool silent = false;
  bool refuses = false;
  int calls = 0;
  final arrived = <Map<String, Object>>[];
  @override
  Future<void> record(
    List<Map<String, Object>> decisions, {
    required String account,
  }) async {
    calls++;
    if (silent) {
      await Future<void>.delayed(const Duration(seconds: 15));
      throw TimeoutException('silent');
    }
    if (refuses) throw const ConsentRemoteFailure('refused');
    arrived
      ..clear()
      ..addAll(decisions);
  }
}

void main() {
  late InMemoryConsentStore store;
  late _Remote remote;
  late String? account;
  late _Record record;
  late WidgetRef root;

  setUp(() {
    record = _Record();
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
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          consentStoreProvider.overrideWithValue(store),
          consentAccountIdProvider.overrideWith((_) => account),
          consentRemoteProvider.overrideWithValue(remote),
          consentDecisionsProvider.overrideWithValue(record),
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

  group('with an account the value does not wait for the server', () {
    const a = 'user-a';
    bool waits() => HealthConsentReport.waits(a, store: store);

    setUp(() {
      account = a;
      ScopeService.setCurrentUserId(a);
    });

    /// A guarded save, "Allow", and one second.
    Future<List<String>> save(WidgetTester tester) async {
      final saved = <String>[];
      await pump(tester);
      unawaited(
        HealthValueConsent.guard(
          () async => saved.add('value'),
        ).then((_) {}, onError: (Object e) => saved.add('$e')),
      );
      await tester.pumpAndSettle();
      await tester.tap(allow);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      return saved;
    }

    testWidgets('a silent server: saved at once, reported when it answers', (
      tester,
    ) async {
      record.silent = true;
      expect(await save(tester), ['value']);
      expect(store.read().log.single.granted, isTrue);
      expect(waits(), isTrue, reason: 'nothing of health may leave yet');
      record.silent = false;
      await tester.pump(const Duration(seconds: 15)); // the call gives up
      expect(waits(), isTrue);
      await tester.pump(const Duration(seconds: 15)); // sent again by itself
      await tester.pump();
      expect(waits(), isFalse);
      expect(record.arrived.single['granted'], isTrue);
    });

    testWidgets('a refusing server: saved at once, asked again with growing '
        'pauses and no more once it took it', (tester) async {
      record.refuses = true;
      expect(await save(tester), ['value']);
      expect((record.calls, waits()), (1, true));
      await tester.pump(const Duration(seconds: 15));
      expect(record.calls, 2);
      await tester.pump(const Duration(seconds: 15));
      expect(record.calls, 2, reason: 'the second pause is longer');
      record.refuses = false;
      await tester.pump(const Duration(seconds: 15));
      await tester.pump();
      expect((record.calls, waits()), (3, false));
      await tester.pump(const Duration(hours: 1));
      expect(record.calls, 3);
    });

    testWidgets('the app closed in between: the consent and the value stand, '
        'the next start reports it', (tester) async {
      record.silent = true;
      expect(await save(tester), ['value']);
      await tester.pumpWidget(const SizedBox());
      ConsentService.debugResetQueues(); // the memory of the process is gone
      await tester.pump(const Duration(seconds: 15));

      record.silent = false;
      await pump(tester);
      expect(HealthValueConsent.blocks(a), isFalse, reason: 'not asked again');
      expect(waits(), isTrue, reason: 'still closed until it is reported');
      await root.read(consentServiceProvider).retryPending();
      expect(waits(), isFalse);
      expect(record.arrived.single['granted'], isTrue);
    });

    testWidgets('taken back in between: closed at once, and the server ends '
        'with the withdrawal', (tester) async {
      record.silent = true;
      expect(await save(tester), ['value']);
      record.silent = false;
      final taken = root
          .read(consentServiceProvider)
          .withdraw(ConsentPurpose.health, source: 'test');
      await tester.pump(const Duration(milliseconds: 1));
      expect(HealthValueConsent.blocks(a), isTrue);
      expect(record.arrived, isEmpty, reason: 'the first call is still out');
      await tester.pump(const Duration(seconds: 15));
      await taken;
      expect([for (final d in record.arrived) d['granted']], [true, false]);
      await tester.pump(const Duration(hours: 1));
      expect(HealthValueConsent.blocks(a), isTrue);
      expect([for (final d in record.arrived) d['granted']], [true, false]);
    });

    testWidgets('a consent the device cannot keep still refuses and says so', (
      tester,
    ) async {
      store.failWrites = true;
      expect(await save(tester), ['HealthValueNotAllowed']);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(record.calls, 0);
    });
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
