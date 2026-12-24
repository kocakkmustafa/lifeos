// L2-162 — the widget's shared store carries the owner's tag; at start a
// summary of another owner (or one without a tag) is cleared, so the widget
// never keeps showing the account signed in before.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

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

    test('an update that wrote while the check read is not cleared', () async {
      storeOf('user-a');
      ScopeService.setCurrentUserId('user-b');
      final service = HomeWidgetService(repo);
      var first = true;
      beforeRead = () async {
        if (!first) return;
        first = false;
        // The boot update of the new owner lands while the check reads.
        beforeRead = null;
        await service.updateToday();
      };
      // The first read already sees B's tag: nothing to clear.
      expect(await HomeWidgetService.settleOwner('user-b'), isFalse);
      expect(store[HomeWidgetService.ownerKey], widgetOwnerTag('user-b'));
      expect(store['summary'], isNotNull);
    });

    test('a write between the reads keeps the fresh summary', () async {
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
      expect(store['summary'], isNot('Today 1/1'));
    });
  });

  group('WidgetAccountSync.settleAtStart', () {
    test('clears the account before and writes the signed-in one', () async {
      storeOf('user-a');
      ScopeService.setCurrentUserId('user-b');
      final sync = WidgetAccountSync(
        HomeWidgetService(repo),
        initialUserId: 'user-b',
      );
      await sync.settleAtStart();
      expect(store[HomeWidgetService.ownerKey], widgetOwnerTag('user-b'));
      expect(store['summary'], isNot('Today 2/3'));
    });

    test('signed out at start: the account before goes, nothing of it '
        'comes back', () async {
      storeOf('user-a');
      final sync = WidgetAccountSync(HomeWidgetService(repo));
      await sync.settleAtStart();
      expect(
        store[HomeWidgetService.ownerKey],
        isNot(widgetOwnerTag('user-a')),
      );
      expect(store['summary'], isNot('Today 2/3'));
    });

    test('the same owner at start is neither cleared nor rewritten', () async {
      storeOf('user-a');
      ScopeService.setCurrentUserId('user-a');
      final sync = WidgetAccountSync(
        HomeWidgetService(repo),
        initialUserId: 'user-a',
      );
      await sync.settleAtStart();
      expect(store['summary'], 'Today 2/3');
      expect(redrawn(), isFalse);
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
