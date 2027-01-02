import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/storage/app_temp_files.dart';
import 'package:lifeos/core/transfer/transfer_export_service.dart';
import 'package:lifeos/core/transfer/transfer_runtime.dart';
import 'package:lifeos/features/export/full_export_actions.dart';

// L2-021 · bekçi: geçici klasöre dosya yazan her çağrı `AppTempFiles`
// listesinde karşılığını bulmalı.
//
// Kırmızıysa: yeni çağrının (ya da eklentinin) dosyayı NEREYE hangi adla
// yazdığını eklentinin kaynağından oku, adı `AppTempFiles` listesine ve
// aşağıdaki [_written] örneklerine ekle, sonra dosyayı/paketi buraya yaz.

/// Geçici dosya üretebilen çağrı → onu kullanmasına izin verilen dosyalar.
const Map<String, Set<String>> _callSites = {
  r'\bgetTemporaryDirectory\b': {
    'lib/core/storage/app_temp_files.dart',
    'lib/core/transfer/transfer_runtime.dart',
    'lib/features/export/full_export_actions.dart',
    'lib/features/brain/integrations/record_audio_capture_service.dart',
    // SQLite'ın geçici klasör ayarı; adı uygulama vermez.
    'lib/core/database/db_factory.dart',
    'lib/core/migration/migration_orchestrator.dart',
    'lib/features/brain/data/brain_database_factory.dart',
    // Göç günlüğü (içeriksiz); açılışta SİLİNMEMELİ, göçü sürdürür.
    'lib/core/migration/migration_journal.dart',
  },
  r'Directory\.systemTemp|\bcreateTemp(Sync)?\(': {
    'lib/core/transfer/transfer_export_service.dart',
  },
  r'\bgetApplicationCacheDirectory\b|\bgetExternal\w*Director|\bgetDownloadsDirectory\b':
      {},
  r'\bPrinting\.sharePdf\(': {
    'lib/features/settings/settings_screen.dart',
    'lib/features/export/presentation/export_providers.dart',
  },
  r'\bSharePlus\b|\bShare\.share': {
    'lib/features/transfer/transfer_actions.dart',
    'lib/features/export/full_export_actions.dart',
  },
  r'\bImagePicker\(': {
    'lib/features/today/integrations/receipt_scan_platform.dart',
    'lib/features/brain/integrations/image_picker_photo_capture_service.dart',
  },
  r'\bopenFiles?\(|\bgetSaveLocation\(|\bgetDirectoryPaths?\(': {
    'lib/features/transfer/transfer_actions.dart',
    'lib/features/import/domain/import_providers.dart',
  },
  r'\bAudioRecorder\(': {
    'lib/features/brain/integrations/record_audio_capture_service.dart',
  },
  r'\brenderFlutterWidget\b': {},
  // Bilinen eklentilerin, yazdığı ad henüz listede OLMAYAN öbür işlevleri.
  r'\bPrinting\.(?!sharePdf\()': {},
  r'\.pick(Video|MultiVideo|MultiImage|Media|MultipleMedia)\(': {},
  r'\bretrieveLostData\(': {},
  r'\bXFile\.fromData\(': {},
  r'\bstartStream\(': {},
};

/// Eklenti (ya da uygulama kodu) → geçici köke göre yazdığı yol örnekleri.
const Map<String, List<String>> _written = {
  'share_plus': ['share_plus/lifeos-veri-2026-12-01.zip'],
  'printing': [
    'share/lifeos-health-report.pdf',
    'lifeos-health-report.pdf',
    'lifeos_export_entries_all_20261201-20261207_20261208_101112.csv',
    'lifeos_export_entries_all_20261201-20261207_20261208_101112.json',
  ],
  'image_picker': [
    'image_picker_0F1E2D3C-1111-2222-3333-444455556666-77-000088889999.jpg',
    '7c9e6679-7425-40de-944b-e07fc1f90ae7/foto.jpg',
    '7c9e6679-7425-40de-944b-e07fc1f90ae71234567890.jpg',
    'scaled_foto.jpg',
  ],
  'file_selector': [
    '1b4e28ba-2fa1-31d2-883f-0016d3cca427/ekstre.csv',
    'com.mustafakaankocak.lifeos-Inbox/ekstre.csv',
  ],
  'record': ['zreport_1766400000000.m4a'],
};

/// Kaynağına bakıldı: kullanıcı verisini geçici klasöre dosya olarak yazmaz.
const Set<String> _noUserFiles = {
  'archive',
  'awesome_notifications',
  'awesome_notifications_schedules',
  'connectivity_plus',
  'crypto',
  'cryptography',
  'cupertino_icons',
  'drift',
  'equatable',
  'fl_chart',
  'flutter',
  'flutter_localizations',
  'flutter_riverpod',
  'flutter_secure_storage',
  'flutter_secure_storage_darwin',
  'freezed_annotation',
  'go_router',
  'health',
  'hive_ce',
  'hive_ce_flutter',
  'home_widget',
  'http',
  'in_app_purchase',
  'in_app_purchase_android',
  'in_app_purchase_storekit',
  'in_app_review',
  'intl',
  'json_annotation',
  'lifeos_rust',
  'local_auth',
  'logging',
  'meta',
  'package_info_plus',
  'path',
  'path_provider',
  'pdf',
  'pdf_cos',
  'pdf_document',
  'pdf_graphics',
  'permission_handler',
  'rxdart',
  'sentry_flutter',
  'shared_preferences',
  'speech_to_text',
  'sqlite3',
  'supabase_flutter',
  'table_calendar',
  'timeago',
  'timezone',
  'url_launcher',
  'uuid',
  'webview_flutter',
};

void main() {
  test('geçici dosya üreten çağrılar yalnız bilinen dosyalarda', () {
    final sources = {
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File && f.path.endsWith('.dart'))
          f.path: f
              .readAsLinesSync()
              .where((l) => !l.trimLeft().startsWith('//'))
              .where((l) => !l.startsWith('import '))
              .join('\n'),
    };
    for (final entry in _callSites.entries) {
      final found = {
        for (final s in sources.entries)
          if (RegExp(entry.key).hasMatch(s.value)) s.key,
      };
      expect(
        found,
        entry.value,
        reason: '${entry.key}: dosyanın başındaki açıklamayı izle',
      );
    }
  });

  test('her doğrudan bağımlılık sınıflandırılmış', () {
    final lines = File('pubspec.yaml').readAsLinesSync();
    final start = lines.indexOf('dependencies:');
    final end = lines.indexOf('dev_dependencies:');
    final names = {
      for (final l in lines.sublist(start + 1, end))
        ?RegExp(r'^  ([a-z0-9_]+):').firstMatch(l)?.group(1),
    };
    expect(names, {..._written.keys, ..._noUserFiles});
  });

  test('eklentilerin ve uygulamanın yazdığı adlar listede', () {
    for (final entry in _written.entries) {
      for (final path in entry.value) {
        expect(AppTempFiles.covers(path), isTrue, reason: path);
      }
    }
    for (final folder in [
      RealFullExportActions.outputDirName,
      TransferRuntime.outputDirName,
      '${TransferExportService.workPrefix}1766400000000',
    ]) {
      expect(AppTempFiles.covers('$folder/x'), isTrue, reason: folder);
    }
  });

  test('silinmemesi gereken adlar listede değil', () {
    for (final path in [
      'lifeos_migration_journal.jsonl',
      'etilqs_1a2b',
      'WebView/x',
      'sentry/x',
      'lifeosAbCdEf/flutter_assets/a.json',
    ]) {
      expect(AppTempFiles.covers(path), isFalse, reason: path);
    }
  });
}
