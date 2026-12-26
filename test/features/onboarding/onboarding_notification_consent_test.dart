import 'dart:async';
import 'dart:io';

import 'package:awesome_notifications/awesome_notifications_platform_interface.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/onboarding/domain/onboarding_v2_seeder.dart';
import 'package:lifeos/features/onboarding/onboarding_v2_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/tap_when_ready.dart';

/// Refusing takes the notice away; planning again only the old plan.
bool _cancels(MethodCall call) =>
    const {'cancelNotification', 'cancelSchedule'}.contains(call.method);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('awesome_notifications');
  final originalOS = AwesomeNotificationsPlatform.operatingSystem;
  late Directory fixture;
  late AppDatabase db;
  late ProviderContainer container;
  late GoRouter router;
  final calls = <MethodCall>[];
  var allowed = false;
  var grantRequest = false;
  var denyReadback = false;
  var createResult = true;
  // What the system holds; [plansSilently]: planned, but answered false.
  final planned = <Object?, Object?>{};
  var plansSilently = false;
  String? failMethod;
  Completer<void>? permissionGate;
  Completer<void>? cancelGate;

  AppDatabase open() => AppDatabase.forTesting(
    NativeDatabase(File('${fixture.path}/consent.sqlite')),
  );
  ProviderContainer createContainer() => ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      subscriptionProductsProvider.overrideWith((ref) async => const []),
    ],
  );
  List<int> scheduledIds() => calls
      .where((call) => call.method == 'createNewNotification')
      .map((call) => (call.arguments as Map)['content'] as Map?)
      .map((content) => content?['id'])
      .whereType<int>()
      .toList();
  // The notification id of a routine, as the service derives it.
  int noticeId(String routineId) => routineId.codeUnits.fold(
    0,
    (hash, code) => (hash * 31 + code) & 0x7FFFFFFF,
  );

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_notif_consent_');
    await Directory('${fixture.path}/hive').create();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await HiveService.initForTesting(
      '${fixture.path}/hive',
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 5 + 7) % 256)),
    );
    db = open();
    container = createContainer();
    router = GoRouter(
      initialLocation: '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (_, _) => const OnboardingV2Screen(),
        ),
        GoRoute(
          path: '/home',
          builder: (_, _) => const Scaffold(body: Text('fixture-home')),
        ),
      ],
    );
    allowed = false;
    grantRequest = false;
    denyReadback = false;
    createResult = true;
    planned.clear();
    plansSilently = false;
    failMethod = null;
    permissionGate = null;
    cancelGate = null;
    calls.clear();
    AwesomeNotificationsPlatform.operatingSystem = 'ios';
    AwesomeNotificationsPlatform.resetInstance();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          if (call.method == failMethod) {
            throw PlatformException(code: 'fixture');
          }
          if (call.method == 'isNotificationAllowed') return allowed;
          if (call.method == 'requestNotifications') {
            await permissionGate?.future;
            allowed = grantRequest && !denyReadback;
            return grantRequest ? <String>[] : <String>['Alert'];
          }
          if (call.method == 'getLocalTimeZoneIdentifier' ||
              call.method == 'getUtcTimeZoneIdentifier') {
            return 'UTC';
          }
          if (_cancels(call)) {
            await cancelGate?.future;
            planned.remove(call.arguments);
          }
          if (call.method == 'createNewNotification') {
            final model = call.arguments as Map;
            if (createResult || plansSilently) {
              planned[(model['content'] as Map)['id']] = model;
            }
            return createResult && !plansSilently;
          }
          if (call.method == 'listAllSchedules') {
            return planned.values.toList();
          }
          return true;
        });
  });

  tearDown(() async {
    router.dispose();
    container.dispose();
    await db.close();
    await Hive.close();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    AwesomeNotificationsPlatform.operatingSystem = originalOS;
    AwesomeNotificationsPlatform.resetInstance();
    await fixture.delete(recursive: true);
  });

  Future<void> settleIO(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tapWhenReady(tester, finder);
    await settleIO(tester);
  }

  Future<AppLocalizations> reachIntent(
    WidgetTester tester,
    String locale,
  ) async {
    tester.view.physicalSize = const Size(900, 1900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final l10n = lookupAppLocalizations(Locale(locale));
    await tester.runAsync(
      () => tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      ),
    );
    await settleIO(tester);
    await tap(tester, find.textContaining(l10n.onb2Disclaimer));
    await tap(tester, find.widgetWithText(FilledButton, l10n.onb2Start));
    return l10n;
  }

  Future<AppLocalizations> reachReminder(
    WidgetTester tester,
    String locale, {
    OnboardingIntent intent = OnboardingIntent.balance,
  }) async {
    final l10n = await reachIntent(tester, locale);
    await tap(tester, find.byKey(ValueKey('onb2-intent-${intent.name}')));
    await tap(tester, find.byKey(const ValueKey('onb2-next')));
    await tap(tester, find.widgetWithText(FilledButton, l10n.onb2Ready));
    await tap(
      tester,
      find.widgetWithText(TextButton, l10n.onb2DoLater),
    ); // zero cups; not the separate water task
    expect(find.text(l10n.onb2NotifTitle), findsOneWidget);
    return l10n;
  }

  for (final intent in OnboardingIntent.values) {
    test(
      '${intent.name} seed has no implicit reminder before consent',
      () async {
        final repo = RoutineRepository(db);
        final id = await OnboardingV2Seeder(
          repo,
          db,
        ).seedRoutine(intent: intent, localizedName: 'fixture routine');
        expect(
          (await repo.metadataFor(id)).containsKey('reminderTime'),
          isFalse,
        );
        expect(
          await OnboardingV2Seeder(
            repo,
            db,
          ).seedRoutine(intent: intent, localizedName: 'repeat seed'),
          id,
        );
        expect(
          (await repo.metadataFor(id)).containsKey('reminderTime'),
          isFalse,
        );
      },
    );
  }

  test('NoOp cannot report OS permission', () async {
    expect(await NoOpRoutineNotificationService(db).init(), isFalse);
    expect(calls, isEmpty);
  });

  test('boot probes permission without prompting, even when denied', () async {
    final service = AwesomeRoutineNotificationService(db);
    expect(await service.init(requestPermission: false), isFalse);
    allowed = true;
    expect(await service.init(requestPermission: false), isTrue);
    expect(calls.where((c) => c.method == 'requestNotifications'), isEmpty);
  });

  test(
    'request success is not accepted without actual permission readback',
    () async {
      grantRequest = true;
      denyReadback = true;
      expect(await AwesomeRoutineNotificationService(db).init(), isFalse);
      expect(
        calls.where((c) => c.method == 'requestNotifications'),
        hasLength(1),
      );
      expect(
        calls.where((c) => c.method == 'isNotificationAllowed'),
        hasLength(2),
      );
    },
  );

  for (final method in [
    'initialize',
    'isNotificationAllowed',
    'requestNotifications',
  ]) {
    test('$method platform failure denies permission', () async {
      failMethod = method;
      expect(await AwesomeRoutineNotificationService(db).init(), isFalse);
      expect(calls.any((c) => c.method == method), isTrue);
    });
  }

  for (final locale in ['en', 'tr']) {
    for (final decision in ['decline', 'os-denied', 'accept']) {
      testWidgets(
        '$locale $decision survives real SQLite reopen and boot rehydrate',
        (tester) async {
          allowed =
              decision == 'decline'; // OS permission does not imply app opt-in.
          grantRequest = decision == 'accept';
          final l10n = await reachReminder(tester, locale);
          try {
            final repo = RoutineRepository(db);
            final id = (await tester.runAsync(repo.listActive))!.single.id;
            // Existing/revisited seed from the old version must lose its time on an explicit refusal.
            await tester.runAsync(() async {
              final meta = await repo.metadataFor(id);
              await repo.update(
                id,
                metadata: {
                  ...meta,
                  'reminderTime': '22:30',
                  'preserve': 'unrelated',
                },
              );
            });
            await tap(
              tester,
              decision == 'decline'
                  ? find.widgetWithText(TextButton, l10n.onb2NotifDecline)
                  : find.widgetWithText(FilledButton, l10n.onb2NotifAccept),
            );
            expect(find.text(l10n.onb2PaywallTitle), findsOneWidget);
            expect(
              calls.where((c) => c.method == 'requestNotifications'),
              hasLength(decision == 'decline' ? 0 : 1),
            );
            expect(calls.where(_cancels), isNotEmpty);
            final metadata = (await tester.runAsync(
              () => repo.metadataFor(id),
            ))!;
            expect(metadata['preserve'], 'unrelated');
            expect(
              metadata['reminderTime'],
              decision == 'accept' ? '22:30' : isNull,
            );
            expect(
              scheduledIds().where((value) => value == noticeId(id)).isNotEmpty,
              decision == 'accept',
            );
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.runAsync(() async {
              final manual = await repo.createCustom(
                name: 'other routine',
                moduleType: 'life',
                frequency: 'daily',
                metadata: {'reminderTime': '09:00'},
              );
              container.dispose();
              await db.close();
              db = open();
              container = createContainer();
              final reopened = RoutineRepository(db);
              expect(await reopened.metadataFor(id), metadata);
              calls.clear();
              allowed =
                  true; // Later OS grant must not erase an app-level refusal.
              final service = AwesomeRoutineNotificationService(db);
              await service.init(requestPermission: false);
              await service.rehydrateAll();
              expect(
                calls.any((call) => call.method == 'requestNotifications'),
                isFalse,
              );
              expect(
                scheduledIds().contains(noticeId(id)),
                decision == 'accept',
              );
              expect(scheduledIds(), contains(noticeId(manual)));
            });
          } finally {
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump();
          }
        },
      );
    }

    for (final failure in ['ABORT', 'IGNORE']) {
      testWidgets('$locale SQLite $failure stays on choice and permits retry', (
        tester,
      ) async {
        try {
          final l10n = await reachReminder(tester, locale);
          final repo = RoutineRepository(db);
          final id = (await tester.runAsync(repo.listActive))!.single.id;
          await tester.runAsync(() async {
            await repo.update(
              id,
              metadata: {
                ...await repo.metadataFor(id),
                'reminderTime': '22:30',
              },
            );
            await db.customStatement(
              '''CREATE TRIGGER fixture_reminder_failure
              BEFORE UPDATE OF metadata_json ON routines
              BEGIN SELECT RAISE($failure${failure == 'ABORT' ? ", 'fixture'" : ''}); END''',
            );
          });
          await tap(
            tester,
            find.widgetWithText(TextButton, l10n.onb2NotifDecline),
          );
          expect(find.text(l10n.onb2NotifTitle).hitTestable(), findsOneWidget);
          expect(find.text(l10n.genericError), findsOneWidget);
          expect(
            (await tester.runAsync(
              () => repo.metadataFor(id),
            ))!['reminderTime'],
            '22:30',
          );
          expect(calls.where(_cancels), isEmpty);
          await tester.runAsync(
            () => db.customStatement('DROP TRIGGER fixture_reminder_failure'),
          );
          // The standard transient snackbar overlays the bottom CTA until
          // it times out; a user can retry once it has left the screen.
          await tester.pump(const Duration(seconds: 5));
          await settleIO(tester);
          await tap(
            tester,
            find.widgetWithText(TextButton, l10n.onb2NotifDecline),
          );
          expect(
            find.text(l10n.onb2PaywallTitle).hitTestable(),
            findsOneWidget,
          );
          expect(
            (await tester.runAsync(
              () => repo.metadataFor(id),
            ))!.containsKey('reminderTime'),
            isFalse,
          );
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
        }
      });
    }

    testWidgets('$locale a planned reminder answered false goes on', (
      tester,
    ) async {
      try {
        allowed = true;
        plansSilently = true;
        final l10n = await reachReminder(tester, locale);
        final repo = RoutineRepository(db);
        final id = (await tester.runAsync(repo.listActive))!.single.id;
        await tap(
          tester,
          find.widgetWithText(FilledButton, l10n.onb2NotifAccept),
        );
        expect(find.text(l10n.genericError), findsNothing);
        expect(find.text(l10n.onb2PaywallTitle).hitTestable(), findsOneWidget);
        expect(planned.keys, [noticeId(id)]);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('$locale a refusal after a failed step removes the plan', (
      tester,
    ) async {
      try {
        allowed = true;
        plansSilently = true;
        failMethod = 'listAllSchedules';
        final l10n = await reachReminder(tester, locale);
        final repo = RoutineRepository(db);
        final id = (await tester.runAsync(repo.listActive))!.single.id;
        await tap(
          tester,
          find.widgetWithText(FilledButton, l10n.onb2NotifAccept),
        );
        expect(find.text(l10n.genericError), findsOneWidget);
        expect(planned.keys, [noticeId(id)]);
        await tester.pump(const Duration(seconds: 5));
        await settleIO(tester);
        await tap(
          tester,
          find.widgetWithText(TextButton, l10n.onb2NotifDecline),
        );
        expect(find.text(l10n.onb2PaywallTitle).hitTestable(), findsOneWidget);
        expect(planned, isEmpty);
        expect(
          (await tester.runAsync(() => repo.metadataFor(id)))!['reminderTime'],
          isNull,
        );
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    for (final failure in ['cancel', 'create-throws', 'create-false']) {
      testWidgets(
        '$locale $failure stays on reminder and retries platform operation',
        (tester) async {
          try {
            allowed = true;
            final l10n = await reachReminder(tester, locale);
            final repo = RoutineRepository(db);
            final id = (await tester.runAsync(repo.listActive))!.single.id;
            await tester.runAsync(() async {
              await repo.update(
                id,
                metadata: {
                  ...await repo.metadataFor(id),
                  'reminderTime': '22:30',
                },
              );
            });
            final choice = failure == 'cancel'
                ? find.widgetWithText(TextButton, l10n.onb2NotifDecline)
                : find.widgetWithText(FilledButton, l10n.onb2NotifAccept);
            failMethod = switch (failure) {
              'cancel' => 'cancelNotification',
              'create-throws' => 'createNewNotification',
              _ => null,
            };
            createResult = failure != 'create-false';
            await tap(tester, choice);
            expect(
              find.text(l10n.onb2NotifTitle).hitTestable(),
              findsOneWidget,
            );
            expect(find.text(l10n.genericError), findsOneWidget);
            expect(
              (await tester.runAsync(
                () => repo.metadataFor(id),
              ))!['reminderTime'],
              failure == 'cancel' ? isNull : '22:30',
            );
            failMethod = null;
            createResult = true;
            await tester.pump(const Duration(seconds: 5));
            await settleIO(tester);
            await tap(tester, choice);
            expect(
              find.text(l10n.onb2PaywallTitle).hitTestable(),
              findsOneWidget,
            );
          } finally {
            await tester.pumpWidget(const SizedBox.shrink());
          }
        },
      );
    }

    testWidgets('$locale accept, back, refuse and explicitly accept again', (
      tester,
    ) async {
      try {
        grantRequest = true;
        final l10n = await reachReminder(
          tester,
          locale,
          intent: OnboardingIntent.energy,
        );
        final repo = RoutineRepository(db);
        final id = (await tester.runAsync(repo.listActive))!.single.id;
        for (final accept in [true, false, true]) {
          await tap(
            tester,
            accept
                ? find.widgetWithText(FilledButton, l10n.onb2NotifAccept)
                : find.widgetWithText(TextButton, l10n.onb2NotifDecline),
          );
          expect(
            find.text(l10n.onb2PaywallTitle).hitTestable(),
            findsOneWidget,
          );
          expect(
            (await tester.runAsync(
              () => repo.metadataFor(id),
            ))!['reminderTime'],
            accept ? '07:30' : isNull,
          );
          await tap(tester, find.byIcon(Icons.arrow_back));
        }
        expect(
          calls.where((c) => c.method == 'requestNotifications'),
          hasLength(1),
        );
        expect(
          scheduledIds().where((value) => value == noticeId(id)),
          hasLength(2),
        );
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('$locale early skip creates no implicit reminder', (
      tester,
    ) async {
      try {
        allowed = true;
        final l10n = await reachIntent(tester, locale);
        await tap(tester, find.widgetWithText(TextButton, l10n.onb2SkipForNow));
        expect(find.text('fixture-home'), findsOneWidget);
        final repo = RoutineRepository(db);
        final id = (await tester.runAsync(repo.listActive))!.single.id;
        expect(
          (await tester.runAsync(
            () => repo.metadataFor(id),
          ))!.containsKey('reminderTime'),
          isFalse,
        );
        await tester.runAsync(
          () => AwesomeRoutineNotificationService(db).rehydrateAll(),
        );
        expect(scheduledIds(), isNot(contains(noticeId(id))));
        expect(calls.where((c) => c.method == 'requestNotifications'), isEmpty);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    for (final revoke in ['dispose', 'wipe']) {
      testWidgets(
        '$locale pending permission is single-flight and $revoke revokes it',
        (tester) async {
          try {
            grantRequest = true;
            permissionGate = Completer<void>();
            final l10n = await reachReminder(tester, locale);
            final repo = RoutineRepository(db);
            final id = (await tester.runAsync(repo.listActive))!.single.id;
            final accept = find
                .widgetWithText(FilledButton, l10n.onb2NotifAccept)
                .hitTestable();
            final staleCallback = tester
                .widget<FilledButton>(accept)
                .onPressed!;
            await tap(tester, accept);
            await tester.runAsync(() async {
              staleCallback();
            });
            await settleIO(tester);
            expect(tester.widget<FilledButton>(accept).onPressed, isNull);
            expect(
              tester
                  .widget<TextButton>(
                    find
                        .widgetWithText(TextButton, l10n.onb2NotifDecline)
                        .hitTestable(),
                  )
                  .onPressed,
              isNull,
            );
            await tap(tester, find.byIcon(Icons.arrow_back));
            expect(
              find.text(l10n.onb2NotifTitle).hitTestable(),
              findsOneWidget,
            );
            expect(
              calls.where((c) => c.method == 'requestNotifications'),
              hasLength(1),
            );
            if (revoke == 'dispose') {
              await tester.pumpWidget(const SizedBox.shrink());
            } else {
              // Erasure must not wait on the user-controlled permission prompt.
              await tester.runAsync(
                () => BackupLifecycle.wipe(() async {
                  await db.delete(db.routines).go();
                }),
              );
            }
            permissionGate!.complete();
            await settleIO(tester);
            expect(scheduledIds(), isEmpty);
            expect(
              (await tester.runAsync(
                () => repo.metadataFor(id),
              ))!.containsKey('reminderTime'),
              isFalse,
            );
            expect(tester.takeException(), isNull);
          } finally {
            if (!permissionGate!.isCompleted) permissionGate!.complete();
            await tester.pumpWidget(const SizedBox.shrink());
            await settleIO(tester);
          }
        },
      );
    }
  }

  testWidgets(
    'an in-flight schedule drains before wipe cancels notifications',
    (tester) async {
      Future<void>? wiping;
      try {
        allowed = true;
        cancelGate = Completer<void>();
        final l10n = await reachReminder(tester, 'en');
        await tap(
          tester,
          find.widgetWithText(FilledButton, l10n.onb2NotifAccept),
        );
        expect(calls.where(_cancels), hasLength(1));
        var wiped = false;
        await tester.runAsync(() async {
          wiping = BackupLifecycle.wipe(() async {
            await AwesomeRoutineNotificationService(db).cancelAll();
            await db.delete(db.routines).go();
            wiped = true;
          });
        });
        await settleIO(tester);
        expect(wiped, isFalse);
        cancelGate!.complete();
        // The schedule goes on in the test's own zone, which needs frames.
        await settleIO(tester);
        await tester.runAsync(() => wiping!);
        await settleIO(tester);
        expect(wiped, isTrue);
        final methods = calls.map((c) => c.method).toList();
        expect(
          methods.lastIndexOf('cancelAllNotifications'),
          greaterThan(methods.lastIndexOf('createNewNotification')),
        );
        expect(
          (await tester.runAsync(RoutineRepository(db).listActive))!,
          isEmpty,
        );
        expect(find.text(l10n.onb2NotifTitle).hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        if (!cancelGate!.isCompleted) cancelGate!.complete();
        if (wiping != null) await tester.runAsync(() => wiping!);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );
}
