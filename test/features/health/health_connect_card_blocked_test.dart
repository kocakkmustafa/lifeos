// The health card says what really stops Connect, each with its way on: a
// guest signs in, a person without the health consent goes to the consent
// screen. The sentence about the phone's settings is only for a refusal of
// the system. The real notifier and consent records run; only the platform
// is a fake. All data is invented.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/widgets/health_connect_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../helpers/consent_fixtures.dart';

class _Platform extends HealthPlatformServiceStub {
  bool available = true;
  HealthPermissionStatus answer = HealthPermissionStatus.denied;
  int asked = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> requestPermissions(
    List<HealthDataType> types,
  ) async {
    asked++;
    return {for (final t in types) t: answer};
  }

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> checkPermissions(
    List<HealthDataType> types,
  ) async => {for (final t in types) t: answer};
}

final _en = lookupAppLocalizations(const Locale('en'));

void main() {
  late Directory root;
  late _Platform platform;
  setUp(() async {
    platform = _Platform();
    root = Directory.systemTemp.createTempSync('health_card_blocked_');
    await HiveService.initForTesting(
      root.path,
      cipher: HiveAesCipher(List.generate(32, (i) => i)),
    );
  });
  tearDown(() async {
    await Hive.close();
    root.deleteSync(recursive: true);
  });

  Future<ProviderContainer> tapConnect(
    WidgetTester t, {
    required String? account,
    Set<ConsentPurpose> granted = const {},
  }) async {
    final container = ProviderContainer(
      overrides: [
        healthPlatformServiceProvider.overrideWithValue(platform),
        ...consentOverrides(accountId: account, granted: granted),
      ],
    );
    addTearDown(container.dispose);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: HealthConnectCard()),
        ),
        for (final p in ['/auth', '/settings/privacy/consent'])
          GoRoute(path: p, builder: (_, s) => Text('page ${s.uri}')),
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text(_en.healthConnectCta));
    await t.pumpAndSettle();
    return container;
  }

  testWidgets('a guest reads that health needs an account, not the phone\'s '
      'settings, and gets to the sign-in', (t) async {
    await tapConnect(t, account: null);
    expect(find.text(_en.healthConnectDenied), findsNothing);
    expect(find.text(_en.healthNeedsSignIn), findsOneWidget);
    expect(platform.asked, 0);
    await t.tap(find.text(_en.authSignIn));
    await t.pumpAndSettle();
    expect(find.text('page /auth'), findsOneWidget);
  });

  testWidgets('signed in without the health consent: reads that, gets to the '
      'consent screen; once given there, Connect asks the system', (t) async {
    final c = await tapConnect(t, account: 'fixture-user');
    expect(find.text(_en.healthConnectDenied), findsNothing);
    expect(
      find.text(_en.healthNeedsPermission(_en.healthSourceAndroid)),
      findsOneWidget,
    );
    expect(platform.asked, 0);
    await t.tap(find.text(_en.consentCardOpen));
    await t.pumpAndSettle();
    expect(
      find.text('page /settings/privacy/consent?missing=health'),
      findsOneWidget,
    );

    c
        .read(consentSnapshotProvider.notifier)
        .replace(consentFixture(granted: {ConsentPurpose.health}));
    GoRouter.of(t.element(find.textContaining('page /'))).pop();
    await t.pumpAndSettle();
    expect(
      find.text(_en.healthNeedsPermission(_en.healthSourceAndroid)),
      findsNothing,
    );
    await t.tap(find.text(_en.healthConnectCta));
    await t.pumpAndSettle();
    expect(platform.asked, 1);
  });

  testWidgets('refused by the system: the settings sentence, and only that', (
    t,
  ) async {
    await tapConnect(
      t,
      account: 'fixture-user',
      granted: {ConsentPurpose.health},
    );
    expect(platform.asked, 1);
    expect(find.text(_en.healthConnectDenied), findsOneWidget);
    expect(find.text(_en.authSignIn), findsNothing);
    expect(find.text(_en.consentCardOpen), findsNothing);
  });

  testWidgets('the health source did not answer: no refusal is claimed', (
    t,
  ) async {
    platform.available = false;
    await tapConnect(
      t,
      account: 'fixture-user',
      granted: {ConsentPurpose.health},
    );
    expect(platform.asked, 0);
    expect(find.text(_en.healthConnectDenied), findsNothing);
    expect(find.text(_en.srcStateError), findsOneWidget);
  });
  testWidgets('a guest who gave the health consent for typed values: Connect '
      'still leads to the sign-in', (t) async {
    await tapConnect(t, account: null, granted: {ConsentPurpose.health});
    expect(platform.asked, 0);
    expect(find.text(_en.healthNeedsSignIn), findsOneWidget);
  });
}
