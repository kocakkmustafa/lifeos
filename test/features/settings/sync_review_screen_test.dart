// L2-132: what a person sees of two versions of one record and of rows this
// device did not take in. Invented account and records, one server in memory.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/domain/write_gate/record_rules.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/models/conflict_audit.dart';
import 'package:lifeos/features/settings/settings_screen.dart';
import 'package:lifeos/features/settings/sync_review_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_de.dart';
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
      'stays within reach until it goes', (tester) async {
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
    expect(find.text(en.syncReviewEmpty), findsOneWidget);
    expect(find.text(en.syncReviewSeen), findsNothing);
    expect(top(en.syncReviewSeenBefore), lessThan(top('Mine')));
    expect(HiveService.readTracker(_t)!['title'], 'Theirs');

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(en.syncReviewRowSub(0)), findsOneWidget);
    await end(tester);
  });

  testWidgets('a deleted record that counts reads as deleted, beside what was '
      'written', (tester) async {
    await begin(tester);
    await tester.runAsync(
      () => HiveService.appendConflictAudit(
        ConflictAudit(
          entityType: 'record',
          entityId: _t,
          detectedAtIso: '2026-09-13T10:00:00.000',
          localUpdatedAtIso: '2026-09-13T09:00:00.000',
          remoteUpdatedAtIso: '2026-09-13T09:30:00.000',
          strategyUsed: 'record_rules',
          fieldDiffs: const [],
          chosenSide: 'remote',
          localSnapshot: const {
            'form': 'finance_goal',
            'localDay': '2026-09-13',
            'payload': {'name': 'boat', 'currentAmount': 50, 'currency': 'TRY'},
          },
          remoteSnapshot: const {
            'form': 'finance_goal',
            'deletedAtEpochMs': 1789288200000,
          },
          needsReview: true,
        ).toMap(),
      ),
    );
    await pump(tester, kSyncReviewPath);
    expect(find.text(en.syncReviewDeleted), findsOneWidget);
    expect(find.textContaining('boat'), findsOneWidget);
    await end(tester);
  });

  testWidgets('another account signs in while the page is open: its texts '
      'are gone at once', (tester) async {
    await begin(tester);
    await tester.runAsync(twoVersions);
    await pump(tester, kSyncReviewPath);
    expect(find.text('Mine'), findsOneWidget);
    ScopeService.setCurrentUserId('another');
    await tester.pumpAndSettle();
    expect(find.text('Mine'), findsNothing);
    expect(find.text('Theirs'), findsNothing);
    ScopeService.setCurrentUserId(SyncDevicesFixture.account);
    await tester.pumpAndSettle();
    expect(find.text('Mine'), findsOneWidget);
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
    expect(find.text(en.syncReviewTitle), findsNothing);
    await tester.tap(find.text(en.syncRefusedUpdateApp(1)));
    await tester.pumpAndSettle();
    expect(find.text(en.syncRefusedUpdateApp(1)), findsOneWidget);
    expect(find.text(en.syncReviewEmpty), findsNothing);
    expect(find.text(en.syncReviewIntro), findsNothing);
    expect(find.text(en.syncRefusedTryAgain(1)), findsNothing);
    await end(tester);
  });

  testWidgets('a full account: the row says where new records stay', (
    tester,
  ) async {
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
        'unit': 'ml',
        'note': 'After lunch',
        'meta': {
          'tags': ['calm', 'home'],
        },
        'deviceId': 'phone-b',
      }, AppLocalizationsDe()),
      '1.500,5 ml\nAfter lunch\ncalm, home',
    );
    expect(syncVersionText({'id': _t, 'note': ' '}, en), '');
  });

  test('two versions that differ only in yes and no, or in the day, do not '
      'look the same', () {
    final day = DateTime(2026, 5, 4, 9).millisecondsSinceEpoch;
    String text(Json version) => syncVersionText(version, en);
    expect(text({'valueBool': true}), en.rutinStringsRoutineYes);
    expect(text({'valueBool': false}), en.brainCycleOptInNo);
    expect(text({'entryDateEpochMs': day}), 'May 4, 2026');
  });

  test('a difference that is not listed is said', () {
    bool said(String field, [Object? local, Object? remote]) =>
        syncVersionsDifferUnseen({
          'fieldDiffs': [
            {'field': field, 'local': local, 'remote': remote},
          ],
        });
    expect(said('iconName'), isTrue);
    expect(said('cadence'), isTrue);
    expect(said('note'), isFalse);
    expect(
      said(
        'meta',
        {
          'tags': ['a'],
        },
        {
          'tags': ['b'],
        },
      ),
      isFalse,
    );
    expect(said('meta', {'mood': 1}, {'mood': 2}), isTrue);
  });

  test(
    'a kept version of a sealed record shows its day and what was written',
    () {
      final en = lookupAppLocalizations(const Locale('en'));
      final text = syncVersionText({
        'form': 'finance_entry',
        'localDay': '2026-09-13',
        'payload': {'amount': 1200.5, 'currency': 'TRY', 'note': 'coffee'},
      }, en);
      expect(text, 'Sep 13, 2026\ncoffee\nAmount: 1,200.5 TRY');
      expect(
        syncVersionText({
          'form': 'journal_entry',
          'localDay': '2026-09-13',
          'payload': {'content': 'a quiet day'},
        }, en),
        'Sep 13, 2026\na quiet day',
      );
    },
  );

  group('two versions of every record kind read differently', () {
    final en = lookupAppLocalizations(const Locale('en'));
    Json record(String form, Json payload) => {
      'form': form,
      'localDay': '2026-09-13',
      'payload': payload,
    };
    Object value(String field, int side) => switch (field) {
      'currency' => ['TRY', 'USD'][side],
      'unit' => ['ml', 'l'][side],
      'direction' || 'txType' => ['income', 'expense'][side],
      'sets' => [
        {'reps': 8 + side, 'weight': 60},
      ],
      'workoutCompleted' || 'stretchCompleted' => side == 0,
      'title' || 'name' => ['one', 'two'][side],
      'timestamp' => 1789288200000 + side * 86400000,
      _ => 10 + side * 89,
    };
    for (final form in kRecordSyncForms) {
      // A form without a field list differs in whatever was written.
      final fields = [
        ...form.fields.where((f) => f != 'localDay'),
        if (form.fields.isEmpty) ...['title', 'date'],
      ];
      test(form.form, () {
        for (final field in fields) {
          // An amount beside the field, unless it is the same money.
          final more = field == 'amountMinor' ? null : 5;
          final a = record(form.form, {
            'amount': ?more,
            'currency': 'TRY',
            field: value(field, 0),
          });
          final b = record(form.form, {
            'amount': ?more,
            'currency': 'TRY',
            field: value(field, 1),
          });
          expect(
            syncVersionText(a, en, other: b),
            isNot(syncVersionText(b, en, other: a)),
            reason: field,
          );
        }
      });
    }
  });
}
