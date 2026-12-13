import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

// LIFE-244: test-only default platform environment.
//
// Production `EncryptedBoxOpener._cipher` refuses plaintext when the key is
// missing/unreadable (LIFE-244). On the macOS host that never triggered in
// tests because `HiveEncryptionService` returns a deterministic DEBUG dev key
// (`Platform.isMacOS && kDebugMode`). On Linux CI there is no such shortcut and
// no plugins, so secure storage and `getApplicationDocumentsDirectory` throw
// MissingPluginException (fail-closed) and every `HiveService.initForTesting`
// failed. Here each test file starts with an in-memory secure storage and an
// empty temp documents dir (a clean install: key absent, no DB evidence), as a
// device would behave. Tests that need other behaviour install their own
// handler/platform in their own setUp, which overrides these defaults.
class _TempPaths extends PathProviderPlatform {
  _TempPaths(this.root);
  final Directory root;
  @override
  Future<String?> getApplicationDocumentsPath() async => root.path;
  @override
  Future<String?> getTemporaryPath() async => root.path;
  @override
  Future<String?> getApplicationSupportPath() async => root.path;
}

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final store = <String, String>{};
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  // The binding is NOT created here: some test files install their own
  // binding subclass in main() (e.g. z_report_unregistered_keyboard_test),
  // which fails if one already exists. This setUpAll is declared before the
  // file's own hooks, so it runs first and reuses whatever binding the file
  // created (or creates the default one).
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          final args = (call.arguments as Map?) ?? const {};
          final key = args['key'] as String?;
          switch (call.method) {
            case 'read':
              return store[key];
            case 'write':
              store[key!] = args['value'] as String;
              return null;
            case 'delete':
              store.remove(key);
              return null;
            case 'containsKey':
              return store.containsKey(key);
            case 'readAll':
              return Map<String, String>.from(store);
            case 'deleteAll':
              store.clear();
              return null;
          }
          return null;
        });
  });
  final docs = Directory.systemTemp.createTempSync('lifeos_test_docs_');
  PathProviderPlatform.instance = _TempPaths(docs);
  await testMain();
}
