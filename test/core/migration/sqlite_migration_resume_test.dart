import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/database/sqlcipher_key_escape.dart';
import 'package:lifeos/core/migration/migration_journal.dart';
import 'package:lifeos/core/migration/migration_orchestrator.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';
import 'package:lifeos/core/storage/legacy_backup_cleanup.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.root);
  final Directory root;
  @override
  Future<String?> getApplicationDocumentsPath() async => root.path;
  @override
  Future<String?> getTemporaryPath() async => root.path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late PathProviderPlatform paths;
  late String key;
  const sentinel = 'SYNTHETIC_WAL_ONLY';
  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    root = await Directory.systemTemp.createTemp('lifeos_sqlite_resume_');
    paths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(root);
    key = await EncryptionKeyManager.getOrGenerateKey();
  });
  tearDown(() async {
    PathProviderPlatform.instance = paths;
    await root.delete(recursive: true);
  });
  void cipher(Database db) {
    db.execute("PRAGMA cipher = 'sqlcipher'");
    db.execute('PRAGMA legacy = 4');
    db.execute("PRAGMA key = '${escapeSqlCipherKey(key)}'");
  }

  Future<void> schema(String name, {bool encrypted = false}) async {
    final db = AppDatabase.forTesting(
      NativeDatabase(
        File('${root.path}/$name'),
        setup: encrypted ? cipher : null,
      ),
    );
    await db.customSelect('SELECT 1').getSingle();
    await db.close();
  }

  Future<void> source() async {
    await schema('lifeos_drift.sqlite');
    final db = sqlite3.open('${root.path}/lifeos_drift.sqlite');
    db.execute('INSERT INTO app_settings (id, theme_mode) VALUES (77, ?)', [
      sentinel,
    ]);
    db.close();
  }

  Future<void> expectedFinal() async {
    final db = sqlite3.open('${root.path}/lifeos_encrypted.sqlite');
    cipher(db);
    try {
      expect(
        db
            .select('SELECT theme_mode FROM app_settings WHERE id=77')
            .single['theme_mode'],
        sentinel,
      );
      expect(db.select('PRAGMA integrity_check').single.values.single, 'ok');
    } finally {
      db.close();
    }
    expect(File('${root.path}/lifeos_drift.sqlite').existsSync(), isFalse);
    expect(await MigrationJournal.exists(), isFalse);
  }

  test('L2-026: the first opener and the start share one run; no readable '
      'copy is left', () async {
    await source();
    final runner = MigrationOrchestrator();
    addTearDown(runner.dispose);
    final start = runner.run();
    await Future.wait([
      start,
      MigrationOrchestrator.ensureMigrated(),
      MigrationOrchestrator.ensureMigrated(),
    ]);
    expect(await start, isTrue);
    await expectedFinal();
    // Nothing left to do: no second run, no journal.
    await MigrationOrchestrator.ensureMigrated();
    await expectedFinal();
    for (final file in root.listSync().whereType<File>()) {
      expect(
        String.fromCharCodes(file.readAsBytesSync()),
        isNot(contains(sentinel)),
        reason: file.path,
      );
    }
  });

  test('L2-026: whoever opens the app database first migrates it', () async {
    await source();
    final db = AppDatabase();
    final row = await db
        .customSelect('SELECT theme_mode FROM app_settings WHERE id=77')
        .getSingle();
    expect(row.data['theme_mode'], sentinel);
    await db.close();
    await expectedFinal();
    expect(
      File('${root.path}/lifeos_drift.sqlite.backup').existsSync(),
      isFalse,
    );
  });

  test('L2-026: the first opener finishes an interrupted run', () async {
    await source();
    await File(
      '${root.path}/lifeos_drift.sqlite',
    ).copy('${root.path}/kept.sqlite');
    expect(await MigrationOrchestrator().run(), isTrue);
    // As if the app had died after the swap, before the source was removed.
    await File(
      '${root.path}/kept.sqlite',
    ).rename('${root.path}/lifeos_drift.sqlite');
    final journal = await MigrationJournal.load();
    await journal.writeState(MigrationState.swapping);
    await MigrationOrchestrator.ensureMigrated();
    await expectedFinal();
  });

  test('a run cut after the rename whose journal is gone: nothing resumes, '
      'the source is reported and goes with consent only', () async {
    SharedPreferences.setMockInitialValues({});
    await source();
    final plain = File('${root.path}/lifeos_drift.sqlite');
    final before = sqlite3.open(plain.path);
    before.execute(
      'INSERT INTO routines (id, module_type, name, frequency, created_at, '
      "updated_at) VALUES ('r-1', 'life', 'walk', 'daily', 1, 1)",
    );
    before.close();
    await plain.copy('${root.path}/kept.sqlite');
    expect(await MigrationOrchestrator().run(), isTrue);
    await File('${root.path}/kept.sqlite').rename(plain.path);
    expect(await MigrationJournal.exists(), isFalse);

    await MigrationOrchestrator.ensureMigrated();
    expect(await MigrationOrchestrator().run(), isFalse);
    expect(plain.existsSync(), isTrue);

    final db = AppDatabase();
    addTearDown(db.close);
    final found = await LegacyBackupCleanup.scan(
      documentsDir: root,
      database: () => db,
    );
    expect(found.fileCount, 1);
    expect(plain.existsSync(), isTrue);
    await LegacyBackupCleanup.deleteWithConsent(
      const LegacyBackupDeletionConsent.userConfirmed(),
      documentsDir: root,
    );
    await expectedFinal();
  });

  test('L2-026: a failed run is not remembered, the next one works', () async {
    await source();
    final journal = await MigrationJournal.load();
    await journal.writeState(MigrationState.cleanup);
    await expectLater(
      MigrationOrchestrator.ensureMigrated(),
      throwsA(isA<MigrationFailedException>()),
    );
    expect(File('${root.path}/lifeos_drift.sqlite').existsSync(), isTrue);
    await (await MigrationJournal.load()).delete();
    await MigrationOrchestrator.ensureMigrated();
    await expectedFinal();
  });

  test(
    'swapping resume checkpoints committed WAL before renaming and deleting source',
    () async {
      await source();
      await schema('writer.sqlite', encrypted: true);
      final writer = sqlite3.open('${root.path}/writer.sqlite');
      cipher(writer);
      writer.execute('PRAGMA journal_mode=WAL');
      writer.execute('PRAGMA wal_autocheckpoint=0');
      writer.execute(
        'INSERT INTO app_settings (id, theme_mode) VALUES (77, ?)',
        [sentinel],
      );
      // Snapshot a process interruption, before graceful close can checkpoint WAL.
      for (final suffix in ['', '-wal', '-shm']) {
        final file = File('${root.path}/writer.sqlite$suffix');
        if (file.existsSync()) {
          await file.copy('${root.path}/lifeos_migration_temp.sqlite$suffix');
        }
      }
      writer.close();
      // The main file alone provably lacks the committed sentinel.
      await File(
        '${root.path}/lifeos_migration_temp.sqlite',
      ).copy('${root.path}/main_only.sqlite');
      final mainOnly = sqlite3.open('${root.path}/main_only.sqlite');
      cipher(mainOnly);
      expect(
        mainOnly.select('SELECT * FROM app_settings WHERE id=77'),
        isEmpty,
      );
      mainOnly.close();
      final journal = await MigrationJournal.load();
      await journal.writeState(MigrationState.swapping);
      final runner = MigrationOrchestrator();
      try {
        expect(await runner.run(), isTrue);
      } finally {
        runner.dispose();
      }
      await expectedFinal();
    },
  );
  test(
    'retry after rollback discards checkpoints for a deleted temp target',
    () async {
      await source();
      final journal = await MigrationJournal.load();
      await journal.writeState(MigrationState.copying);
      await journal.markTableCopied('app_settings');
      // A failed previous attempt deleted temp, but retained these checkpoints.
      final runner = MigrationOrchestrator();
      try {
        expect(await runner.run(), isTrue);
      } finally {
        runner.dispose();
      }
      await expectedFinal();
    },
  );
  test(
    'ambiguous final plus temp cannot authorize destructive cleanup',
    () async {
      await source();
      await schema('lifeos_encrypted.sqlite', encrypted: true);
      await schema('lifeos_migration_temp.sqlite', encrypted: true);
      final bytes = await File(
        '${root.path}/lifeos_drift.sqlite',
      ).readAsBytes();
      final journal = await MigrationJournal.load();
      await journal.writeState(MigrationState.swapping);
      final runner = MigrationOrchestrator();
      try {
        await expectLater(
          runner.run(),
          throwsA(isA<MigrationFailedException>()),
        );
      } finally {
        runner.dispose();
      }
      expect(
        await File('${root.path}/lifeos_drift.sqlite').readAsBytes(),
        bytes,
      );
      expect(
        File('${root.path}/lifeos_migration_temp.sqlite').existsSync(),
        isTrue,
      );
    },
  );
  test(
    'same row count but changed values cannot authorize source deletion',
    () async {
      await source();
      await schema('lifeos_migration_temp.sqlite', encrypted: true);
      final wrong = sqlite3.open('${root.path}/lifeos_migration_temp.sqlite');
      cipher(wrong);
      wrong.execute(
        'INSERT INTO app_settings (id, theme_mode) VALUES (77, ?)',
        ['WRONG_SYNTHETIC_VALUE'],
      );
      wrong.close();
      final journal = await MigrationJournal.load();
      await journal.writeState(MigrationState.swapping);
      final runner = MigrationOrchestrator();
      try {
        await expectLater(
          runner.run(),
          throwsA(isA<MigrationFailedException>()),
        );
      } finally {
        runner.dispose();
      }
      expect(File('${root.path}/lifeos_drift.sqlite').existsSync(), isTrue);
      expect(
        File('${root.path}/lifeos_migration_temp.sqlite').existsSync(),
        isTrue,
      );
    },
  );
  test('resume after rename verifies final before source cleanup', () async {
    await source();
    await schema('lifeos_encrypted.sqlite', encrypted: true);
    final finalDb = sqlite3.open('${root.path}/lifeos_encrypted.sqlite');
    cipher(finalDb);
    finalDb.execute(
      'INSERT INTO app_settings (id, theme_mode) VALUES (77, ?)',
      [sentinel],
    );
    finalDb.close();
    final journal = await MigrationJournal.load();
    await journal.writeState(MigrationState.swapping);
    final runner = MigrationOrchestrator();
    try {
      expect(await runner.run(), isTrue);
    } finally {
      runner.dispose();
    }
    await expectedFinal();
  });
  for (final resumeState in [
    MigrationState.verifying,
    MigrationState.swapping,
    MigrationState.cleanup,
  ]) {
    // LIFE-142: a resumed run whose key was lost (phone change) must not mint
    // a replacement key for an existing encrypted database.
    test('resume at ${resumeState.name} with encrypted file but lost key: '
        'no new key, files untouched', () async {
      await source();
      await schema('lifeos_encrypted.sqlite', encrypted: true);
      final finalFile = File('${root.path}/lifeos_encrypted.sqlite');
      final before = finalFile.readAsBytesSync();
      final journal = await MigrationJournal.load();
      await journal.writeState(resumeState);
      // The key did not come over with the data. (The macOS-host debug dev
      // key shortcut would hide the storage path, so switch it off.)
      EncryptionKeyManager.disableDevFallbackForTesting = true;
      addTearDown(
        () => EncryptionKeyManager.disableDevFallbackForTesting = false,
      );
      FlutterSecureStorage.setMockInitialValues({});
      final runner = MigrationOrchestrator();
      try {
        await expectLater(
          runner.run(),
          throwsA(
            isA<MigrationFailedException>().having(
              (e) => e.originalError,
              'originalError',
              isA<LocalDataKeyMissingException>(),
            ),
          ),
        );
      } finally {
        runner.dispose();
      }
      expect(await const FlutterSecureStorage().readAll(), isEmpty);
      expect(finalFile.readAsBytesSync(), before);
      expect(File('${root.path}/lifeos_drift.sqlite').existsSync(), isTrue);
    });
  }
  test(
    'stale cleanup journal without target preserves plaintext source',
    () async {
      await source();
      final journal = await MigrationJournal.load();
      await journal.writeState(MigrationState.cleanup);
      final runner = MigrationOrchestrator();
      try {
        await expectLater(
          runner.run(),
          throwsA(isA<MigrationFailedException>()),
        );
      } finally {
        runner.dispose();
      }
      expect(File('${root.path}/lifeos_drift.sqlite').existsSync(), isTrue);
    },
  );
  test(
    'legacy cleanup journal cannot destroy source for a valid wrong final',
    () async {
      await source();
      await schema('lifeos_encrypted.sqlite', encrypted: true);
      final finalDb = sqlite3.open('${root.path}/lifeos_encrypted.sqlite');
      cipher(finalDb);
      finalDb.execute(
        'INSERT INTO app_settings (id, theme_mode) VALUES (77, ?)',
        ['WRONG_SYNTHETIC_VALUE'],
      );
      finalDb.close();
      final before = await File(
        '${root.path}/lifeos_drift.sqlite',
      ).readAsBytes();
      final journal = await MigrationJournal.load();
      await journal.writeState(MigrationState.cleanup);
      final runner = MigrationOrchestrator();
      try {
        await expectLater(
          runner.run(),
          throwsA(isA<MigrationFailedException>()),
        );
      } finally {
        runner.dispose();
      }
      expect(
        await File('${root.path}/lifeos_drift.sqlite').readAsBytes(),
        before,
      );
    },
  );
  test('cleanup collision retains both candidates and source', () async {
    await source();
    await schema('lifeos_encrypted.sqlite', encrypted: true);
    await schema('lifeos_migration_temp.sqlite', encrypted: true);
    final journal = await MigrationJournal.load();
    await journal.writeState(MigrationState.cleanup);
    final runner = MigrationOrchestrator();
    try {
      await expectLater(runner.run(), throwsA(isA<MigrationFailedException>()));
    } finally {
      runner.dispose();
    }
    for (final name in [
      'lifeos_drift.sqlite',
      'lifeos_encrypted.sqlite',
      'lifeos_migration_temp.sqlite',
    ]) {
      expect(File('${root.path}/$name').existsSync(), isTrue);
    }
  });
}
