// The real chat screen as the device desk ran it: the real start
// (startWriteGateRuntime over an in-memory database and an encrypted Hive
// folder), a guest with no finance profile, AI off, every listed story kind
// passed in as ready ([StoryStripSources.debugKinds]). The currency, the
// lists and the strip are NOT overridden: a provider that is still loading
// when the chat reads it is seen here as on the phone.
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

  Future<void> closeChat(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await settle(t, rounds: 2);
    container.dispose();
  }

  /// Types and sends [text] at once, as a person does right after opening.
  Future<void> send(WidgetTester t, String text) async {
    await t.enterText(find.byKey(const ValueKey('chat-input')), text);
    await t.pump();
    await t.tap(find.byKey(const ValueKey('chat-send')));
    await settle(t);
  }

  static Finder save() => find.byWidgetPredicate(
    (w) =>
        w is FilledButton &&
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('strip-save-'),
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
