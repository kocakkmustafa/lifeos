// L2-162 — the widget's shared store carries the owner's tag; at start a
// summary of another owner (or one without a tag) is cleared, so the widget
// never keeps showing the account signed in before.
import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:lifeos/app/di/home_widget_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/home_widget_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('home_widget');

  late AppDatabase db;
  late RoutineRepository repo;
  late Map<String, Object?> store;
  late List<MethodCall> calls;
  Future<void> Function()? beforeRead;

  setUpAll(() => initializeDateFormatting());

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = RoutineRepository(db);
    store = {};
    calls = [];
    beforeRead = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          final args = call.arguments is Map ? call.arguments as Map : {};
          switch (call.method) {
            case 'saveWidgetData':
              final id = args['id'] as String;
              if (args['data'] == null) {
                store.remove(id);
              } else {
                store[id] = args['data'];
              }
              return true;
            case 'getWidgetData':
              final hook = beforeRead;
              if (hook != null) await hook();
              return store[args['id']];
          }
          return true;
        });
  });

  tearDown(() async {
    await db.close();
    ScopeService.setCurrentUserId(null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  void storeOf(String? owner) {
    store
      ..['summary'] = 'Today 2/3'
      ..['date'] = 'Dec 24'
      ..[HomeWidgetService.ownerKey] = widgetOwnerTag(owner);
  }

  bool redrawn() => calls.any((c) => c.method == 'updateWidget');

  test('the tag is opaque, stable and differs per owner and for the guest', () {
    final a = widgetOwnerTag('user-a');
    expect(a, widgetOwnerTag('user-a'));
    expect(a, isNot(contains('user-a')));
    expect(a, hasLength(16));
    expect(widgetOwnerTag('user-b'), isNot(a));
    expect(widgetOwnerTag(null), isNot(a));
  });

  test('an update writes the tag of the owner it was made for', () async {
    ScopeService.setCurrentUserId('user-a');
    await HomeWidgetService(repo).updateToday();
    expect(store[HomeWidgetService.ownerKey], widgetOwnerTag('user-a'));
    expect(store['summary'], isNotNull);
  });

  test('clearing removes the tag with the summary', () async {
    storeOf('user-a');
    await HomeWidgetService.clearStored();
    expect(store, isEmpty);
  });

  group('settleOwner', () {
    test('a summary of another owner is cleared and redrawn', () async {
      storeOf('user-a');
      expect(await HomeWidgetService.settleOwner('user-b'), isTrue);
      expect(store, isEmpty);
      expect(redrawn(), isTrue);
    });

    test('a summary of an owner, opened as the guest, is cleared', () async {
      storeOf('user-a');
      expect(await HomeWidgetService.settleOwner(null), isTrue);
      expect(store, isEmpty);
    });

    test('a summary without a tag (older version) is cleared', () async {
      store['summary'] = 'Today 1/1';
      expect(await HomeWidgetService.settleOwner('user-a'), isTrue);
      expect(store, isEmpty);
    });

    test('the same owner keeps its summary', () async {
      storeOf('user-a');
      expect(await HomeWidgetService.settleOwner('user-a'), isFalse);
      expect(store['summary'], 'Today 2/3');
      expect(redrawn(), isFalse);
    });

    test('an empty store is left alone', () async {
      expect(await HomeWidgetService.settleOwner('user-a'), isFalse);
      expect(redrawn(), isFalse);
    });

    test('a store that cannot be read is cleared', () async {
      storeOf('user-a');
      beforeRead = () async {
        beforeRead = null;
        throw PlatformException(code: 'x');
      };
      expect(await HomeWidgetService.settleOwner('user-a'), isTrue);
      expect(store, isEmpty);
    });

    test('an update that landed before the check read is kept', () async {
      storeOf('user-a');
      ScopeService.setCurrentUserId('user-b');
      final service = HomeWidgetService(repo);
      beforeRead = () async {
        beforeRead = null;
        await service.updateToday();
      };
      // The first read already sees B's tag: nothing to clear.
      expect(await HomeWidgetService.settleOwner('user-b'), isFalse);
      expect(store[HomeWidgetService.ownerKey], widgetOwnerTag('user-b'));
      expect(store['summary'], isNotNull);
    });

    test('an update that wrote between the reads is not cleared', () async {
      store['summary'] = 'Today 1/1'; // no tag: would be cleared
      ScopeService.setCurrentUserId('user-b');
      final service = HomeWidgetService(repo);
      var reads = 0;
      beforeRead = () async {
        reads++;
        if (reads == 2) {
          beforeRead = null;
          await service.updateToday();
        }
      };
      expect(await HomeWidgetService.settleOwner('user-b'), isFalse);
      expect(store['summary'], isNotNull);
      expect(store['summary'], isNot('Today 1/1'));
      expect(store[HomeWidgetService.ownerKey], widgetOwnerTag('user-b'));
    });

    test('no clear when the account changed meanwhile', () async {
      storeOf('user-a');
      expect(
        await HomeWidgetService.settleOwner(
          'user-b',
          stillCurrent: () => false,
        ),
        isFalse,
      );
      expect(store['summary'], 'Today 2/3');
    });
  });

  group('WidgetAccountSync.settleAtStart', () {
    test('clears the account before and writes nothing itself', () async {
      storeOf('user-a');
      ScopeService.setCurrentUserId('user-b');
      final sync = WidgetAccountSync(
        () => HomeWidgetService(repo),
        initialUserId: 'user-b',
      );
      expect(await sync.settleAtStart(), isTrue);
      // The boot update after the database opened writes B's summary.
      expect(store, isEmpty);
      expect(redrawn(), isTrue);
    });

    test('signed out at start: the account before goes', () async {
      storeOf('user-a');
      final sync = WidgetAccountSync(() => HomeWidgetService(repo));
      expect(await sync.settleAtStart(), isTrue);
      expect(store, isEmpty);
    });

    test('the same owner at start is neither cleared nor rewritten', () async {
      storeOf('user-a');
      ScopeService.setCurrentUserId('user-a');
      final sync = WidgetAccountSync(
        () => HomeWidgetService(repo),
        initialUserId: 'user-a',
      );
      expect(await sync.settleAtStart(), isFalse);
      expect(store['summary'], 'Today 2/3');
      expect(redrawn(), isFalse);
    });

    test('a sign-out during the check is left to the sign-out', () async {
      storeOf('user-a');
      ScopeService.setCurrentUserId('user-b');
      final sync = WidgetAccountSync(
        () => HomeWidgetService(repo),
        initialUserId: 'user-b',
      );
      var clears = 0;
      var reads = 0;
      beforeRead = () async {
        if (++reads < 2) return; // after the tag read saw A's tag
        beforeRead = null;
        ScopeService.setCurrentUserId(null);
        await sync.onUserChanged(null); // clears, starts no update
        clears = calls.where((c) => c.method == 'updateWidget').length;
      };
      expect(await sync.settleAtStart(), isFalse);
      expect(store, isEmpty);
      // No second clear of its own.
      expect(calls.where((c) => c.method == 'updateWidget'), hasLength(clears));
    });

    test('an update in flight while the check reads is not cut', () async {
      store['summary'] = 'Today 1/1'; // no tag: would be cleared
      ScopeService.setCurrentUserId('user-b');
      final gate = Completer<void>();
      final service = HomeWidgetService(repo, afterRead: () => gate.future);
      final pending = service.updateToday(); // reading the database
      expect(await HomeWidgetService.settleOwner('user-b'), isFalse);
      gate.complete();
      await pending;
      expect(store[HomeWidgetService.ownerKey], widgetOwnerTag('user-b'));
      expect(store['summary'], isNot('Today 1/1'));
    });

    test('an account change during the check keeps the new account\'s '
        'summary', () async {
      storeOf('user-a');
      ScopeService.setCurrentUserId('user-b');
      final sync = WidgetAccountSync(
        () => HomeWidgetService(repo),
        initialUserId: 'user-b',
      );
      beforeRead = () async {
        beforeRead = null;
        ScopeService.setCurrentUserId('user-c');
        await sync.onUserChanged('user-c');
      };
      expect(await sync.settleAtStart(), isFalse);
      expect(store[HomeWidgetService.ownerKey], widgetOwnerTag('user-c'));
      expect(store['summary'], isNotNull);
    });

    test('after the start replaced the database the summary of the account '
        'that signs in is read from the open one', () async {
      final first = AppDatabase.forTesting(NativeDatabase.memory());
      var open = first;
      final opened = Completer<void>();
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWith((ref) => open),
          ...homeWidgetWiringOverrides,
        ],
      );
      addTearDown(container.dispose);
      // The app makes the sync before the boot screen opens the database.
      container.read(homeWidgetServiceProvider);
      final sync = WidgetAccountSync(
        () => container.read(homeWidgetServiceProvider),
        databaseOpened: opened.future,
      );
      ScopeService.setCurrentUserId('user-a');
      final signedIn = sync.onUserChanged('user-a');
      await pumpEventQueue();
      expect(store, isEmpty, reason: 'no database is open yet');

      // boot_screen.dart: a fresh database, the one before is closed.
      open = db;
      container.invalidate(appDatabaseProvider);
      await first.close();
      await repo.createCustom(
        name: 'Walk',
        moduleType: 'life',
        frequency: 'daily',
      );
      opened.complete();
      await signedIn;
      expect(store[HomeWidgetService.ownerKey], widgetOwnerTag('user-a'));
      expect(store['summary'], contains('0/1'));

      // Signing out empties it, signing in again brings it back.
      ScopeService.setCurrentUserId(null);
      await sync.onUserChanged(null);
      expect(store, isEmpty);
      ScopeService.setCurrentUserId('user-a');
      await sync.onUserChanged('user-a');
      expect(store['summary'], contains('0/1'));
    });

    test('the summary waits until the records of the guest are taken over; '
        'a sign-out meanwhile leaves the widget empty', () async {
      final sync = WidgetAccountSync(() => HomeWidgetService(repo));
      final claimed = Completer<void>();
      ScopeService.setCurrentUserId('user-a');
      final signedIn = sync.onUserChanged(
        'user-a',
        rowsClaimed: claimed.future,
      );
      await pumpEventQueue();
      expect(store, isEmpty);
      ScopeService.setCurrentUserId(null);
      await sync.onUserChanged(null);
      claimed.complete();
      await signedIn;
      expect(store, isEmpty);
    });

    test(
      'A, then B, then A again while A still waits: only A is written',
      () async {
        final sync = WidgetAccountSync(() => HomeWidgetService(repo));
        final claims = [for (var i = 0; i < 3; i++) Completer<void>()];
        final runs = <Future<void>>[];
        for (final (i, user) in const ['user-a', 'user-b', 'user-a'].indexed) {
          ScopeService.setCurrentUserId(user);
          runs.add(sync.onUserChanged(user, rowsClaimed: claims[i].future));
          await pumpEventQueue();
        }
        expect(store, isEmpty);
        calls.clear();
        claims[1].complete(); // B's turn comes when A is back
        await runs[1];
        expect(calls, isEmpty);
        claims[0].complete();
        claims[2].complete();
        await Future.wait(runs);
        expect(store[HomeWidgetService.ownerKey], widgetOwnerTag('user-a'));
        final tags = calls
            .where((c) => c.method == 'saveWidgetData')
            .where((c) => (c.arguments as Map)['id'] == 'owner')
            .map((c) => (c.arguments as Map)['data']);
        expect(tags.toSet(), {widgetOwnerTag('user-a')});
      },
    );

    test('the app never keeps the service it made at its start', () {
      final app = File('lib/app/app.dart').readAsStringSync();
      expect(app, contains('() => container.read(homeWidgetServiceProvider)'));
      expect(app, contains('databaseOpened: DatabaseBootManager.opened'));
      expect(app, contains('rowsClaimed: claimed'));
    });

    test('the app calls it once at start, right after the sync is made', () {
      final app = File('lib/app/app.dart').readAsStringSync();
      final made = app.indexOf('final widgetSync = WidgetAccountSync(');
      final called = app.indexOf('unawaited(widgetSync.settleAtStart());');
      expect(made, greaterThan(0));
      expect(called, greaterThan(made));
      expect(
        called,
        lessThan(app.indexOf('_authSub = authService.onAuthStateChange')),
      );
    });
  });
}
