// L2-153 — Connect on Android always leads to the platform's sheet or says
// why it cannot, each reason with its own words and its own way on: nobody
// signed in, the app's own permission missing, no Health Connect on the
// phone, one that needs an update, a sheet that did not open, a refusal.
// The real binding, port, adapter and screen run; only the platform's
// channel answers from the test. All data is invented.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health/health.dart';
import 'package:lifeos/app/di/health_read_port_binding.dart';
import 'package:lifeos/app/di/health_source_connect_binding.dart';
import 'package:lifeos/application/sources/health_source_connect.dart';
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/sources/health_connect_adapter.dart';
import 'package:lifeos/data/sources/health_read_port.dart';
import 'package:lifeos/data/sources/healthkit_adapter.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/widgets/health_connect_card.dart';
import 'package:lifeos/features/sources/health_source_connect_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import 'story_binding_harness.dart';

const _channel = MethodChannel('flutter_health');

/// The package's own class over its own channel; only the device's name is
/// not looked up.
class _Health extends Health {
  @override
  Future<void> configure() async {}
}

class _NoKeys implements SourceRowKeys {
  @override
  Future<List<int>> keyFor(String ownerRef) async =>
      throw StateError('no key needed by a health read');
}

/// The status rows in memory: the real store's queue would carry a write
/// begun in one widget test into the next.
class _Rows implements SourceStatusStore {
  final kept = <(String, SourceId), SourceStatus>{};

  @override
  Future<SourceStatus?> get(String o, SourceId id) async => kept[(o, id)];

  @override
  Future<void> put(String o, SourceStatus s) async => kept[(o, s.sourceId)] = s;

  @override
  Future<void> forget(String o, SourceId id) async => kept.remove((o, id));

  @override
  Future<SourceStatus> update(
    String o,
    SourceId id,
    SourceStatus Function(SourceStatus? current) change,
  ) async => kept[(o, id)] = change(kept[(o, id)]);

  @override
  Future<SourceStatus?> updateIf(
    String o,
    SourceId id,
    SourceStatus? Function(SourceStatus? current) change,
  ) async {
    final next = change(kept[(o, id)]);
    if (next != null) kept[(o, id)] = next;
    return next;
  }
}

class _Consents extends ConsentSnapshotNotifier {
  @override
  ConsentSnapshot build() => ConsentSnapshot(const []);
}

final _en = lookupAppLocalizations(const Locale('en'));
final _name = _en.healthSourceAndroid;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();

  /// The methods the platform was asked for, in order.
  final calls = <String>[];

  final rows = _Rows();

  /// The platform's answers.
  late int storeStatus;
  late bool allowed;
  late bool sheetBreaks;
  var settingsOpened = 0;

  setUp(() async {
    await h.setUp();
    calls.clear();
    rows.kept.clear();
    storeStatus = HealthConnectSdkStatus.sdkAvailable.nativeValue;
    allowed = false;
    sheetBreaks = false;
    settingsOpened = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          calls.add(call.method);
          switch (call.method) {
            case 'getHealthConnectSdkStatus':
              return storeStatus;
            case 'hasPermissions':
              return allowed;
            case 'requestAuthorization':
              if (sheetBreaks) throw PlatformException(code: 'no_activity');
              return allowed;
          }
          return null;
        });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
    HealthReadPorts.current = null;
    await h.tearDown();
  });

  void bindScreenWay() => bindHealthSourceConnect(
    h.db,
    sources: Sources.forTest([
      HealthSourceAdapter(
        sourceId: 'healthkit',
        platform: HealthPlatform.appleHealth,
        release: KindRelease.on,
        now: () => h.now,
      ),
      healthConnectAdapter(release: KindRelease.on, now: () => h.now),
    ]),
    kinds: StoryKinds.forTest([MeasureKind()]),
    keys: _NoKeys(),
    status: rows,
    clock: () => h.now,
  );

  /// The start's own binding on Android, for [account] (null = a guest)
  /// without any consent.
  void bindReal({
    required String? account,
    HealthPlatform platform = HealthPlatform.healthConnect,
  }) {
    ScopeService.setCurrentUserId(account);
    final c = ProviderContainer(
      overrides: [
        consentSnapshotProvider.overrideWith(_Consents.new),
        consentAccountIdProvider.overrideWithValue(account),
      ],
    );
    addTearDown(c.dispose);
    startHealthReadPort(c.read, on: true, platform: platform);
    bindScreenWay();
  }

  /// The real port with the person's consent given.
  HealthReadPort consentedPort([
    HealthPlatform platform = HealthPlatform.healthConnect,
  ]) => PackageHealthReadPort(
    platform: platform,
    consented: (_) => true,
    health: _Health(),
  );

  void bindConsented() {
    HealthReadPorts.current = consentedPort();
    bindScreenWay();
  }

  late GoRouter router;
  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 12; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(WidgetTester t) async {
    router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => HealthSourceConnectScreen(
            connector: HealthSourceConnects.current!,
            sourceId: kHealthConnectSourceId,
            openSettings: () async {
              settingsOpened++;
              return true;
            },
          ),
        ),
        for (final p in ['/auth', '/settings/privacy/consent'])
          GoRoute(path: p, builder: (_, s) => Text('page ${s.uri}')),
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      MaterialApp.router(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await settle(t);
  }

  Finder key(String k) => find.byKey(ValueKey(k));
  Future<void> tap(WidgetTester t, String k) async {
    await t.ensureVisible(key(k));
    await t.tap(key(k));
    await settle(t);
  }

  /// "Could not read" is only for a read that broke.
  void neverCouldNotRead() =>
      expect(find.text(_en.srcStateError), findsNothing);

  testWidgets('a guest: sign in first, with the way there; Health Connect is '
      'not called and nothing is stored', (t) async {
    bindReal(account: null);
    await open(t);
    neverCouldNotRead();
    expect(find.text(_en.healthNeedsSignIn), findsOneWidget);
    expect(key('health-connect-go'), findsNothing);
    expect(calls, isEmpty);
    final way = HealthSourceConnects.current!;
    final r = (await t.runAsync(() => way.connect(kHealthConnectSourceId)))!;
    expect(r.batch.status.errorCode, 'blocked_signIn');
    expect(
      await t.runAsync(() => way.status(kHealthConnectSourceId)),
      isNull,
      reason: 'a tap that asked nothing connects nothing',
    );
    await tap(t, 'health-sign-in');
    expect(find.text('page /auth'), findsOneWidget);
  });

  testWidgets('an account without the app\'s own permission: allow it first, '
      'with the way there', (t) async {
    bindReal(account: 'user-a');
    await open(t);
    neverCouldNotRead();
    expect(find.text(_en.healthNeedsPermission(_name)), findsOneWidget);
    expect(calls, isEmpty);
    await tap(t, 'health-open-permissions');
    expect(
      find.text('page /settings/privacy/consent?missing=health'),
      findsOneWidget,
    );
    // Allowed there: back on the screen the choice is open.
    HealthReadPorts.current = consentedPort();
    router.pop();
    await settle(t);
    expect(key('health-connect-go'), findsOneWidget);
  });

  testWidgets('opened from the card inside the app\'s frame: the permission '
      'page lies on top, and back leads here', (t) async {
    bindReal(account: 'user-a');
    final frame = GoRouter(
      routes: [
        ShellRoute(
          builder: (_, _, child) => Scaffold(body: child),
          routes: [
            GoRoute(
              path: '/',
              builder: (c, _) => TextButton(
                onPressed: () => Navigator.of(c).push(
                  MaterialPageRoute<void>(
                    builder: (_) => HealthSourceConnectScreen(
                      connector: HealthSourceConnects.current!,
                      sourceId: kHealthConnectSourceId,
                    ),
                  ),
                ),
                child: const Text('card'),
              ),
            ),
            GoRoute(
              path: '/settings/privacy/consent',
              builder: (_, _) => const Text('permissions'),
            ),
          ],
        ),
      ],
    );
    addTearDown(frame.dispose);
    await t.pumpWidget(
      MaterialApp.router(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: frame,
      ),
    );
    await settle(t);
    await t.tap(find.text('card'));
    await settle(t);
    await tap(t, 'health-open-permissions');
    expect(find.text('permissions').hitTestable(), findsOneWidget);
    HealthReadPorts.current = consentedPort();
    frame.pop();
    await settle(t);
    expect(key('health-connect-go').hitTestable(), findsOneWidget);
  });

  testWidgets('permission given: the sheet is asked for, once, by the '
      'person\'s tap', (t) async {
    bindConsented();
    await open(t);
    expect(calls, isNot(contains('requestAuthorization')));
    await tap(t, 'health-connect-go');
    expect(calls.where((c) => c == 'requestAuthorization'), hasLength(1));
  });

  testWidgets('refused in the sheet: said as a refusal, with the way to the '
      'settings', (t) async {
    bindConsented();
    await open(t);
    await tap(t, 'health-connect-go');
    neverCouldNotRead();
    expect(find.text(_en.healthConnectDenied), findsOneWidget);
    await tap(t, 'health-open-settings');
    expect(settingsOpened, 1);
  });

  testWidgets('the sheet did not open: said so, no refusal, and a retry asks '
      'again', (t) async {
    bindConsented();
    sheetBreaks = true;
    await open(t);
    await tap(t, 'health-connect-go');
    neverCouldNotRead();
    expect(find.text(_en.healthSheetFailed(_name)), findsOneWidget);
    expect(find.text(_en.healthConnectDenied), findsNothing);
    await tap(t, 'health-retry');
    expect(calls.where((c) => c == 'requestAuthorization'), hasLength(2));
  });

  testWidgets('no Health Connect on this phone: said so, nothing to tap', (
    t,
  ) async {
    storeStatus = HealthConnectSdkStatus.sdkUnavailable.nativeValue;
    bindConsented();
    await open(t);
    neverCouldNotRead();
    expect(find.text(_en.healthStoreNotHere(_name)), findsOneWidget);
    expect(key('health-connect-go'), findsNothing);
    expect(calls, isNot(contains('requestAuthorization')));
  });

  testWidgets('not installed or old: the way to the store, and a retry goes '
      'on once it is there', (t) async {
    storeStatus =
        HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired.nativeValue;
    bindConsented();
    await open(t);
    neverCouldNotRead();
    expect(find.text(_en.healthStoreNeedsUpdate(_name)), findsOneWidget);
    await tap(t, 'health-get-store');
    expect(calls, contains('installHealthConnect'));
    storeStatus = HealthConnectSdkStatus.sdkAvailable.nativeValue;
    await tap(t, 'health-blocked-retry');
    expect(key('health-connect-go'), findsOneWidget);
  });

  for (final (platform, words, target) in [
    (HealthPlatform.appleHealth, _en.healthSourceApple, TargetPlatform.iOS),
    (
      HealthPlatform.healthConnect,
      _en.healthSourceAndroid,
      TargetPlatform.android,
    ),
  ]) {
    testWidgets('$words, from the card of Discover: a guest and an account '
        'without permission read why, and with it the sheet is asked for', (
      t,
    ) async {
      debugDefaultTargetPlatformOverride = target;
      try {
        Future<void> fromCard() async {
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(
            ProviderScope(
              overrides: [
                healthPlatformServiceProvider.overrideWithValue(
                  HealthPlatformServiceStub(),
                ),
              ],
              child: const MaterialApp(
                locale: Locale('en'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: Scaffold(
                  body: HealthConnectCard(compact: true, sourceStrip: true),
                ),
              ),
            ),
          );
          await settle(t);
          await t.tap(find.text(_en.healthConnectCta));
          await settle(t);
        }

        bindReal(account: null, platform: platform);
        await fromCard();
        expect(find.text(_en.healthNeedsSignIn), findsOneWidget);
        neverCouldNotRead();

        bindReal(account: 'user-a', platform: platform);
        await fromCard();
        expect(find.text(_en.healthNeedsPermission(words)), findsOneWidget);
        neverCouldNotRead();
        expect(calls, isNot(contains('requestAuthorization')));

        HealthReadPorts.current = consentedPort(platform);
        bindScreenWay();
        await fromCard();
        await tap(t, 'health-connect-go');
        expect(calls.where((c) => c == 'requestAuthorization'), hasLength(1));
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }
}
