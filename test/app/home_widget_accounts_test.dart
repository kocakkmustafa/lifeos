// L2-162 — what the home screen widget is handed belongs to the person using
// the app now: after a sign-in, a sign-out, a second account, an erase and a
// restart. The store of the widget is a map here; [_Phone.shown] reads it as
// the widgets do (nothing without an owner tag).
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifeos/shared/widgets/app_messenger.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';
import 'package:lifeos/app/app.dart';
import 'package:lifeos/app/di/home_widget_providers.dart';
import 'package:lifeos/app/router.dart' as app_router;
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/home_widget_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../support/auth_sdk_fixture.dart';

const _channel = MethodChannel('home_widget');

/// The widget's shared store on the phone; it outlives the app.
class _Phone {
  final store = <String, Object?>{};

  /// Keys whose removal fails, as when the phone cannot write.
  final stuck = <String>{};
  int redraws = 0;

  /// Set: every call is answered a little later, as by a real phone, and
  /// this hears the number of the call before its answer.
  void Function(int call)? slowly;
  int _calls = 0;

  /// A method that never answers.
  String? hold;

  /// Every summary the widget could have shown, in order.
  final seen = <String?>[];

  void attach() => TestDefaultBinaryMessengerBinding
      .instance
      .defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, _answer);

  void detach() => TestDefaultBinaryMessengerBinding
      .instance
      .defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, null);

  Future<Object?> _answer(MethodCall call) async {
    final heard = slowly;
    if (heard != null) {
      heard(++_calls);
      await Future<void>.delayed(Duration.zero);
    }
    final args = call.arguments is Map ? call.arguments as Map : const {};
    if (call.method == hold) await Completer<void>().future;
    switch (call.method) {
      case 'saveWidgetData':
        final id = args['id'] as String;
        if (args['data'] == null) {
          if (stuck.contains(id)) throw PlatformException(code: 'synthetic');
          store.remove(id);
        } else {
          store[id] = args['data'];
        }
        if (seen.isEmpty || seen.last != shown) seen.add(shown);
      case 'getWidgetData':
        return store[args['id']];
      case 'updateWidget':
        redraws++;
    }
    return true;
  }

  /// `TodayWidgetProvider.kt` and `LifeOSTodayWidget.swift`: a summary only
  /// with the owner tag beside it, else the empty line.
  String? get shown =>
      store['owner'] == null ? null : store['summary'] as String?;

  bool belongsTo(String? user) => store['owner'] == widgetOwnerTag(user);

  void showing(String? user, String summary) => store
    ..['summary'] = summary
    ..['date'] = 'Dec 24'
    ..['owner'] = widgetOwnerTag(user);
}

/// One start of the app: its own providers over the phone's database.
class _Run {
  _Run(AppDatabase db, {String? signedIn}) {
    ScopeService.setCurrentUserId(signedIn);
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        ...homeWidgetWiringOverrides,
      ],
    );
    sync = WidgetAccountSync(
      () => container.read(homeWidgetServiceProvider),
      initialUserId: signedIn,
    );
  }

  late final ProviderContainer container;
  late final WidgetAccountSync sync;

  RoutineRepository get routines => container.read(routineRepositoryProvider);

  Future<void> update() =>
      container.read(homeWidgetServiceProvider).updateToday();

  /// As `app.dart` hears it: the scope first, then the widget.
  Future<void> account(String? user) {
    ScopeService.setCurrentUserId(user);
    return sync.onUserChanged(user);
  }

  /// [planned] routines of whoever is signed in now, [done] of them done.
  Future<void> plan(int planned, {int done = 0}) async {
    for (var i = 0; i < planned; i++) {
      final id = await routines.createCustom(
        name: 'Routine $i',
        moduleType: 'life',
        frequency: 'daily',
      );
      if (i < done) await routines.markCompleted(id, DateTime.now());
    }
    await pumpEventQueue();
  }
}

class _PendingBootPath extends PathProviderPlatform {
  final read = Completer<String?>()..future.ignore();
  @override
  Future<String?> getApplicationSupportPath() => read.future;
}

class _IdleSubscription extends Fake implements SubscriptionService {
  @override
  Future<void> initialize() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Phone phone;

  setUpAll(() => initializeDateFormatting());

  setUp(() {
    ScopeService.setCurrentUserId(null);
    BackupLifecycle.debugResetForTesting();
    phone = _Phone()..attach();
  });

  tearDown(() {
    phone.detach();
    ScopeService.setCurrentUserId(null);
    BackupLifecycle.debugResetForTesting();
  });

  group('what the widget is handed', () {
    late AppDatabase db;
    late _Run app;

    /// Starts the app again over the same phone.
    void start({String? signedIn}) {
      app = _Run(db, signedIn: signedIn);
      addTearDown(app.container.dispose);
    }

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      // Three people on one phone, each with a count of their own.
      start();
      await app.plan(1);
      await app.account('user-a');
      await app.plan(2, done: 1);
      await app.account('user-b');
      await app.plan(3);
      await app.account(null);
      phone.seen.clear();
    });

    Future<void> eraseA() async {
      for (final table in ['routine_logs', 'routines']) {
        await db.customStatement(
          'DELETE FROM "$table" '
          'WHERE ${OwnedRows.condition(table, 'user-a')}',
        );
      }
    }

    test('a sign-in shows the account that signed in', () async {
      await app.update();
      expect(phone.shown, contains('0/1'));
      await app.account('user-a');
      expect(phone.shown, contains('1/2'));
      expect(phone.belongsTo('user-a'), isTrue);
    });

    test('a sign-out leaves the widget empty', () async {
      await app.account('user-a');
      final redraws = phone.redraws;
      await app.account(null);
      expect(phone.shown, isNull);
      expect(phone.store, isEmpty);
      expect(phone.redraws, greaterThan(redraws));
    });

    test('a second account sees its own count, and back', () async {
      await app.account('user-a');
      phone.seen.clear();
      await app.account('user-b');
      expect(phone.shown, contains('0/3'));
      expect(phone.belongsTo('user-b'), isTrue);
      expect(phone.seen.first, isNull, reason: 'emptied first');
      expect(phone.seen.join(), isNot(contains('1/2')));
      await app.account('user-a');
      expect(phone.shown, contains('1/2'));
    });

    test('a record of the second account counts for it alone', () async {
      await app.account('user-a');
      await app.account('user-b');
      await app.plan(1, done: 1);
      expect(phone.shown, contains('1/4'));
      expect(phone.belongsTo('user-b'), isTrue);
      await app.account('user-a');
      expect(phone.shown, contains('1/2'));
    });

    test('accounts that change in one breath end with the last', () async {
      await Future.wait([
        for (final user in ['user-a', 'user-b', null, 'user-b'])
          app.account(user),
      ]);
      expect(phone.shown, contains('0/3'));
      expect(phone.belongsTo('user-b'), isTrue);
      expect(phone.seen.join(), isNot(contains('1/2')));
    });

    test(
      'a restart with the same account keeps and renews its count',
      () async {
        await app.account('user-a');
        start(signedIn: 'user-a');
        expect(await app.sync.settleAtStart(), isFalse);
        expect(phone.shown, contains('1/2'));
        await app.update();
        expect(phone.shown, contains('1/2'));
      },
    );

    test('a restart with nobody or somebody else signed in empties it at '
        'once', () async {
      for (final next in [null, 'user-b']) {
        phone.showing('user-a', 'Today 1/2');
        start(signedIn: next);
        expect(await app.sync.settleAtStart(), isTrue);
        expect(phone.shown, isNull);
      }
      await app.update();
      expect(phone.shown, contains('0/3'));
    });

    test('a restart whose first update fails still empties it', () async {
      phone.showing('user-a', 'Today 1/2');
      start(signedIn: 'user-b');
      final read = Completer<void>()..future.ignore();
      final update = HomeWidgetService(
        app.routines,
        afterRead: () => read.future,
      ).updateToday();
      final redraws = phone.redraws;
      await app.sync.settleAtStart();
      read.completeError(StateError('synthetic'));
      await update;
      expect(phone.shown, isNull);
      expect(phone.redraws, greaterThan(redraws));
    });

    test('a restart whose first update is slow empties it before, and the '
        'update still arrives', () async {
      phone.showing('user-a', 'Today 1/2');
      start(signedIn: 'user-b');
      final gate = Completer<void>();
      final update = HomeWidgetService(
        app.routines,
        afterRead: () => gate.future,
      ).updateToday();
      await app.sync.settleAtStart();
      expect(phone.shown, isNull);
      gate.complete();
      await update;
      expect(phone.shown, contains('0/3'));
      expect(phone.belongsTo('user-b'), isTrue);
    });

    // The start check and a sign-in clear while an update writes: whichever
    // call of the clearing the writing falls on, the whole summary stays.
    for (final (name, clearing) in [
      ('start check', () => HomeWidgetService.settleOwner('user-b')),
      ('clearing', HomeWidgetService.clearStored),
    ]) {
      test('an update that writes during the $name arrives whole', () async {
        start(signedIn: 'user-b');
        final lost = <int>[];
        for (var at = 1; at <= 12; at++) {
          phone.showing('user-a', 'Today 1/2');
          final gate = Completer<void>();
          phone
            .._calls = 0
            ..slowly = (call) {
              if (call == at && !gate.isCompleted) gate.complete();
            };
          final cleared = clearing();
          final update = HomeWidgetService(
            app.routines,
            afterRead: () => gate.future,
          ).updateToday();
          await cleared;
          if (!gate.isCompleted) gate.complete(); // fewer calls than that
          await update;
          phone.slowly = null;
          if (phone.shown != 'Today 0/3 routines' ||
              !phone.belongsTo('user-b') ||
              phone.store['date'] == null) {
            lost.add(at);
          }
        }
        expect(lost, isEmpty);
      });
    }

    test('a call that never answers does not keep a sign-out from '
        'clearing', () async {
      await app.account('user-a');
      phone.hold = 'updateWidget';
      unawaited(app.update());
      await pumpEventQueue();
      phone.hold = null;
      await app.account(null);
      expect(phone.shown, isNull);
      expect(phone.store, isEmpty);
    });

    for (final key in ['summary', 'date', 'owner']) {
      test('a sign-out hides the count also when "$key" stays', () async {
        await app.account('user-a');
        phone.stuck.add(key);
        final redraws = phone.redraws;
        await app.account(null);
        expect(phone.shown, isNull);
        expect(phone.redraws, greaterThan(redraws));
      });
    }

    test('an update never shows records that are being erased', () async {
      await app.account('user-a');
      final erase = Completer<void>();
      phone.seen.clear();
      final erasing = BackupLifecycle.wipe(() async {
        await HomeWidgetService.clearStored();
        await erase.future;
        await eraseA();
      });
      await pumpEventQueue();
      final update = app.update();
      await pumpEventQueue();
      expect(phone.shown, isNull);
      erase.complete();
      await erasing;
      await update;
      expect(phone.seen.join(), isNot(contains('1/2')));
    });

    test('an update that read before an erase began reads again', () async {
      await app.account('user-a');
      final read = Completer<void>();
      final gate = Completer<void>();
      final update = HomeWidgetService(
        app.routines,
        afterRead: () {
          if (!read.isCompleted) read.complete();
          return gate.future;
        },
      ).updateToday();
      await read.future;
      await app.plan(1); // the first reading is told apart: 1/2, not 1/3
      phone.seen.clear();
      final erasing = BackupLifecycle.wipe(eraseA);
      gate.complete();
      await Future.wait([update, erasing]);
      expect(phone.seen.join(), isNot(contains('1/2')));
      expect(phone.shown, 'No routines planned today');
    });

    test('an account that came while nobody listened is emptied at its '
        'sign-out', () async {
      // An erasure of the guest area: the app does not listen meanwhile.
      ScopeService.setCurrentUserId('user-b');
      await app.update();
      expect(phone.shown, contains('0/3'));
      await app.account(null);
      expect(phone.shown, isNull);
    });
  });

  testWidgets('a message that stays does not stand over another account', (
    tester,
  ) async {
    final fixture = AuthSdkFixture();
    final previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _PendingBootPath();
    Future<void> drain() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(pumpEventQueue);
        await tester.pump(const Duration(seconds: 1));
      }
    }

    await tester.runAsync(fixture.initialize); // 'user-a' is signed in
    try {
      app_router.router.go('/');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            transferBootGateProvider.overrideWithValue(
              () async => TransferGateOutcome.proceed,
            ),
            authServiceProvider.overrideWithValue(fixture.service),
            subscriptionServiceProvider.overrideWithValue(_IdleSubscription()),
          ],
          child: const LifeOSApp(),
        ),
      );
      await drain();
      tester
          .state<ScaffoldMessengerState>(find.byType(AppMessenger))
          .showSnackBar(
            stayingSnackBar('Synthetic message', matter: Matter.sync),
          );
      await drain();
      final message = find.text('Synthetic message');
      expect(message, findsOneWidget);

      await tester.runAsync(() => fixture.authAs('user-a'));
      await drain();
      expect(message, findsOneWidget, reason: 'the same account again');

      await tester.runAsync(() => fixture.authAs('user-b'));
      await drain();
      expect(message, findsNothing);
      expect(tester.takeException(), isNull);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      PathProviderPlatform.instance = previousPaths;
      await tester.runAsync(fixture.dispose);
    }
  });

  testWidgets('the running app hands every change of account on', (
    tester,
  ) async {
    final fixture = AuthSdkFixture();
    final previousPaths = PathProviderPlatform.instance;
    final paths = _PendingBootPath();
    PathProviderPlatform.instance = paths;
    // The SDK works on the real event loop, the widget's channel in the test's.
    Future<void> drain() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(pumpEventQueue);
        await tester.pump();
      }
    }

    await tester.runAsync(fixture.initialize); // 'user-a' is signed in
    try {
      phone.showing('user-b', 'Today 0/3');
      app_router.router.go('/');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            transferBootGateProvider.overrideWithValue(
              () async => TransferGateOutcome.proceed,
            ),
            authServiceProvider.overrideWithValue(fixture.service),
            subscriptionServiceProvider.overrideWithValue(_IdleSubscription()),
          ],
          child: const LifeOSApp(),
        ),
      );
      await drain();
      expect(phone.shown, isNull, reason: 'the start: another owner');

      phone.showing('user-a', 'Today 1/2');
      await tester.runAsync(fixture.service.signOut);
      await drain();
      expect(phone.shown, isNull, reason: 'a sign-out');

      await tester.runAsync(() => fixture.authAs('user-a'));
      await drain();
      phone.showing('user-a', 'Today 1/2');
      await tester.runAsync(() => fixture.authAs('user-b'));
      await drain();
      expect(phone.shown, isNull, reason: 'a second account');

      // Somebody signs in while the guest area is erased.
      await tester.runAsync(fixture.service.signOut);
      await drain();
      await tester.runAsync(() async {
        await BackupLifecycle.wipe(() => fixture.authAs('user-b'));
        await AccountSwitchBarrier.switchTo('user-b');
      });
      await drain();
      phone.showing('user-b', 'Today 0/3');
      await tester.runAsync(fixture.service.signOut);
      await drain();
      expect(phone.shown, isNull, reason: 'signed in while nobody listened');
      expect(tester.takeException(), isNull);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      paths.read.completeError(StateError('fixture complete'));
      await drain();
      await tester.pump();
      PathProviderPlatform.instance = previousPaths;
      app_router.router.go('/');
      await tester.runAsync(fixture.dispose);
    }
  });
}
