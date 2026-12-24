// Health types the app asks for, the Android manifest, the store declaration
// and the Apple purpose text name the same set: no prompt for a type nothing
// uses, no declared type without code.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';

/// Health Connect permission of each type a connection may ask for. A new
/// type in [healthSyncTypes] without an entry here fails on purpose.
const _permissionOf = {
  HealthDataType.steps: 'READ_STEPS',
  HealthDataType.sleepAnalysis: 'READ_SLEEP',
  HealthDataType.workout: 'READ_EXERCISE',
};

/// Asked for apart from the Connect request, only from cycle tracking.
const _cyclePermission = 'READ_MENSTRUATION';

/// Words of the types the app no longer reads, per language, as the old
/// purpose texts wrote them (heart rate, weight, blood oxygen).
const _unreadWords = {
  'en': ['heart rate', 'weight', 'oxygen'],
  'tr': ['kalp atış', 'kilo', 'oksijen'],
  'de': ['Herzfrequenz', 'Gewicht', 'Blutsauerstoff'],
  'fr': ['fréquence cardiaque', 'poids', 'oxygène'],
  'es-419': ['frecuencia cardíaca', 'peso', 'oxígeno'],
  'pt-BR': ['frequência cardíaca', 'peso', 'oxigenação'],
  'it': ['frequenza cardiaca', 'peso', 'ossigeno'],
  'pl': ['tętn', 'masie ciała', 'natlenien'],
  'id': ['detak jantung', 'berat badan', 'oksigen'],
  'ja': ['心拍数', '体重', '血中酸素'],
  'ko': ['심박수', '체중', '혈중 산소'],
  'zh-Hans': ['心率', '体重', '血氧'],
  'hi': ['हृदय गति', 'वज़न', 'ऑक्सीजन'],
  'ar': ['ضربات القلب', 'الوزن', 'أكسجين'],
};

String _read(String path) => File(path).readAsStringSync();

String _stringsValue(String source, String key) {
  final m = RegExp('"$key"\\s*=\\s*"([^"]+)"\\s*;').firstMatch(source);
  expect(m, isNotNull, reason: '$key missing');
  return m!.group(1)!;
}

Set<String> get _expected => {
  for (final t in healthSyncTypes) _permissionOf[t]!,
  _cyclePermission,
};

void main() {
  final manifest = _read(
    'android/app/src/main/AndroidManifest.xml',
  ).replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');

  test('every requested type has a known permission', () {
    for (final t in healthSyncTypes) {
      expect(_permissionOf[t], isNotNull, reason: '$t has no permission');
    }
    expect(healthSyncTypes, hasLength(healthSyncTypes.toSet().length));
  });

  test('the manifest declares exactly the requested health reads', () {
    final declared = RegExp(r'android\.permission\.health\.([A-Z_]+)"')
        .allMatches(manifest)
        .map((m) => m.group(1)!)
        .toSet();
    expect(declared, _expected);
    expect(manifest, isNot(contains('android.permission.health.WRITE_')));
  });

  test('the cycle asks only for period days, apart from Connect', () {
    final impl = _read(
      'lib/features/health/integrations/health_platform_service_impl.dart',
    );
    final start = impl.indexOf('Future<bool> requestMenstruationPermission()');
    expect(start, isNot(-1));
    final body = impl.substring(start, impl.indexOf('\n  }\n', start));
    expect(body, contains("'MENSTRUATION_FLOW'"));
    expect(
      RegExp(r"'[A-Z_]+'").allMatches(body).map((m) => m.group(0)).toSet(),
      {"'MENSTRUATION_FLOW'"},
    );
    expect(healthSyncTypes.map((t) => t.name), isNot(contains('menstruation')));
  });

  test('the store declaration names the same permissions', () {
    final doc = _read('docs/store/health-declarations.md');
    final rows = RegExp(r'^\| `(READ_[A-Z_]+)` \|(.*)\|$', multiLine: true)
        .allMatches(doc)
        .toList();
    expect(rows.map((m) => m.group(1)).toSet(), _expected);
    expect(rows, hasLength(_expected.length), reason: 'one row per permission');
    for (final row in rows) {
      final cells = row.group(2)!.split('|').map((c) => c.trim()).toList();
      expect(cells, hasLength(3));
      expect(cells.every((c) => c.isNotEmpty), isTrue);
    }
    final form = doc.substring(doc.indexOf('## Play Console'));
    final sentences = RegExp(
      r'^- `(READ_[A-Z_]+)`: \S',
      multiLine: true,
    ).allMatches(form).map((m) => m.group(1)).toList();
    expect(sentences.toSet(), _expected);
    expect(sentences, hasLength(_expected.length));
    for (final word in ['checked by', 'expert', 'native speaker']) {
      expect(doc.toLowerCase(), isNot(contains(word)));
    }
  });

  test('the Apple purpose text names the read types and no other', () {
    final plist = _read('ios/Runner/Info.plist');
    final base = RegExp(
      r'<key>NSHealthShareUsageDescription</key>\s*<string>([^<]+)</string>',
    ).firstMatch(plist)!.group(1)!;
    final en = _stringsValue(
      _read('ios/Runner/en.lproj/InfoPlist.strings'),
      'NSHealthShareUsageDescription',
    );
    expect(en, base);
    for (final word in ['steps', 'sleep', 'workouts', 'period days']) {
      expect(base, contains(word));
    }
  });

  for (final entry in _unreadWords.entries) {
    test('purpose text of ${entry.key} names no unread type', () {
      final text = _stringsValue(
        _read('ios/Runner/${entry.key}.lproj/InfoPlist.strings'),
        'NSHealthShareUsageDescription',
      );
      for (final word in entry.value) {
        expect(text.toLowerCase(), isNot(contains(word.toLowerCase())));
      }
    });
  }
}
