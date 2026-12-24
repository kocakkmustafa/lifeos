import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// L2-026 · bekçi: uygulama kendiliğinden açık (şifresiz) kopya bırakmaz ve
// hiçbir açık kopya telefonun yedeğine girmez.
//
// Kırmızıysa: yeni yazma çağrısının NEREYE, NE yazdığına bak. Kullanıcı
// kaydı açık metin olarak kalıcı klasöre (Documents, Application Support)
// yazılmaz. Uygunsa dosyayı gerekçesiyle buraya ekle.

/// Dosyaya yazan, dosya kopyalayan ya da adını değiştiren kod → kaç çağrı,
/// ne yazdığı.
const Map<String, (int, String)> _writers = {
  // Şifreli dosyaların kopyası.
  'lib/core/database/encrypted_migration_guard.dart': (
    4,
    'şifreli veri tabanı',
  ),
  'lib/core/database/finance_rollback_point.dart': (4, 'şifreli veri tabanı'),
  'lib/core/security/torn_box_repair.dart': (
    3,
    'şifreli kutu ya da kutu defteri',
  ),
  'lib/core/transfer/transfer_export_service.dart': (
    2,
    'şifreli taşıma paketi',
  ),
  'lib/core/transfer/transfer_format.dart': (3, 'şifreli taşıma paketi'),
  'lib/core/transfer/transfer_restore_service.dart': (
    7,
    'şifreli dosyalar; içeriksiz sürdürme işareti',
  ),
  // İçeriksiz.
  'lib/core/transfer/set_aside_folders.dart': (1, 'bitiş zamanı'),
  'lib/core/migration/migration_journal.dart': (2, 'göç adımları'),
  'lib/core/migration/migration_orchestrator.dart': (2, 'sıfırla doldurma'),
  // Kullanıcının istediği açık çıktı: geçici klasörde, paylaşınca silinir.
  'lib/features/export/full_export_actions.dart': (
    1,
    'geçici, paylaşılan çıktı',
  ),
  // L2-056: the photo of an unfinished note, in the held folder of the
  // temporary root (AppTempFiles.chatDraftDir); it goes with its note.
  'lib/features/chat/chat_page_drafts.dart': (
    3,
    'geçici, bekleyen notun fotoğrafı',
  ),
  // Kullanıcının istediği açık çıktı: yalnız macOS, kendi klasörü.
  'lib/features/export/presentation/export_providers.dart': (1, _macOnly),
  'lib/features/health_logs/health_logs_screen.dart': (1, _macOnly),
  'lib/features/diagnostics/presentation/diagnostics_provider.dart': (
    1,
    _macOnly,
  ),
  // Açık kopya bırakan eski göç; uygulama artık çağırmaz.
  'lib/core/database/encrypted_db_migrator.dart': (
    1,
    'kullanılmıyor (aşağıdaki test)',
  ),
};
const _macOnly = 'yalnız macOS';

final _write = RegExp(
  r'writeAs(String|Bytes)(Sync)?\(|openWrite\(|'
  r'FileMode\.(write|append|writeOnly|writeOnlyAppend)\b|'
  r'\.(copy|rename)(Sync)?\(|\.saveTo\(|'
  r'VACUUM INTO|\bATTACH DATABASE\b|\.backup\(',
);

final _home = RegExp(r'''environment\[["']HOME["']\]''');

/// Kalıcı uygulama klasörlerini açabilen dosyalar.
const Set<String> _durableFolders = {
  'lib/main.dart',
  'lib/core/database/database_file_wipe.dart',
  'lib/core/database/db_factory.dart',
  'lib/core/migration/migration_orchestrator.dart',
  'lib/core/security/hive_key_cross_guard.dart',
  'lib/core/services/account_deletion_service.dart',
  'lib/core/storage/backup_lifecycle.dart',
  'lib/core/storage/hive_service.dart',
  'lib/core/storage/legacy_backup_cleanup.dart',
  'lib/core/transfer/set_aside_folders.dart',
  'lib/core/transfer/transfer_runtime.dart',
  'lib/features/brain/data/brain_database_factory.dart',
  'lib/features/system/recovery/boot_preparation.dart',
};

/// Yorum satırları atılmış kaynaklar.
final Map<String, String> _sources = {
  for (final f in Directory('lib').listSync(recursive: true))
    if (f is File && f.path.endsWith('.dart') && !f.path.contains('/l10n/'))
      f.path: f
          .readAsLinesSync()
          .where((l) => !l.trimLeft().startsWith('//'))
          .join('\n'),
};

Set<String> _matching(RegExp pattern) => {
  for (final s in _sources.entries)
    if (pattern.hasMatch(s.value)) s.key,
};

void main() {
  test('dosya yazan ve kopyalayan kod bilinen listede', () {
    expect(
      {
        for (final path in _matching(_write))
          path: _write.allMatches(_sources[path]!).length,
      },
      {for (final w in _writers.entries) w.key: w.value.$1},
    );
  });

  test('açık kopya bırakan eski göç uygulamada kullanılmaz', () {
    expect(_matching(RegExp(r'EncryptedDbMigrator|encrypted_db_migrator')), {
      'lib/core/database/encrypted_db_migrator.dart',
    });
    expect(
      _sources['lib/core/database/db_factory.dart'],
      contains('MigrationOrchestrator.ensureMigrated()'),
    );
  });

  test('kalıcı klasörleri yalnız bilinen kod açar', () {
    expect(
      _matching(
        RegExp(
          r'\bgetApplication(Documents|Support)Directory\b|'
          r'\bgetLibraryDirectory\b',
        ),
      ),
      _durableFolders,
    );
  });

  test('ev klasörüne yazan yol yalnız macOS\'ta çalışır', () {
    // iOS'ta HOME uygulamanın kendi kabıdır; açık kopya orada kalmaz.
    final users = _matching(_home);
    expect(users, {
      'lib/core/diagnostics/diagnostics_bundle.dart',
      'lib/features/export/presentation/export_providers.dart',
      'lib/features/health_logs/health_logs_screen.dart',
    });
    for (final path in users) {
      final text = _sources[path]!;
      for (final use in _home.allMatches(text)) {
        // Denetim, klasörü okuyan işlevin kendi içinde.
        final before = text.substring(0, use.start);
        final gate = before.lastIndexOf('if (!Platform.isMacOS)');
        expect(gate, isNonNegative, reason: path);
        expect(
          RegExp(
            r'^ {0,2}\}',
            multiLine: true,
          ).hasMatch(before.substring(gate)),
          isFalse,
          reason: path,
        );
      }
    }
  });

  group('telefonun yedeği', () {
    String read(String path) => File(path).readAsStringSync();

    test('Android: hiçbir derleme türü yedeği yeniden açmaz', () {
      final manifests = Directory('android/app/src')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('AndroidManifest.xml'));
      final setting = RegExp(
        r'allowBackup|fullBackupContent|dataExtractionRules|fullBackupOnly|'
        r'backupAgent',
      );
      final found = {
        for (final f in manifests)
          if (setting.hasMatch(f.readAsStringSync())) f.path,
      };
      expect(found, {'android/app/src/main/AndroidManifest.xml'});
      final main = read(found.single);
      expect(main, contains('android:allowBackup="false"'));
      expect(main, isNot(contains('backupAgent')));
      // Sürüme özel kaynak klasörü kuralları gölgeleyemez.
      final rules = Directory('android/app/src')
          .listSync(recursive: true)
          .whereType<File>()
          .map((f) => f.path)
          .where((p) => RegExp(r'(data_extraction|backup)_rules').hasMatch(p));
      expect(rules.toSet(), {
        'android/app/src/main/res/xml/backup_rules.xml',
        'android/app/src/main/res/xml/data_extraction_rules.xml',
      });
    });

    test('iOS: köprü kayıtlı, klasörü yedek dışı işaretler, her açılışta '
        'çağrılır', () {
      final delegate = read('ios/Runner/AppDelegate.swift');
      expect(delegate, contains('BackupExclusionBridge.register(with:'));
      expect(delegate, contains('values.isExcludedFromBackup = true'));
      expect(delegate, isNot(contains('isExcludedFromBackup = false')));
      // İki taraf aynı dosya adlarını bilir.
      final names = RegExp(r'''["'](lifeos_drift\.sqlite[^"']*)["']''');
      Set<String> known(String text) => {
        for (final m in names.allMatches(text)) m[1]!,
      };
      expect(known(delegate), hasLength(4));
      expect(
        known(delegate),
        known(read('lib/core/storage/backup_exclusion.dart')),
      );
      final main = read('lib/main.dart');
      expect(
        RegExp(r'_keepDataOutOfDeviceBackup\(\)').allMatches(main),
        hasLength(greaterThan(1)),
        reason: 'tanım ve çağrı',
      );
      expect(main, contains('BackupExclusion.applyTo('));
      // Eski okunur günlük satırları açılışta taşınır.
      expect(main, contains('GratitudeJournalStore().migrateAllDays()'));
      // İki veri klasörü: açılışta ve her arka plana geçişte yeniden.
      expect(main, contains('BackupExclusion.applyToAppData()'));
      expect(delegate, contains('DeviceBackupExclusion.installOnce()'));
      expect(delegate, contains('UIScene.didEnterBackgroundNotification'));
      expect(
        delegate,
        contains('[.documentDirectory, .applicationSupportDirectory]'),
      );
    });

    test('iki ekran da söyler: telefonun yedeği LifeOS verisini taşımaz', () {
      for (final path in [
        'lib/features/backup_restore/backup_restore_screen.dart',
        'lib/features/transfer/presentation/transfer_export_screen.dart',
      ]) {
        expect(read(path), contains('.xferDeviceBackupNotice'), reason: path);
      }
    });

    test('iOS: uygulama klasörü Dosyalar uygulamasına açılmaz', () {
      final plist = read('ios/Runner/Info.plist');
      expect(plist, isNot(contains('UIFileSharingEnabled')));
      expect(plist, isNot(contains('LSSupportsOpeningDocumentsInPlace')));
    });
  });
}
