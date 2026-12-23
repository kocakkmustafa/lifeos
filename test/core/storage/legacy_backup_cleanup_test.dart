import 'dart:io';

import 'package:drift/native.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/legacy_backup_cleanup.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

/// Yarım kalan şifrelemenin günlüğü geçici klasörde durur.
class _Paths extends PathProviderPlatform {
  _Paths(this.temporary);
  final Directory temporary;
  @override
  Future<String?> getTemporaryPath() async => temporary.path;
}

// LIFE-142 PR3: eski düz yedekler yalnız kullanıcı onayıyla silinir; onaysız
// silme 0. Düz yedek yazım yolu 0 (kaynak taraması).
void main() {
  late Directory documents;
  late Directory managed;
  late Directory temporary;
  late PathProviderPlatform paths;

  File journal() =>
      File(p.join(temporary.path, 'lifeos_migration_journal.jsonl'));

  setUp(() {
    temporary = Directory.systemTemp.createTempSync('lifeos_legacy_tmp_');
    paths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(temporary);
    documents = Directory.systemTemp.createTempSync('lifeos_legacy_backup_');
    managed = BackupLifecycle.managedDirectory(documents);
    final export = Directory(p.join(managed.path, 'export_a1'))
      ..createSync(recursive: true);
    File(
      p.join(export.path, 'lifeos_backup_20261101_101010.json'),
    ).writeAsStringSync('{"data":{"journal":[{"note":"gizli günlük"}]}}');
    final export2 = Directory(p.join(managed.path, 'export_b2'))
      ..createSync(recursive: true);
    File(
      p.join(export2.path, 'lifeos_backup_20261102_101010.json'),
    ).writeAsStringSync('{"data":{}}');
  });

  tearDown(() {
    PathProviderPlatform.instance = paths;
    temporary.deleteSync(recursive: true);
    if (documents.existsSync()) documents.deleteSync(recursive: true);
  });

  test('scan dosyaları sayar ve HİÇBİRİNİ silmez/değiştirmez', () async {
    final before =
        managed
            .listSync(recursive: true)
            .whereType<File>()
            .map((f) => '${f.path}:${f.lengthSync()}')
            .toList()
          ..sort();
    final summary = await LegacyBackupCleanup.scan(documentsDir: documents);
    expect(summary.fileCount, 2);
    expect(summary.bytes, greaterThan(0));
    expect(summary.isEmpty, isFalse);
    // Tekrar tekrar taransa da hiçbir şey değişmez.
    await LegacyBackupCleanup.scan(documentsDir: documents);
    final after =
        managed
            .listSync(recursive: true)
            .whereType<File>()
            .map((f) => '${f.path}:${f.lengthSync()}')
            .toList()
          ..sort();
    expect(after, before);
  });

  test('klasör yoksa boş özet; hiçbir şey oluşturulmaz', () async {
    final empty = Directory.systemTemp.createTempSync('lifeos_legacy_empty_');
    addTearDown(() => empty.deleteSync(recursive: true));
    final summary = await LegacyBackupCleanup.scan(documentsDir: empty);
    expect(summary.isEmpty, isTrue);
    expect(empty.listSync(), isEmpty);
  });

  test('onaylı silme yönetilen klasörü kaldırır, belgelere dokunmaz', () async {
    final other = File(p.join(documents.path, 'lifeos_encrypted.sqlite'))
      ..writeAsStringSync('db');
    await LegacyBackupCleanup.deleteWithConsent(
      const LegacyBackupDeletionConsent.userConfirmed(),
      documentsDir: documents,
    );
    expect(managed.existsSync(), isFalse);
    expect(other.existsSync(), isTrue);
    expect(
      (await LegacyBackupCleanup.scan(documentsDir: documents)).isEmpty,
      isTrue,
    );
  });

  test('L2-026: eski sürümün kenara aldığı düz veri tabanı sayılır, yalnız '
      'onayla silinir; kullanılan veri tabanlarına dokunulmaz', () async {
    managed.deleteSync(recursive: true);
    final copy = BackupLifecycle.openDatabaseCopy(documents)
      ..writeAsStringSync('plain rows');
    // Günlük dururken düz kaynak şifrelemenindir.
    journal().writeAsStringSync('{"state":"cleanup"}');
    final kept = [
      for (final name in ['lifeos_drift.sqlite', 'lifeos_encrypted.sqlite'])
        File(p.join(documents.path, name))..writeAsStringSync(name),
    ];
    final summary = await LegacyBackupCleanup.scan(documentsDir: documents);
    expect(summary.fileCount, 1);
    expect(summary.bytes, 10);
    expect(copy.existsSync(), isTrue);
    await LegacyBackupCleanup.deleteWithConsent(
      const LegacyBackupDeletionConsent.userConfirmed(),
      documentsDir: documents,
    );
    expect(copy.existsSync(), isFalse);
    for (final file in kept) {
      expect(file.existsSync(), isTrue);
    }
  });

  test('L2-026: şifreli veri tabanı yoksa düz kopya tek kopya olabilir: '
      'yedek diye sunulmaz, klasörle birlikte silinmez', () async {
    final copy = BackupLifecycle.openDatabaseCopy(documents)
      ..writeAsStringSync('plain rows');
    final summary = await LegacyBackupCleanup.scan(documentsDir: documents);
    expect(summary.fileCount, 2);
    await LegacyBackupCleanup.deleteWithConsent(
      const LegacyBackupDeletionConsent.userConfirmed(),
      documentsDir: documents,
    );
    expect(managed.existsSync(), isFalse);
    expect(copy.readAsStringSync(), 'plain rows');
  });

  group('kesilen şifrelemeden kalan düz kaynak', () {
    late File encrypted;
    late File source;
    late AppDatabase open;

    void insert(raw.Database db, String id, String note) => db.execute(
      'INSERT INTO kept_rows (id, note) VALUES (?, ?)',
      [id, note],
    );

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      managed.deleteSync(recursive: true);
      encrypted = File(p.join(documents.path, 'lifeos_encrypted.sqlite'))
        ..writeAsStringSync('db');
      source = BackupLifecycle.openDatabaseSource(documents).last;
      final db = raw.sqlite3.open(source.path);
      db.execute('CREATE TABLE kept_rows (id TEXT PRIMARY KEY, note TEXT)');
      db.execute('CREATE TABLE counted (id INTEGER PRIMARY KEY, note TEXT)');
      insert(db, 'a', 'one');
      insert(db, 'b', 'two');
      db.execute("INSERT INTO counted (id, note) VALUES (1, 'first')");
      db.close();
      open = AppDatabase.forTesting(NativeDatabase.memory());
      await open.customStatement(
        'CREATE TABLE kept_rows (id TEXT PRIMARY KEY, note TEXT)',
      );
      await open.customStatement(
        'CREATE TABLE counted (id INTEGER PRIMARY KEY, note TEXT)',
      );
    });

    tearDown(() => open.close());

    Future<void> run(String sql) => open.customStatement(sql);

    Future<void> copyAll() async {
      await run("INSERT INTO kept_rows VALUES ('a', 'one'), ('b', 'two')");
      await run("INSERT INTO counted VALUES (1, 'first'), (2, 'new')");
    }

    Future<LegacyBackupSummary> scan() =>
        LegacyBackupCleanup.scan(documentsDir: documents, database: () => open);

    Future<void> delete({bool withOnlyCopy = false}) =>
        LegacyBackupCleanup.deleteWithConsent(
          LegacyBackupDeletionConsent.userConfirmed(withOnlyCopy: withOnlyCopy),
          documentsDir: documents,
        );

    test('bütün kayıtları veri tabanındaysa bir sayılır, yalnız onayla '
        'silinir; sonradan değişen ya da silinen kayıt yanıtı '
        'değiştirmez', () async {
      await copyAll();
      final summary = await scan();
      expect(summary.fileCount, 1);
      expect(summary.bytes, source.lengthSync());
      expect(summary.keptSource, isFalse);
      await run("DELETE FROM kept_rows WHERE id = 'b'");
      await run("UPDATE kept_rows SET note = 'edited' WHERE id = 'a'");
      expect((await scan()).fileCount, 1);
      expect(source.existsSync(), isTrue);
      await delete();
      expect(
        BackupLifecycle.openDatabaseSource(
          documents,
        ).any((f) => f.existsSync()),
        isFalse,
      );
      expect(encrypted.readAsStringSync(), 'db');
      expect((await scan()).isEmpty, isTrue);
    });

    test('tek kopya olabilecek kaynak bildirilir, ama yalnız bunu bilerek '
        'verilen onayla silinir', () async {
      Future<void> stays(String reason) async {
        final summary = await scan();
        expect(summary.fileCount, 1, reason: reason);
        expect(summary.keptSource, isTrue, reason: reason);
        await delete();
        await LegacyBackupCleanup.compareLeftoverSource(
          documentsDir: documents,
          database: () => open,
        );
        await LegacyBackupCleanup.deleteLeftoverSource(documentsDir: documents);
        expect(source.existsSync(), isTrue, reason: reason);
      }

      await stays('empty database');
      await run("INSERT INTO kept_rows VALUES ('a', 'one')");
      await run("INSERT INTO counted VALUES (1, 'first')");
      await stays('one record is missing');
      await run("INSERT INTO kept_rows VALUES ('b', 'entered again')");
      await stays('same key, other content');
      await run("UPDATE kept_rows SET note = 'two' WHERE id = 'b'");
      await run("UPDATE counted SET note = 'another first'");
      await stays('same number, other row');
      await run('DROP TABLE counted');
      await stays('table is missing');
      source.writeAsStringSync('not a database');
      await stays('unreadable source');
      source.writeAsStringSync('');
      await stays('empty file');
      raw.sqlite3.open(source.path)
        ..execute('PRAGMA user_version = 3')
        ..close();
      await stays('no tables');
      await delete(withOnlyCopy: true);
      expect((await scan()).isEmpty, isTrue);
      expect(source.existsSync(), isFalse);
      expect(encrypted.existsSync(), isTrue);
    });

    test('yanıt o dosyaya aittir: başka bir kaynak yeniden '
        'karşılaştırılır', () async {
      await copyAll();
      expect((await scan()).fileCount, 1);
      final db = raw.sqlite3.open(source.path);
      insert(db, 'c', 'three' * 2000);
      db.close();
      expect((await scan()).keptSource, isTrue);
      await delete();
      expect(source.existsSync(), isTrue);
    });

    test('şifreli veri tabanı yoksa ya da şifreleme sürüyorsa ne sayılır ne '
        'silinir', () async {
      await copyAll();
      expect((await scan()).fileCount, 1);
      encrypted.deleteSync();
      expect((await scan()).isEmpty, isTrue);
      await delete();
      encrypted.writeAsStringSync('db');
      journal().writeAsStringSync('{"state":"swapping"}');
      expect((await scan()).isEmpty, isTrue);
      await delete();
      expect(source.existsSync(), isTrue);
    });
  });

  test('listelenemeyen klasör sıfır sayılmaz: hatanın türü bildirilir, '
      'bulunan öteki dosya da sayılır', () async {
    await Process.run('chmod', ['000', managed.path]);
    addTearDown(() => Process.run('chmod', ['700', managed.path]));
    final alone = await LegacyBackupCleanup.scan(documentsDir: documents);
    expect(alone.isEmpty, isFalse);
    expect(alone.fileCount, 1);
    expect(alone.unreadable, isNotNull);
    expect(alone.unreadable, isNot(contains(documents.path)));
    File(
      p.join(documents.path, 'lifeos_encrypted.sqlite'),
    ).writeAsStringSync('db');
    BackupLifecycle.openDatabaseCopy(documents).writeAsStringSync('rows');
    final both = await LegacyBackupCleanup.scan(documentsDir: documents);
    expect(both.fileCount, 2);
    expect(both.bytes, 4);
    await Process.run('chmod', ['700', managed.path]);
    final open = await LegacyBackupCleanup.scan(documentsDir: documents);
    expect(open.fileCount, 3);
    expect(open.unreadable, isNull);
  });

  test('L2-026: klasör silinemese de kopya silinir, hata yükselir', () async {
    managed
      ..deleteSync(recursive: true)
      ..parent.createSync(recursive: true);
    File(managed.path).writeAsStringSync('klasör değil');
    final copy = BackupLifecycle.openDatabaseCopy(documents)
      ..writeAsStringSync('plain rows');
    await expectLater(
      BackupLifecycle.deleteManagedFiles(documentsDir: documents),
      throwsA(isA<FileSystemException>()),
    );
    expect(copy.existsSync(), isFalse);
  });

  test('bağlantı olan yönetilen kök izlenmez: hedef silinmez', () async {
    final target = Directory.systemTemp.createTempSync('lifeos_legacy_target_');
    addTearDown(() => target.deleteSync(recursive: true));
    File(p.join(target.path, 'kullanici.txt')).writeAsStringSync('benim');
    final home = Directory.systemTemp.createTempSync('lifeos_legacy_link_');
    addTearDown(() => home.deleteSync(recursive: true));
    Link(BackupLifecycle.managedDirectory(home).path).createSync(target.path);
    expect(
      (await LegacyBackupCleanup.scan(documentsDir: home)).isEmpty,
      isTrue,
    );
    await LegacyBackupCleanup.deleteWithConsent(
      const LegacyBackupDeletionConsent.userConfirmed(),
      documentsDir: home,
    );
    expect(File(p.join(target.path, 'kullanici.txt')).existsSync(), isTrue);
  });

  group('düz yedek yazım yolu 0 (kaynak)', () {
    final libFiles = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();

    test('dışa aktarma dosyası yazan işlev kodda yok', () {
      for (final file in libFiles) {
        final text = file.readAsStringSync();
        expect(text, isNot(contains('exportBackupToFile')), reason: file.path);
        expect(text, isNot(contains('_backupExportPath')), reason: file.path);
        expect(text, isNot(contains("'lifeos_backup_'")), reason: file.path);
      }
    });

    test('yönetilen yedek klasörünü yalnız okuma/silme/dışlama kodu anar', () {
      const allowed = {
        'lib/core/storage/backup_lifecycle.dart', // tanım + onaylı silme
        'lib/core/storage/backup_exclusion.dart', // yedek dışı bayrağı
        'lib/core/storage/legacy_backup_cleanup.dart', // sayım + onaylı silme
        'lib/core/storage/hive_service.dart', // eski yol taşıma (okuma)
      };
      for (final file in libFiles) {
        final text = file.readAsStringSync();
        if (text.contains('managedDirectory(')) {
          expect(allowed, contains(file.path), reason: file.path);
        }
      }
      // hive_service: yalnız yol çözümleme; yazma ya da klasör oluşturma yok.
      final hive = File(
        'lib/core/storage/hive_service.dart',
      ).readAsStringSync();
      expect(hive, isNot(contains('backups.create')));
      expect(hive, isNot(contains('createTemp(')));
      expect(hive, isNot(contains('writeAsString(json')));
    });

    test('geri yükleme öncesi düz güvenlik kopyası yazılmaz', () {
      final hive = File(
        'lib/core/storage/hive_service.dart',
      ).readAsStringSync();
      expect(hive, isNot(contains('backup_restore_safety_export_failed')));
    });

    test('silme işlevi yalnız onay nesnesiyle çağrılır', () {
      final cleanup = File(
        'lib/core/storage/legacy_backup_cleanup.dart',
      ).readAsStringSync();
      expect(
        cleanup,
        contains('deleteWithConsent(\n    LegacyBackupDeletionConsent consent'),
      );
      // Onay nesnesini yalnız "Sil" onayı üretir.
      final producers = libFiles
          .where((f) => f.path != 'lib/core/storage/legacy_backup_cleanup.dart')
          .where(
            (f) => f.readAsStringSync().contains(
              'LegacyBackupDeletionConsent.userConfirmed(',
            ),
          )
          .map((f) => f.path)
          .toSet();
      expect(producers, {
        'lib/features/transfer/presentation/legacy_backup_card.dart',
      });
    });
  });
}
