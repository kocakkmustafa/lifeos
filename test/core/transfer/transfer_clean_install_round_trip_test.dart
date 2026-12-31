// Real starts and a package of every table per test: under the load of a
// shared machine this takes far longer than the default 30 seconds.
@Timeout(Duration(minutes: 6))
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/database/db_factory.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/database/sqlcipher_key_escape.dart';
import 'package:lifeos/core/integrity/db_open_guard.dart';
import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/core/security/hive_key_cross_guard.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/transfer/transfer_code.dart';
import 'package:lifeos/core/transfer/transfer_export_service.dart';
import 'package:lifeos/core/transfer/transfer_format.dart';
import 'package:lifeos/core/transfer/transfer_keys.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/task_story_writes.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/data/brain_database_factory.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart';
import 'package:lifeos/features/system/recovery/boot_preparation.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';

// L2-050 · the encrypted backup (transfer package) on a CLEAN install.
//
// Both phones are made by the real start code of the app (brain opener,
// BootPreparation, DbOpenGuard), not by hand. The old phone gets rows in EVERY
// table of the real schema, with their relations (foreign keys point at real
// parent rows), and values in its Hive boxes. After export, restore on a new
// phone and one more real start there, every table holds exactly the rows of
// the old phone (all columns), every relation still resolves, and every Hive
// box holds the same entries. A wrong code changes nothing: not a byte on
// disk, not a key, and the next start sees what was there before.

class _Paths extends PathProviderPlatform {
  _Paths(this.documents, this.cache, this.support);
  final Directory documents;
  final Directory cache;
  final Directory support;
  @override
  Future<String?> getApplicationDocumentsPath() async => documents.path;
  @override
  Future<String?> getTemporaryPath() async => cache.path;
  @override
  Future<String?> getApplicationSupportPath() async => support.path;
}

class _Live implements TransferLiveData {
  final events = <String>[];
  @override
  Future<void> close() async => events.add('close');
  @override
  Future<void> reopen() async => events.add('reopen');
}

/// One phone: its folders. The secure storage is shared by the test (one map)
/// and swapped between phones.
class _Phone {
  _Phone(Directory root, String name)
    : documents = Directory(p.join(root.path, name, 'documents'))
        ..createSync(recursive: true),
      support = Directory(p.join(root.path, name, 'support'))
        ..createSync(recursive: true),
      cache = Directory(p.join(root.path, name, 'cache'))
        ..createSync(recursive: true);
  final Directory documents;
  final Directory support;
  final Directory cache;
}

const _mainDb = 'lifeos_encrypted.sqlite';
const _brainDb = 'brain.sqlite';

/// Every table with its rows in rowid order, every column. Internal tables of
/// SQLite are left out.
typedef _Dump = Map<String, List<Map<String, Object?>>>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late Directory root;
  late PathProviderPlatform previous;
  final secure = <String, String>{};
  final now = DateTime.utc(2026, 12, 24, 9, 0, 0);

  /// Switches the test to [phone]. No keys means a phone used for the first
  /// time: its preferences start empty as on a clean install.
  void usePhone(_Phone phone, Map<String, String> keys) {
    if (keys.isEmpty) SharedPreferences.setMockInitialValues({});
    secure
      ..clear()
      ..addAll(keys);
    PathProviderPlatform.instance = _Paths(
      phone.documents,
      phone.cache,
      phone.support,
    );
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    DbInstanceGuard.reset();
  }

  TransferRestoreService restorer(_Phone phone, _Live live) =>
      TransferRestoreService(
        documentsDir: phone.documents,
        supportDir: phone.support,
        keyStore: const SecureTransferKeyStore(),
        live: live,
        now: () => now,
        afterKeysWritten: () {},
        refusalLog: (_) async {},
      );

  /// The real start of the app on [phone] (same steps as
  /// transfer_restore_first_launch_test): brain opener of main(), the
  /// BootScreen steps, DbOpenGuard. Everything is closed again afterwards.
  Future<void> start(_Phone phone) async {
    final brain = await openEncryptedBrainDatabase();
    await brain.db.close();
    final container = ProviderContainer();
    try {
      final prep = await BootPreparation.run(
        transferGate: () =>
            TransferBootGate.run(factory: () async => restorer(phone, _Live())),
        onTransferGateProceed: () {},
        isMounted: () => true,
        hydrateAppearance: () => container
            .read(appearancePreferencesProvider.notifier)
            .hydrateFromStorage(),
        hydrateLocale: () => container
            .read(localePreferencesProvider.notifier)
            .hydrateFromStorage(),
      );
      expect(prep.status, BootPreparationStatus.completed);
      final registration = DbInstanceRegistration();
      final db = AppDatabase.forTesting(
        createAppDatabase(registration: registration),
      );
      try {
        expect(await DbOpenGuard.open(db), DbBootStatus.success);
      } finally {
        await db.close();
        registration.dispose();
      }
    } finally {
      container.dispose();
    }
    await HiveService.closeForTransfer();
    await Hive.close();
  }

  String dbKey() => TransferKeys.fromStore(secure).activeDbKey;

  Database openRaw(File file, {bool readOnly = false}) {
    final db = sqlite3.open(
      file.path,
      mode: readOnly ? OpenMode.readOnly : OpenMode.readWrite,
    );
    db.execute("PRAGMA cipher = 'sqlcipher'");
    db.execute('PRAGMA legacy = 4');
    db.execute("PRAGMA key = '${escapeSqlCipherKey(dbKey())}'");
    return db;
  }

  List<String> tables(Database db) => db
      .select(
        "SELECT name FROM sqlite_master WHERE type='table' "
        r"AND name NOT LIKE 'sqlite\_%' ESCAPE '\' ORDER BY name",
      )
      .map((r) => r['name'] as String)
      .toList();

  _Dump dump(File file) {
    final db = openRaw(file, readOnly: true);
    try {
      return {
        for (final t in tables(db))
          t: [
            for (final r in db.select('SELECT * FROM "$t" ORDER BY rowid'))
              {for (final c in r.keys) c: r[c]},
          ],
      };
    } finally {
      db.close();
    }
  }

  /// Fills every table of [file] with two rows. Parents come before children
  /// and every foreign key column points at a real row of its parent, so the
  /// relations are real. Returns the tables it could not fill and the number
  /// of relations written.
  ({List<String> unfilled, int relations}) fill(File file, String tag) {
    final db = openRaw(file);
    final unfilled = <String>[];
    var relations = 0;
    try {
      db.execute('PRAGMA foreign_keys = ON');
      final all = tables(db);
      final parents = <String, List<Map<String, Object?>>>{};
      for (final t in all) {
        parents[t] = [
          for (final fk in db.select('PRAGMA foreign_key_list("$t")'))
            {'table': fk['table'], 'from': fk['from'], 'to': fk['to']},
        ];
      }
      // Parents first.
      final ordered = <String>[];
      final seen = <String>{};
      void visit(String t, Set<String> path) {
        if (seen.contains(t) || path.contains(t)) return;
        path.add(t);
        for (final fk in parents[t]!) {
          final parent = fk['table'] as String;
          if (parents.containsKey(parent) && parent != t) visit(parent, path);
        }
        path.remove(t);
        seen.add(t);
        ordered.add(t);
      }

      for (final t in all) {
        visit(t, {});
      }

      for (final t in ordered) {
        final sql =
            db.select(
                  "SELECT sql FROM sqlite_master WHERE type='table' "
                  'AND name = ?',
                  [t],
                ).first['sql']
                as String? ??
            '';
        final cols = db.select('PRAGMA table_info("$t")');
        // Only a single INTEGER primary key is the rowid (filled by SQLite).
        final pkCount = cols.where((c) => (c['pk'] as int) > 0).length;
        final fkByCol = {
          for (final fk in parents[t]!) fk['from'] as String: fk,
        };
        // Existing rows (written by the start code) stay; two more are added.
        for (var i = 0; i < 2; i++) {
          var done = false;
          for (var mode = 0; mode < 3 && !done; mode++) {
            final names = <String>[];
            final values = <Object?>[];
            for (final c in cols) {
              final name = c['name'] as String;
              final type = (c['type'] as String).toUpperCase();
              final pk = (c['pk'] as int) > 0;
              final notNull = (c['notnull'] as int) == 1;
              final fk = fkByCol[name];
              if (pk && pkCount == 1 && type.contains('INT') && fk == null) {
                continue;
              }
              if (fk != null) {
                final parent = fk['table'] as String;
                final to = fk['to'] as String? ?? 'rowid';
                final rows = db.select(
                  'SELECT "$to" AS v FROM "$parent" ORDER BY rowid',
                );
                if (rows.isEmpty) {
                  if (notNull) {
                    names.clear();
                    break;
                  }
                  continue;
                }
                names.add('"$name"');
                values.add(rows[i % rows.length]['v']);
                continue;
              }
              if (mode == 2 && !notNull) continue;
              names.add('"$name"');
              values.add(_value(sql, name, type, tag, t, i, mode));
            }
            try {
              if (names.isEmpty) {
                db.execute('INSERT INTO "$t" DEFAULT VALUES');
              } else {
                db.execute(
                  'INSERT INTO "$t" (${names.join(',')}) '
                  'VALUES (${List.filled(names.length, '?').join(',')})',
                  values,
                );
              }
              relations += fkByCol.keys
                  .where((c) => names.contains('"$c"'))
                  .length;
              done = true;
            } on SqliteException catch (e) {
              if (mode == 2) {
                unfilled.add('$t: ${e.message}');
              }
            }
          }
          if (!done) break;
        }
      }
      expect(
        db.select('PRAGMA foreign_key_check'),
        isEmpty,
        reason: 'every relation written on the old phone resolves',
      );
    } finally {
      db.close();
    }
    return (unfilled: unfilled, relations: relations);
  }

  List<Map<String, Object?>> dangling(File file) {
    final db = openRaw(file, readOnly: true);
    try {
      return [
        for (final r in db.select('PRAGMA foreign_key_check'))
          {for (final c in r.keys) c: r[c]},
      ];
    } finally {
      db.close();
    }
  }

  List<String> hiveFiles(_Phone phone) => [
    for (final f in phone.support.listSync().whereType<File>())
      if (p.extension(f.path) == '.hive') p.basenameWithoutExtension(f.path),
  ]..sort();

  /// Every entry of every Hive box, values as text (adapters of the start code
  /// stay registered in the Hive singleton, so typed values read too).
  Future<Map<String, Map<String, String>>> hiveDump(_Phone phone) async {
    final key = TransferKeys.fromStore(secure).hiveKeyBytes;
    Hive.init(phone.support.path);
    final out = <String, Map<String, String>>{};
    try {
      for (final name in hiveFiles(phone)) {
        // The plain boxes (list of the key guard) are opened without a
        // cipher: a wrong cipher could make Hive cut the file.
        final box = await Hive.openBox<dynamic>(
          name,
          encryptionCipher: HiveKeyCrossGuard.plainBoxNames.contains(name)
              ? null
              : HiveAesCipher(key),
        );
        out[name] = {
          for (final k in box.keys)
            '$k': '${box.get(k).runtimeType}:${box.get(k)}',
        };
        await box.close();
      }
    } finally {
      await Hive.close();
    }
    return out;
  }

  /// Puts entries into every user box the start code made, plus the main box
  /// `lifeos` (made if missing). System boxes and the single-record boxes
  /// (`app_meta`, `secure_settings`) are left as the start code wrote them.
  Future<List<String>> fillHive(_Phone phone) async {
    final key = TransferKeys.fromStore(secure).hiveKeyBytes;
    final names = {
      ...hiveFiles(phone).where(
        (n) =>
            !HiveBoxTransferValidator.systemBoxes.contains(n) &&
            n != HiveBoxTransferValidator.appMetaBox &&
            n != 'secure_settings',
      ),
      'lifeos',
    }.toList()..sort();
    Hive.init(phone.support.path);
    try {
      for (final name in names) {
        // The event store keeps JSON strings in plain boxes (the list of the
        // key guard); every other user box is encrypted with the Hive key.
        final plain = HiveKeyCrossGuard.plainBoxNames.contains(name);
        final box = await Hive.openBox<dynamic>(
          name,
          encryptionCipher: plain ? null : HiveAesCipher(key),
        );
        final record = {
          'id': 'rec-$name',
          'amount': 12.5,
          'tags': ['one', 'two'],
          'parent': 'l2050_a_$name',
        };
        // Records are maps (strings of JSON in the plain boxes), the shape the
        // start code and the stores read.
        await box.put(
          'l2050_a_$name',
          plain ? jsonEncode({'id': 'a-$name'}) : {'id': 'a-$name'},
        );
        await box.put('l2050_b_$name', plain ? jsonEncode(record) : record);
        await box.close();
      }
    } finally {
      await Hive.close();
    }
    return names;
  }

  /// Every file with its bytes and every folder (also an empty one: a left
  /// staging folder is a change too). Empty `-wal` and `-shm` side files that
  /// a read-only open leaves are SQLite's own and not data.
  Map<String, Uint8List> snapshot(Directory dir) => {
    for (final e in dir.listSync(recursive: true))
      if (e is Directory)
        '${p.relative(e.path, from: dir.path)}/': Uint8List(0)
      else if (e is File &&
          !e.path.endsWith('-shm') &&
          !(e.path.endsWith('-wal') && e.lengthSync() == 0))
        p.relative(e.path, from: dir.path): e.readAsBytesSync(),
  };

  void expectSame(Map<String, Uint8List> a, Map<String, Uint8List> b) {
    expect(a.keys.toSet(), b.keys.toSet());
    for (final k in a.keys) {
      expect(a[k], b[k], reason: k);
    }
  }

  setUp(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    SharedPreferences.setMockInitialValues({});
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    HiveEncryptionService.disableDevFallbackForTesting = true;
    root = Directory.systemTemp.createTempSync('lifeos_l2050_');
    previous = PathProviderPlatform.instance;
    secure.clear();
    messenger.setMockMethodCallHandler(channel, (call) async {
      final args = Map<Object?, Object?>.from(
        (call.arguments as Map?) ?? const {},
      );
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          return secure[key];
        case 'write':
          secure[key!] = args['value'] as String;
          return null;
        case 'delete':
          secure.remove(key);
          return null;
        case 'readAll':
          return Map.of(secure);
        default:
          return null;
      }
    });
  });

  tearDown(() async {
    await Hive.close();
    messenger.setMockMethodCallHandler(channel, null);
    PathProviderPlatform.instance = previous;
    debugDefaultTargetPlatformOverride = null;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    HiveEncryptionService.disableDevFallbackForTesting = false;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    DbInstanceGuard.reset();
    root.deleteSync(recursive: true);
  });

  /// The app's own database on [phone], opened as the start code opens it.
  Future<T> withDb<T>(
    _Phone phone,
    Future<T> Function(AppDatabase db) body,
  ) async {
    final registration = DbInstanceRegistration();
    final db = AppDatabase.forTesting(
      createAppDatabase(registration: registration),
    );
    try {
      expect(await DbOpenGuard.open(db), DbBootStatus.success);
      return await body(db);
    } finally {
      await db.close();
      registration.dispose();
    }
  }

  test('tasks travel in the package: each owner has the same open and done '
      'tasks on the new phone, a deleted one stays deleted, a second restore '
      'is refused and changes none', () async {
    const today = '2026-12-24';
    final owners = [
      for (final s in ['guest', 'synthetic-a', 'synthetic-b']) TaskOwner(s),
    ];

    /// What the task screens read, per owner, and every stored row.
    Future<List<Object?>> read(AppDatabase db) async {
      final writes = TaskStoryWrites(db);
      Object seen(TaskRow t) =>
          (t.id, t.title, t.done, t.localDay, t.due, t.week, t.doneOn);
      return [
        for (final o in owners) ...[
          [for (final t in await writes.openOn(o, today)) seen(t)],
          [for (final t in await writes.doneOn(o, today)) seen(t)],
          [for (final t in await writes.tasks(o)) seen(t)],
        ],
        for (final r in await (db.select(
          db.records,
        )..orderBy([(t) => OrderingTerm(expression: t.id)])).get())
          r.toJson(),
      ];
    }

    final oldPhone = _Phone(root, 'old');
    usePhone(oldPhone, {});
    await start(oldPhone);
    final before = await withDb(oldPhone, (db) async {
      final writes = TaskStoryWrites(db);
      final gate = DriftJournaledWriter(db, families: writeFamilies(db));
      for (final o in owners) {
        TaskStoryWrite w(String key) => TaskStoryWrite(
          gate: gate,
          owner: o,
          key: '${o.scope}-$key',
          storyRecordId: '${o.scope}-$key',
          source: WriteSource.ui,
          occurredAt: now,
        );
        Future<String> add(
          String name,
          String day, {
          bool done = false,
          String? week,
        }) async {
          final r = await writes.create(
            w(name),
            title: '$name of ${o.scope}',
            done: done,
            day: day,
            week: week,
            now: now,
          );
          expect(r.status, WriteStatus.applied);
          return taskRecordIdOf('${o.scope}-$name');
        }

        await add('today', today);
        await add('overdue', '2026-12-20');
        await add('later', '2026-12-30');
        await add('week', '2026-12-21', week: '2026-W52');
        await add('done', today, done: true);
        final closed = await add('closed', '2026-12-22');
        final gone = await add('deleted', today);
        expect(
          (await writes.close(
            w('close'),
            taskId: closed,
            day: today,
            now: now,
          )).status,
          WriteStatus.applied,
        );
        expect(
          (await writes.remove(w('remove'), taskId: gone)).status,
          WriteStatus.applied,
        );
        expect(await writes.openOn(o, today), hasLength(3));
        expect(await writes.doneOn(o, today), hasLength(2));
        expect(await writes.tasks(o), hasLength(6));
      }
      return read(db);
    });

    final code = TransferCode.generate(Random(61));
    final package =
        await TransferExportService(
          documentsDir: oldPhone.documents,
          supportDir: oldPhone.support,
          keyStore: const SecureTransferKeyStore(),
          live: _Live(),
          appVersion: '2.0.0+1',
          workDir: Directory(p.join(root.path, 'old_work'))..createSync(),
          now: () => DateTime.utc(2026, 12, 23, 8, 0, 0),
        ).export(
          code: code,
          outputDir: Directory(p.join(root.path, 'share'))..createSync(),
        );

    final newPhone = _Phone(root, 'new');
    usePhone(newPhone, {});
    await start(newPhone);
    await restorer(newPhone, _Live()).restore(package: package, code: code);
    usePhone(newPhone, Map.of(secure));
    await start(newPhone);
    expect(await withDb(newPhone, read), before);

    await expectLater(
      restorer(newPhone, _Live()).restore(package: package, code: code),
      throwsA(
        isA<TransferRestoreException>().having(
          (e) => e.failure,
          'failure',
          TransferRestoreFailure.alreadyHasData,
        ),
      ),
    );
    usePhone(newPhone, Map.of(secure));
    await start(newPhone);
    expect(await withDb(newPhone, read), before);
  });

  group('encrypted backup on a clean install (real start code)', () {
    late _Phone oldPhone;
    late Map<String, String> oldKeys;
    late _Dump oldMain;
    late _Dump oldBrain;
    late Map<String, Map<String, String>> oldHive;
    late List<String> filledBoxes;
    late Map<String, String> oldJournal;
    late File package;
    late Uint8List code;

    setUp(() async {
      oldPhone = _Phone(root, 'old');
      usePhone(oldPhone, {});
      await start(oldPhone);
      oldKeys = Map.of(secure);

      final main = fill(File(p.join(oldPhone.documents.path, _mainDb)), 'm');
      final brain = fill(File(p.join(oldPhone.documents.path, _brainDb)), 'b');
      expect(main.unfilled, isEmpty, reason: 'every app table gets rows');
      expect(brain.unfilled, isEmpty, reason: 'every brain table gets rows');
      expect(main.relations, greaterThan(0), reason: 'relations were written');
      printOnFailure(
        'relations: main ${main.relations}, brain ${brain.relations}',
      );
      filledBoxes = await fillHive(oldPhone);
      expect(filledBoxes, contains('lifeos'));
      // Gratitude journal lines live only in the key store (L2-026).
      const journal = GratitudeJournalStore();
      await journal.writeDay('2026-12-20', ['sun', 'tea', 'a friend']);
      await journal.writeDay('2026-12-21', ['rain', '', 'quiet']);
      oldJournal = {
        for (final e in secure.entries)
          if (e.key.startsWith('gratitude_')) e.key: e.value,
      };
      expect(oldJournal, hasLength(6));
      // The old phone starts once more on its data, as a phone in use does;
      // what the start code does to the records happens before the backup.
      final beforeSecondStart = Map.of(secure);
      usePhone(oldPhone, beforeSecondStart);
      await start(oldPhone);
      expect(secure, beforeSecondStart);

      oldMain = dump(File(p.join(oldPhone.documents.path, _mainDb)));
      oldBrain = dump(File(p.join(oldPhone.documents.path, _brainDb)));
      oldHive = await hiveDump(oldPhone);
      for (final t in oldMain.keys) {
        expect(oldMain[t], isNotEmpty, reason: 'old phone table $t has rows');
      }

      code = TransferCode.generate(Random(50));
      final share = Directory(p.join(root.path, 'share'))..createSync();
      package = await TransferExportService(
        documentsDir: oldPhone.documents,
        supportDir: oldPhone.support,
        keyStore: const SecureTransferKeyStore(),
        live: _Live(),
        appVersion: '2.0.0+1',
        workDir: Directory(p.join(root.path, 'old_work'))..createSync(),
        now: () => DateTime.utc(2026, 12, 23, 8, 0, 0),
      ).export(code: code, outputDir: share);
    });

    test(
      'restore on a clean install: equal rows in every table, every '
      'relation resolves, equal Hive entries; the next start opens it',
      () async {
        final newPhone = _Phone(root, 'new');
        usePhone(newPhone, {});
        await start(newPhone); // first launch of the clean install

        final live = _Live();
        await restorer(newPhone, live).restore(package: package, code: code);
        expect(live.events.first, 'close');

        // The phone starts again on the restored files and keys.
        usePhone(newPhone, Map.of(secure));
        await start(newPhone);

        final newMain = dump(File(p.join(newPhone.documents.path, _mainDb)));
        final newBrain = dump(File(p.join(newPhone.documents.path, _brainDb)));
        expect(newMain.keys, oldMain.keys);
        for (final t in oldMain.keys) {
          expect(newMain[t], oldMain[t], reason: 'rows of $t');
        }
        expect(newBrain, oldBrain);
        expect(
          dangling(File(p.join(newPhone.documents.path, _mainDb))),
          isEmpty,
        );
        expect(
          dangling(File(p.join(newPhone.documents.path, _brainDb))),
          isEmpty,
        );

        final newHive = await hiveDump(newPhone);
        for (final box in oldHive.keys) {
          expect(newHive[box], isNotNull, reason: 'box $box came back');
        }
        // The records written on the old phone are there (the start code may
        // have moved them under the guest scope; the key keeps its name part).
        final written = [
          for (final box in oldHive.keys)
            for (final k in oldHive[box]!.keys)
              if (k.contains('l2050')) '$box/$k',
        ];
        expect(written.length, greaterThanOrEqualTo(2 * filledBoxes.length));
        for (final entry in written) {
          final box = entry.split('/').first;
          final k = entry.substring(box.length + 1);
          expect(newHive[box]![k], oldHive[box]![k], reason: entry);
        }
        // Entries the start code itself wrote may differ (start time, device
        // id); the user boxes must be equal as a whole.
        for (final box in oldHive.keys.where(
          (b) =>
              !HiveBoxTransferValidator.systemBoxes.contains(b) &&
              b != HiveBoxTransferValidator.appMetaBox &&
              b != 'secure_settings',
        )) {
          expect(newHive[box], oldHive[box], reason: 'box $box as a whole');
        }
        // The keys of the old phone moved with the package.
        expect(dbKey(), TransferKeys.fromStore(oldKeys).activeDbKey);
        // So did the journal lines, readable through their own store.
        expect({
          for (final e in secure.entries)
            if (e.key.startsWith('gratitude_')) e.key: e.value,
        }, oldJournal);
        expect(await const GratitudeJournalStore().readDay('2026-12-20'), [
          'sun',
          'tea',
          'a friend',
        ]);
        expect(await const GratitudeJournalStore().readDay('2026-12-21'), [
          'rain',
          '',
          'quiet',
        ]);
      },
    );

    test('a wrong code on a clean install changes nothing: no byte on disk, '
        'no key; the next start is still an empty install', () async {
      final newPhone = _Phone(root, 'new');
      usePhone(newPhone, {});
      await start(newPhone);
      final docsBefore = snapshot(newPhone.documents);
      final supportBefore = snapshot(newPhone.support);
      final keysBefore = Map.of(secure);
      final emptyBefore = dump(File(p.join(newPhone.documents.path, _mainDb)));

      for (final wrong in [
        TransferCode.generate(Random(51)),
        Uint8List.fromList([...code]..[0] ^= 0x01),
      ]) {
        await expectLater(
          restorer(newPhone, _Live()).restore(package: package, code: wrong),
          throwsA(
            isA<TransferRestoreException>()
                .having(
                  (e) => e.failure,
                  'failure',
                  TransferRestoreFailure.packageRejected,
                )
                .having(
                  (e) => e.packageFailure,
                  'cause',
                  TransferFailure.wrongCodeOrCorrupted,
                ),
          ),
        );
        expectSame(snapshot(newPhone.documents), docsBefore);
        expectSame(snapshot(newPhone.support), supportBefore);
        expect(secure, keysBefore);
      }

      usePhone(newPhone, keysBefore);
      await start(newPhone);
      final after = dump(File(p.join(newPhone.documents.path, _mainDb)));
      expect(after, emptyBefore);
      // The right code still works afterwards: the failed tries left no
      // pending state behind.
      usePhone(newPhone, Map.of(secure));
      await restorer(newPhone, _Live()).restore(package: package, code: code);
      expect(dump(File(p.join(newPhone.documents.path, _mainDb))), oldMain);
    });

    test('a clean install that already holds a gratitude line keeps it; the '
        'package line goes beside it; every row still comes back', () async {
      final newPhone = _Phone(root, 'new');
      usePhone(newPhone, {});
      await start(newPhone);
      await const GratitudeJournalStore().writeDay('2026-12-20', [
        'mine',
        'tea',
        '',
      ]);

      await restorer(newPhone, _Live()).restore(package: package, code: code);
      usePhone(newPhone, Map.of(secure));
      await start(newPhone);

      // The phone's own text stays; an equal line is left as it is; an empty
      // line here takes the package's text; the package's other text is kept
      // under a set-aside name.
      expect(await const GratitudeJournalStore().readDay('2026-12-20'), [
        'mine',
        'tea',
        'a friend',
      ]);
      expect(secure['gratitude_aside1_2026-12-20_l1'], 'sun');
      expect(secure.containsKey('gratitude_aside1_2026-12-20_l2'), isFalse);
      expect(secure.containsKey('gratitude_aside1_2026-12-20_l3'), isFalse);
      expect(await const GratitudeJournalStore().readDay('2026-12-21'), [
        'rain',
        '',
        'quiet',
      ]);
      expect(dump(File(p.join(newPhone.documents.path, _mainDb))), oldMain);
    });

    test(
      'a wrong code on a phone that holds the restored data changes '
      'nothing: same bytes, same keys, same rows at the next start',
      () async {
        final newPhone = _Phone(root, 'new');
        usePhone(newPhone, {});
        await start(newPhone);
        await restorer(newPhone, _Live()).restore(package: package, code: code);
        usePhone(newPhone, Map.of(secure));
        await start(newPhone);
        final docsBefore = snapshot(newPhone.documents);
        final supportBefore = snapshot(newPhone.support);
        final keysBefore = Map.of(secure);

        await expectLater(
          restorer(
            newPhone,
            _Live(),
          ).restore(package: package, code: TransferCode.generate(Random(52))),
          throwsA(
            isA<TransferRestoreException>().having(
              (e) => e.failure,
              'failure',
              TransferRestoreFailure.packageRejected,
            ),
          ),
        );
        expectSame(snapshot(newPhone.documents), docsBefore);
        expectSame(snapshot(newPhone.support), supportBefore);
        expect(secure, keysBefore);

        usePhone(newPhone, keysBefore);
        await start(newPhone);
        expect(dump(File(p.join(newPhone.documents.path, _mainDb))), oldMain);
        expect(dump(File(p.join(newPhone.documents.path, _brainDb))), oldBrain);
      },
    );
  });
}

/// A value for column [col] of table [table] that the schema accepts. Mode 0:
/// distinct, rich values; mode 1: small numbers; mode 2: only NOT NULL columns.
/// A CHECK of the form `"col" IN (...)` gives its first allowed value.
Object? _value(
  String sql,
  String col,
  String type,
  String tag,
  String table,
  int i,
  int mode,
) {
  final allowed = RegExp(
    '"?${RegExp.escape(col)}"?\\s+IN\\s*\\(([^)]*)\\)',
    caseSensitive: false,
  ).firstMatch(sql);
  if (allowed != null) {
    final first = allowed.group(1)!.split(',').first.trim();
    if (first.startsWith("'")) {
      return first.substring(1, first.length - 1);
    }
    return int.tryParse(first) ?? num.tryParse(first) ?? first;
  }
  if (type.contains('INT') || type.contains('BOOL') || type.contains('DATE')) {
    return mode == 0 ? 1700000000 + i : i;
  }
  if (type.contains('REAL') || type.contains('DOUBLE') || type == 'NUMERIC') {
    return mode == 0 ? 10.25 + i : i.toDouble();
  }
  if (type.contains('BLOB')) {
    return Uint8List.fromList([i, 1, 2, 3]);
  }
  return '$tag-$table-$col-$i';
}
