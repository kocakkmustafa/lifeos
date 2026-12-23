import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/legacy_backup_cleanup.dart';
import 'package:path/path.dart' as p;

// LIFE-142 PR3: eski düz yedekler yalnız kullanıcı onayıyla silinir; onaysız
// silme 0. Düz yedek yazım yolu 0 (kaynak taraması).
void main() {
  late Directory documents;
  late Directory managed;

  setUp(() {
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
              'LegacyBackupDeletionConsent.userConfirmed()',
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
