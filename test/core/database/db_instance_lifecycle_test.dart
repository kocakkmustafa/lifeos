import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:drift/drift.dart' show QueryExecutor, SqlDialect;
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.root);
  final Directory root;
  @override
  Future<String?> getApplicationDocumentsPath() async => root.path;
  @override
  Future<String?> getTemporaryPath() async => root.path;
}

class _ClosingExecutor extends Fake implements QueryExecutor {
  final gate = Completer<void>();
  int closeCalls = 0;
  @override
  SqlDialect get dialect => SqlDialect.sqlite;
  @override
  Future<void> close() {
    closeCalls++;
    return gate.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late PathProviderPlatform paths;
  late DebugPrintCallback previousPrint;
  final logs = <String>[];
  final databases = <AppDatabase>[];

  setUp(() async {
    // Linux reaches secure storage; macOS debug normally bypasses that path.
    FlutterSecureStorage.setMockInitialValues({});
    DbInstanceGuard.reset();
    logs.clear();
    databases.clear();
    fixture = await Directory.systemTemp.createTemp('lifeos_db_guard_');
    paths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(fixture);
    previousPrint = debugPrint;
    debugPrint = (message, {wrapWidth}) {
      if (message != null) logs.add(message);
    };
  });

  tearDown(() async {
    for (final db in databases) {
      try {
        await db.close();
      } catch (_) {
        // A rejected lazy opener also makes Drift.close fail. That failure
        // must not be mistaken for a successful native connection close.
      }
    }
    debugPrint = previousPrint;
    PathProviderPlatform.instance = paths;
    DbInstanceGuard.reset();
    await fixture.delete(recursive: true);
  });

  AppDatabase production() {
    final db = AppDatabase();
    databases.add(db);
    return db;
  }

  AppDatabase auxiliary() {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    databases.add(db);
    return db;
  }

  Future<void> query(AppDatabase db) async {
    expect(
      (await db.customSelect('SELECT 1 AS n').getSingle()).read<int>('n'),
      1,
    );
  }

  test('fixture persists storage-backed keys on every host', () async {
    final key = await EncryptionKeyManager.getOrGenerateKeyFromStorage();
    expect(key, isNotEmpty);
    expect(await EncryptionKeyManager.getOrGenerateKeyFromStorage(), key);
    expect(
      await const FlutterSecureStorage().read(key: 'lifeos_db_active_key_id'),
      'v1',
    );
  });

  test(
    'auxiliary open and close never log a negative production count',
    () async {
      final db = auxiliary();
      await query(db);
      await db.close();
      expect(DbInstanceGuard.openCount, 0);
      expect(
        logs.where((l) => l.contains('Count: -') || l.contains('more times')),
        isEmpty,
      );
    },
  );

  test(
    'unused lazy production close does not unregister another owner',
    () async {
      DbInstanceGuard.onOpen();
      await production().close();
      expect(DbInstanceGuard.openCount, 1);
      DbInstanceGuard.onClose();
    },
  );

  test(
    'two source-target helper DBs do not unregister the live production DB',
    () async {
      final live = production();
      await query(live);
      expect(DbInstanceGuard.openCount, 1);
      for (var i = 0; i < 2; i++) {
        final helper = auxiliary();
        await query(helper);
        await helper.close();
        expect(DbInstanceGuard.openCount, 1);
      }
      await query(live);
      await live.close();
      expect(DbInstanceGuard.openCount, 0);
    },
  );

  test('repeated old owner close cannot unregister a new live owner', () async {
    final first = production();
    await query(first);
    await first.close();
    expect(DbInstanceGuard.openCount, 0);
    final second = production();
    await query(second);
    expect(DbInstanceGuard.openCount, 1);
    await first.close();
    expect(DbInstanceGuard.openCount, 1);
    await query(second);
    await second.close();
    expect(DbInstanceGuard.openCount, 0);
  });

  test('concurrent closes share completion and release exactly once', () async {
    final db = production();
    await query(db);
    final one = db.close();
    final two = db.close();
    await Future.wait([one, two]);
    expect(identical(one, two), isTrue);
    expect(DbInstanceGuard.openCount, 0);
    expect(
      logs.where((l) => l.contains('Count: -') || l.contains('more times')),
      isEmpty,
    );
  });

  test(
    'rejected debug registration leaves only its existing owner counted',
    () {
      DbInstanceGuard.onOpen();
      expect(DbInstanceGuard.onOpen, throwsAssertionError);
      expect(DbInstanceGuard.openCount, 1);
      expect(logs.any((l) => l.contains('Multiple DB instances')), isTrue);
      DbInstanceGuard.onClose();
    },
  );

  test(
    'actual rejected second production opener and its failed close do not consume the first registration',
    () async {
      final first = production();
      await query(first);
      final second = production();
      await expectLater(query(second), throwsAssertionError);
      expect(DbInstanceGuard.openCount, 1);
      // LIFE-229A: açılamamış örneğin kapanışı artık düşmez (aksi halde anahtarı
      // yitik telefonda sıfırlama düşerdi); kayıt yine tüketilmez.
      await expectLater(second.close(), completes);
      expect(DbInstanceGuard.openCount, 1);
      await query(first);
      await first.close();
      expect(DbInstanceGuard.openCount, 0);
    },
  );

  test('an unmatched direct guard close still emits its diagnostic', () {
    DbInstanceGuard.onClose();
    expect(logs.any((l) => l.contains('more times')), isTrue);
  });

  test(
    'owned registration remains counted until executor close completes',
    () async {
      final registration = DbInstanceRegistration()..onOpen();
      final executor = _ClosingExecutor();
      final db = AppDatabase.forTesting(executor, registration);
      databases.add(db);
      final closing = db.close();
      await Future<void>.delayed(Duration.zero);
      expect(executor.closeCalls, 1);
      expect(DbInstanceGuard.openCount, 1);
      expect(identical(closing, db.close()), isTrue);
      executor.gate.complete();
      await closing;
      expect(DbInstanceGuard.openCount, 0);
      await db.close();
      expect(executor.closeCalls, 1);
      expect(registration.onOpen, throwsStateError);
    },
  );

  test(
    'failed executor close is never reported as released or retried implicitly',
    () async {
      final registration = DbInstanceRegistration()..onOpen();
      final executor = _ClosingExecutor();
      final db = AppDatabase.forTesting(executor, registration);
      databases.add(db);
      final closing = db.close();
      final observedFailure = expectLater(closing, throwsStateError);
      executor.gate.completeError(StateError('synthetic close failure'));
      await observedFailure;
      expect(DbInstanceGuard.openCount, 1);
      expect(identical(closing, db.close()), isTrue);
      await expectLater(db.close(), throwsStateError);
      expect(executor.closeCalls, 1);
      final other = DbInstanceRegistration();
      expect(other.onOpen, throwsAssertionError);
      other.dispose();
      expect(DbInstanceGuard.openCount, 1);
      // Only synthetic fixture teardown; not a production recovery operation.
      registration.dispose();
    },
  );

  test(
    'reservation rollback and repeated dispose affect only the owning lease',
    () {
      final registration = DbInstanceRegistration()..onOpen();
      registration.onOpen();
      expect(DbInstanceGuard.openCount, 1);
      registration.rollbackOpen();
      registration.rollbackOpen();
      expect(DbInstanceGuard.openCount, 0);
      registration.onOpen();
      expect(DbInstanceGuard.openCount, 1);
      registration.dispose();
      final other = DbInstanceRegistration()..onOpen();
      registration.dispose();
      registration.rollbackOpen();
      expect(DbInstanceGuard.openCount, 1);
      expect(registration.onOpen, throwsStateError);
      other.dispose();
      expect(DbInstanceGuard.openCount, 0);
    },
  );
}
