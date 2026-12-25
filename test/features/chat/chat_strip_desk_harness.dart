// The real chat screen as the device desk ran it: the real start
// (startWriteGateRuntime over an in-memory database and an encrypted Hive
// folder), a guest with no finance profile, AI off, every listed story kind
// passed in as ready ([StoryStripSources.debugKinds]). The currency, the
// lists and the strip are NOT overridden: a provider that is still loading
// when the chat reads it is seen here as on the phone.
import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/story/story_origin_memory.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/story/story_strip_assembly.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class ChatDesk {
  late Directory fixture;
  late AppDatabase db;
  late ProviderContainer container;
  Object? pending;
  bool network = false;

  Future<void> setUp() async {
    WriteGateRuntime.resetForTest();
    // A process-wide queue would chain onto the last test's fake zone.
    PersonalMetaOriginStore.debugReset();
    fixture = await Directory.systemTemp.createTemp('lifeos_chat_desk_');
    // A guest: no account.
    ScopeService.setCurrentUserId(null);
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    await EncryptionKeyManager.getOrGenerateKeyFromStorage();
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256)),
    );
    await PersonalMetaBox.store.open();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await startWriteGateRuntime(db, diag: (_) {});
    // Every listed kind, as the switched build of the desk had them.
    StoryStripSources.debugKinds = StoryKinds.forTest(allListedKinds());
  }

  Future<void> tearDown() async {
    StoryStripSources.debugKinds = null;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    WriteGateRuntime.resetForTest();
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  }

  ProviderContainer newContainer() => ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      aiAvailableProvider.overrideWith((ref) async => false),
      chatPendingStoreProvider.overrideWithValue(
        ChatPendingStore(
          read: (_) => pending,
          write: (_, v) async => pending = v,
        ),
      ),
      aiGatewayClientProvider.overrideWith((ref) {
        network = true;
        throw StateError('AI off: no network client');
      }),
    ],
  );

  Widget app(Widget home, {Locale locale = const Locale('en')}) =>
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: nav,
          theme: buildAppTheme(brightness: Brightness.light),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      );

  /// Lets real storage answer (the database and Hive are not fake-timed).
  static Future<void> settle(WidgetTester t, {int rounds = 12}) async {
    for (var i = 0; i < rounds; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await t.pump();
    }
  }

  Future<void> openChat(
    WidgetTester t, {
    Locale locale = const Locale('en'),
  }) async {
    container = newContainer();
    await t.pumpWidget(app(const ChatPage(), locale: locale));
    await settle(t);
  }

  final nav = GlobalKey<NavigatorState>();

  /// [under] as the area screen, then the chat pushed over it (as
  /// `router.push('/chat')` does): the screen below stays alive.
  Future<void> openChatOver(WidgetTester t, Widget under) async {
    container = newContainer();
    await t.pumpWidget(app(under));
    await settle(t);
    unawaited(
      nav.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const ChatPage()),
      ),
    );
    // The page transition runs in the test's time: let it end.
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await settle(t);
  }

  /// Back from the chat to the area screen.
  Future<void> backFromChat(WidgetTester t) async {
    nav.currentState!.pop();
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await settle(t);
  }

  /// Leaves the chat. With [end] (the last screen of a test) Hive is closed
  /// here, while the test still pumps: a write the screen began in the test's
  /// fake time finishes only when pumped, and a close after the test body
  /// would wait for it forever. A restart in the middle passes `end: false`.
  Future<void> closeChat(WidgetTester t, {bool end = true}) async {
    await t.pumpWidget(const SizedBox());
    await settle(t, rounds: 2);
    container.dispose();
    if (!end) return;
    // The process-wide write lock outlives the test: a commit the screen
    // began finishes here, or the next test's commit would queue behind it.
    for (var i = 0; i < 400 && writeGateLock.pendingKeyCount > 0; i++) {
      await settle(t, rounds: 1);
    }
    expect(writeGateLock.pendingKeyCount, 0, reason: 'no commit left open');
    var closed = false;
    unawaited(Hive.close().whenComplete(() => closed = true));
    for (var i = 0; i < 400 && !closed; i++) {
      await settle(t, rounds: 1);
    }
    expect(closed, isTrue, reason: 'Hive closes once pending writes end');
  }

  /// Pumps (letting real storage answer) until [f] finds something, at most
  /// [rounds] times: a save under load takes longer than a fixed few pumps.
  static Future<void> settleUntil(
    WidgetTester t,
    Finder f, {
    int rounds = 400,
  }) async {
    for (var i = 0; i < rounds && f.evaluate().isEmpty; i++) {
      await settle(t, rounds: 1);
    }
  }

  /// Types and sends [text] at once, as a person does right after opening.
  Future<void> send(WidgetTester t, String text) async {
    await t.enterText(find.byKey(const ValueKey('chat-input')), text);
    await t.pump();
    await t.tap(find.byKey(const ValueKey('chat-send')));
    await settle(t);
    // Under load the strip comes later than a few pumps.
    await settleUntil(
      t,
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('strip-item-'),
      ),
      rounds: 200,
    );
  }

  static Finder save() => find.byWidgetPredicate(
    (w) =>
        w is FilledButton &&
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('strip-save-'),
  );

  static Finder undo() => find.byWidgetPredicate(
    (w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('strip-undo-'),
  );

  static Finder fix() => find.byWidgetPredicate(
    (w) =>
        w is OutlinedButton &&
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('strip-fix-'),
  );

  static bool saveEnabled(WidgetTester t) =>
      t.widget<FilledButton>(save().first).onPressed != null;
}
