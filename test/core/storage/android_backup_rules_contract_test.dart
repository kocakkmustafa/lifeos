import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Android yedek kuralları sözleşmesi (LIFE-201): sağlık ve kişisel veri
/// bulut yedeğine ya da cihaz aktarımına çıkmaz.
const _manifestPath = 'android/app/src/main/AndroidManifest.xml';
const _extractionPath =
    'android/app/src/main/res/xml/data_extraction_rules.xml';
const _backupPath = 'android/app/src/main/res/xml/backup_rules.xml';

// `root`: Flutter'ın Documents klasörü (`app_flutter`) `file` alanında DEĞİL.
const _domains = ['file', 'database', 'sharedpref', 'root', 'external'];

String _read(String path) => File(path).readAsStringSync();

/// Yorum satırlarını atar; yorum içindeki örnekler sayılmasın.
String _stripComments(String xml) =>
    xml.replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '');

/// `<tag ...>...</tag>` bloğunun içini döndürür.
String _section(String xml, String tag) {
  final m = RegExp('<$tag>(.*?)</$tag>', dotAll: true).firstMatch(xml);
  expect(m, isNotNull, reason: '<$tag> bölümü bulunamadı');
  return m!.group(1)!;
}

Set<String> _excludedDomains(String block) => RegExp(
  r'<exclude\s+domain="([a-z]+)"\s*/>',
).allMatches(block).map((m) => m.group(1)!).toSet();

void main() {
  group('AndroidManifest', () {
    late String manifest;
    setUp(() => manifest = _stripComments(_read(_manifestPath)));

    test('allowBackup kapalı', () {
      expect(manifest, contains('android:allowBackup="false"'));
      expect(manifest, isNot(contains('android:allowBackup="true"')));
    });

    test('dataExtractionRules ve fullBackupContent kurallara bağlı', () {
      expect(
        manifest,
        contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
      );
      expect(
        manifest,
        contains('android:fullBackupContent="@xml/backup_rules"'),
      );
    });
  });

  group('data_extraction_rules.xml', () {
    late String xml;
    setUp(() => xml = _stripComments(_read(_extractionPath)));

    for (final tag in ['cloud-backup', 'device-transfer']) {
      test('$tag: file, database, sharedpref dışlanır', () {
        expect(_excludedDomains(_section(xml, tag)), _domains.toSet());
      });
    }

    test('hiçbir bölümde include yok', () {
      expect(xml, isNot(contains('<include')));
    });
  });

  group('backup_rules.xml', () {
    late String xml;
    setUp(() => xml = _stripComments(_read(_backupPath)));

    test('file, database, sharedpref dışlanır', () {
      expect(
        _excludedDomains(_section(xml, 'full-backup-content')),
        _domains.toSet(),
      );
    });

    test('include yok', () {
      expect(xml, isNot(contains('<include')));
    });
  });
}
