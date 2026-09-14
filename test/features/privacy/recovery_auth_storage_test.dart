import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/services/secure_local_storage.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const storage = SecureLocalStorage();
  late Directory fixture;
  late Map<String, String> values;
  String? gatedMethod;
  bool ignoreDelete = false;
  late Completer<void> entered;
  late Completer<void> release;

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_auth_storage_');
    for (final name in ['support', 'documents', 'cache']) {
      await Directory('${fixture.path}/$name').create();
    }
    values = {'supabase.auth.token': 'synthetic-old-session'};
    gatedMethod = null;
    ignoreDelete = false;
    entered = Completer<void>();
    release = Completer<void>();
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          final args = call.arguments as Map;
          final key = args['key'] as String?;
          final captured = values[key];
          if (call.method == gatedMethod && !entered.isCompleted) {
            entered.complete();
            await release.future;
          }
          switch (call.method) {
            case 'read':
              return captured;
            case 'write':
              values[key!] = args['value'] as String;
              return null;
            case 'delete':
              values.remove(key);
              return null;
            case 'deleteAll':
              if (!ignoreDelete) values.clear();
              return null;
            case 'readAll':
              return Map.of(values);
            default:
              throw UnsupportedError('Unexpected fixture method');
          }
        });
  });

  tearDown(() async {
    if (!release.isCompleted) release.complete();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
    await fixture.delete(recursive: true);
  });

  Future<void> wipe() => SecureWipeService.wipeAllData(
    documentsDir: Directory('${fixture.path}/documents'),
    supportDir: Directory('${fixture.path}/support'),
    tempDir: Directory('${fixture.path}/cache'),
  );

  test(
    'silent secure-storage deletion failure stays pending and can retry',
    () async {
      ignoreDelete = true;
      await expectLater(wipe(), throwsA(isA<StateError>()));
      expect(await FailureJournal.getWipeState(), 'started');
      expect(values['supabase.auth.token'], 'synthetic-old-session');
      ignoreDelete = false;
      await wipe();
      expect(values, isEmpty);
      expect(await FailureJournal.getWipeState(), 'completed');
    },
  );

  for (final method in ['read', 'write']) {
    test(
      'recovery drains in-flight secure session $method and rejects old result',
      () async {
        gatedMethod = method;
        final Future<Object?> pending = method == 'read'
            ? storage.accessToken()
            : storage
                  .persistSession('synthetic-late-session')
                  .then((_) => null);
        await entered.future;
        var wiped = false;
        final erasing = wipe().then((_) => wiped = true);
        await Future<void>.delayed(const Duration(milliseconds: 40));
        final prematureSuccess = wiped;
        release.complete();
        final result = await pending;
        await erasing;
        expect(prematureSuccess, isFalse);
        expect(result, isNull);
        expect(values, isEmpty);
        // The long-lived SDK adapter remains usable after explicit fresh login.
        await storage.persistSession('synthetic-fresh-session');
        expect(await storage.accessToken(), 'synthetic-fresh-session');
        await storage.removePersistedSession();
        expect(await storage.hasAccessToken(), isFalse);
      },
    );
  }

  test(
    'secure session reads/writes are denied while erasure is active',
    () async {
      final hold = Completer<void>();
      final erasing = BackupLifecycle.wipe(() async => hold.future);
      try {
        await storage.persistSession('synthetic-during-wipe');
        expect(await storage.accessToken(), isNull);
        expect(await storage.hasAccessToken(), isFalse);
        expect(values['supabase.auth.token'], 'synthetic-old-session');
        // signOut's removal must remain available inside the wipe, with no
        // nested lease deadlock and no network dependency.
        await storage.removePersistedSession();
        expect(values, isEmpty);
      } finally {
        hold.complete();
        await erasing;
      }
    },
  );
}
