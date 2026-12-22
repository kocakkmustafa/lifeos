import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// L2-026 · bekçi: uygulama kendiliğinden açık (şifresiz) kopya bırakmaz ve
// hiçbir açık kopya telefonun yedeğine girmez.
//
// Kırmızıysa: yeni yazma çağrısının NEREYE, NE yazdığına bak. Kullanıcı
// kaydı açık metin olarak kalıcı klasöre (Documents, Application Support)
// yazılmaz. Uygunsa dosyayı gerekçesiyle buraya ekle.

/// Dosyaya yazan ya da dosya kopyalayan kod → ne yazdığı.
const Map<String, String> _writers = {
  // Şifreli dosyaların kopyası.
  'lib/core/database/encrypted_migration_guard.dart': 'şifreli veri tabanı',
  'lib/core/database/finance_rollback_point.dart': 'şifreli veri tabanı',
  'lib/core/security/torn_box_repair.dart': 'şifreli kutu ya da kutu defteri',
  'lib/core/transfer/transfer_export_service.dart': 'şifreli taşıma paketi',
  'lib/core/transfer/transfer_format.dart': 'şifreli taşıma paketi',
  'lib/core/transfer/transfer_restore_service.dart':
      'şifreli dosyalar; içeriksiz sürdürme işareti',
  // İçeriksiz.
  'lib/core/transfer/set_aside_folders.dart': 'bitiş zamanı',
  'lib/core/migration/migration_journal.dart': 'göç adımları',
  'lib/core/migration/migration_orchestrator.dart': 'sıfırla doldurma',
  // Kullanıcının istediği açık çıktı: geçici klasörde, paylaşınca silinir.
  'lib/features/export/full_export_actions.dart': 'geçici, paylaşılan çıktı',
  // Kullanıcının istediği açık çıktı: yalnız macOS, kendi klasörü.
  'lib/features/export/presentation/export_providers.dart': _macOnly,
  'lib/features/health_logs/health_logs_screen.dart': _macOnly,
  'lib/features/diagnostics/presentation/diagnostics_provider.dart': _macOnly,
};
const _macOnly = 'yalnız macOS';

final _write = RegExp(
  r'writeAs(String|Bytes)(Sync)?\(|openWrite\(|'
  r'FileMode\.(write|append|writeOnly|writeOnlyAppend)\b|\.copySync\(|'
  r'\bFile\([^;]*\)\s*\.copy\(|VACUUM INTO|\bATTACH DATABASE\b|\.backup\(',
);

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
    expect(_matching(_write), _writers.keys.toSet());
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
    // iOS'ta HOME uygulamanın kendi kabıdır; Documents cihaz yedeğine girer.
    final users = _matching(RegExp(r"environment\['HOME'\]"));
    expect(users, {
      'lib/core/diagnostics/diagnostics_bundle.dart',
      'lib/features/export/presentation/export_providers.dart',
      'lib/features/health_logs/health_logs_screen.dart',
    });
    for (final path in users) {
      final text = _sources[path]!;
      final gate = text.indexOf('if (!Platform.isMacOS)');
      expect(gate, isNonNegative, reason: path);
      expect(gate, lessThan(text.indexOf("environment['HOME']")), reason: path);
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
      final main = read('lib/main.dart');
      expect(
        main,
        contains('unawaited(_excludePlainBackupsFromDeviceBackup());'),
      );
      expect(main, contains('BackupExclusion.applyTo('));
    });

    test('iOS: uygulama klasörü Dosyalar uygulamasına açılmaz', () {
      final plist = read('ios/Runner/Info.plist');
      expect(plist, isNot(contains('UIFileSharingEnabled')));
      expect(plist, isNot(contains('LSSupportsOpeningDocumentsInPlace')));
    });
  });
}
