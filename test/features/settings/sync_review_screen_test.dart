// L2-132: what a person sees of two versions of one record and of rows this
// device did not take in. Invented account and records, one server in memory.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/settings/settings_screen.dart';
import 'package:lifeos/features/settings/sync_review_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';

import '../../helpers/provider_credential_test_fakes.dart';
import '../../support/sync_devices_fixture.dart';

const _t = '10000000-0000-4000-8000-000000000001';
const _u = '10000000-0000-4000-8000-000000000002';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final en = AppLocalizationsEn();
  late SyncDevicesFixture f;

  Future<void> pump(
    WidgetTester tester,
    String start, {
    Locale locale = const Locale('en'),
    double scale = 1,
    Size size = const Size(900, 6000),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          aiAvailableProvider.overrideWith((ref) async => false),
          providerCredentialServiceProvider.overrideWithValue(
            CredentialFixture.onlineAccepted().service,
          ),
        ],
        child: MaterialApp.router(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          routerConfig: GoRouter(
            initialLocation: start,
            routes: [
              GoRoute(path: '/', builder: (_, _) => const SettingsScreen()),
              GoRoute(
                path: kSyncReviewPath,
                builder: (_, _) => const SyncReviewScreen(),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// This device wrote "Mine", another one later "Theirs".
  Future<void> twoVersions() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    Json tracker(int at, String device, String title) =>
        syncTracker(_t, at: at, device: device, title: title);
    await HiveService.writeTracker(_t, tracker(now - 60000, 'phone-a', 'Old'));
    await SyncService.syncNow();
    final edited = DateTime.now().millisecondsSinceEpoch + 1;
    await HiveService.writeTracker(_t, tracker(edited, 'phone-a', 'Mine'));
    f.server.put(
      await SyncDevicesFixture.seal(
        'tracker',
        tracker(edited + 60000, 'phone-b', 'Theirs'),
        author: 'phone-b',
      ),
    );
    await SyncService.syncNow();
  }

  Future<void> begin(WidgetTester tester) => tester.runAsync(() async {
    f = SyncDevicesFixture();
    await f.start('phone-a');
  });
  Future<void> end(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => f.stop());
  }

  testWidgets('without anything to look at the settings show no row', (
    tester,
  ) async {
    await begin(tester);
    await pump(tester, '/');
    expect(find.text(en.settingsRowSyncNowTitle), findsOneWidget);
    expect(find.text(en.syncReviewTitle), findsNothing);
    await end(tester);
  });

  testWidgets('both versions stand there, the one that counts first; seen, it '
      'leaves the page and the settings', (tester) async {
    await begin(tester);
    await tester.runAsync(twoVersions);
    await pump(tester, '/');
    expect(find.text(en.syncReviewRowSub(1)), findsOneWidget);
    await tester.tap(find.text(en.syncReviewTitle));
    await tester.pumpAndSettle();

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top(en.syncReviewCounts), lessThan(top('Theirs')));
    expect(top('Theirs'), lessThan(top(en.syncReviewOther)));
    expect(top(en.syncReviewOther), lessThan(top('Mine')));
    expect(find.textContaining(en.syncReviewOtherDevice), findsOneWidget);
    expect(find.textContaining(en.syncReviewThisDevice), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.text(en.syncReviewSeen));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(find.text('Mine'), findsNothing);
    expect(find.text(en.syncReviewEmpty), findsOneWidget);
    expect(HiveService.readTracker(_t)!['title'], 'Theirs');

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(en.syncReviewTitle), findsNothing);
    await end(tester);
  });

  testWidgets('a row of a newer app asks for an update, not for a fault', (
    tester,
  ) async {
    await begin(tester);
    await tester.runAsync(() async {
      f.server.put(
        await SyncDevicesFixture.seal(
          'tracker',
          syncTracker(
            _u,
            at: DateTime.now().millisecondsSinceEpoch,
            device: 'phone-b',
          ),
          author: 'phone-b',
          format: 99,
        ),
      );
      await SyncService.syncNow();
    });
    await pump(tester, '/');
    await tester.tap(find.text(en.syncReviewTitle));
    await tester.pumpAndSettle();
    expect(find.text(en.syncRefusedUpdateApp(1)), findsOneWidget);
    expect(find.text(en.syncRefusedTryAgain(1)), findsNothing);
    await end(tester);
  });

  testWidgets('a full account: the row says where new records stay and the '
      'answer to a sync says what makes room', (tester) async {
    await begin(tester);
    await tester.runAsync(() async {
      f.server.maxRecords = 0;
      final at = DateTime.now().millisecondsSinceEpoch;
      await HiveService.writeTracker(
        _t,
        syncTracker(_t, at: at, device: 'phone-a'),
      );
      await SyncService.syncNow();
    });
    await pump(tester, '/');
    expect(find.text(en.settingsSyncQuotaRowSub), findsOneWidget);
    expect(HiveService.readTracker(_t), isNotNull);
    await end(tester);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits a small phone with large text ($locale)', (tester) async {
      await begin(tester);
      await tester.runAsync(twoVersions);
      await pump(
        tester,
        kSyncReviewPath,
        locale: locale,
        scale: 2,
        size: const Size(320, 640),
      );
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.byType(FilledButton),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
      await end(tester);
    });
  }

  test('a version is shown as the person wrote it', () {
    expect(
      syncVersionText({
        'id': _t,
        'valueNum': 1500.5,
        'note': 'After lunch',
        'meta': {
          'tags': ['calm', 'home'],
        },
        'deviceId': 'phone-b',
      }, 'de'),
      '1.500,5\nAfter lunch\ncalm, home',
    );
    expect(syncVersionText({'id': _t, 'note': ' '}, 'en'), '');
  });
}
