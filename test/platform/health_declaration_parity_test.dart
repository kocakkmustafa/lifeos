// Health types the app asks for, the Android manifest, the store declaration
// and the Apple purpose text name the same set: no prompt for a type nothing
// uses, no declared type without code.
import 'dart:convert';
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

/// Words of the read types in the policy's health line, per ARB file: what a
/// connection reads ([healthSyncTypes]) and the period days of the cycle's own
/// request. A new type in [healthSyncTypes] without a word here fails.
const _policyReadWords = <String, Map<Object, String>>{
  'en': {
    HealthDataType.steps: 'steps',
    HealthDataType.sleepAnalysis: 'sleep',
    HealthDataType.workout: 'workouts',
    #period: 'period days',
  },
  'tr': {
    HealthDataType.steps: 'adım',
    HealthDataType.sleepAnalysis: 'uyku',
    HealthDataType.workout: 'antrenman',
    #period: 'adet günleri',
  },
  'de': {
    HealthDataType.steps: 'Schritte',
    HealthDataType.sleepAnalysis: 'Schlaf',
    HealthDataType.workout: 'Trainings',
    #period: 'Tage der Periode',
  },
  'fr': {
    HealthDataType.steps: 'les pas',
    HealthDataType.sleepAnalysis: 'le sommeil',
    HealthDataType.workout: 'les entraînements',
    #period: 'jours de règles',
  },
  'es': {
    HealthDataType.steps: 'pasos',
    HealthDataType.sleepAnalysis: 'sueño',
    HealthDataType.workout: 'entrenamientos',
    #period: 'días de menstruación',
  },
  'pt': {
    HealthDataType.steps: 'passos',
    HealthDataType.sleepAnalysis: 'sono',
    HealthDataType.workout: 'treinos',
    #period: 'dias de menstruação',
  },
  'it': {
    HealthDataType.steps: 'passi',
    HealthDataType.sleepAnalysis: 'sonno',
    HealthDataType.workout: 'allenamenti',
    #period: 'giorni delle mestruazioni',
  },
  'pl': {
    HealthDataType.steps: 'kroki',
    HealthDataType.sleepAnalysis: 'sen',
    HealthDataType.workout: 'treningi',
    #period: 'dni miesiączki',
  },
  'id': {
    HealthDataType.steps: 'langkah',
    HealthDataType.sleepAnalysis: 'tidur',
    HealthDataType.workout: 'latihan',
    #period: 'hari menstruasi',
  },
  'ja': {
    HealthDataType.steps: '歩数',
    HealthDataType.sleepAnalysis: '睡眠',
    HealthDataType.workout: '運動',
    #period: '月経日',
  },
  'ko': {
    HealthDataType.steps: '걸음 수',
    HealthDataType.sleepAnalysis: '수면',
    HealthDataType.workout: '운동',
    #period: '월경일',
  },
  'zh': {
    HealthDataType.steps: '步数',
    HealthDataType.sleepAnalysis: '睡眠',
    HealthDataType.workout: '锻炼',
    #period: '经期日期',
  },
  'hi': {
    HealthDataType.steps: 'कदम',
    HealthDataType.sleepAnalysis: 'नींद',
    HealthDataType.workout: 'व्यायाम',
    #period: 'मासिक धर्म के दिन',
  },
  'ar': {
    HealthDataType.steps: 'الخطوات',
    HealthDataType.sleepAnalysis: 'النوم',
    HealthDataType.workout: 'التمارين',
    #period: 'أيام الدورة الشهرية',
  },
};

/// Vital signs are only typed in by the person; the read part never names
/// them, nor the types the app no longer reads.
const _policyVitalWord = {
  'en': 'vital',
  'tr': 'vital',
  'de': 'Vital',
  'fr': 'constantes',
  'es': 'signos vitales',
  'pt': 'sinais vitais',
  'it': 'parametri vitali',
  'pl': 'parametrów życiowych',
  'id': 'tanda vital',
  'ja': 'バイタル',
  'ko': '활력',
  'zh': '生命体征',
  'hi': 'जीवन संकेत',
  'ar': 'الحيوية',
};

/// ARB file name of each language (the regional files share the words).
const _policyArbs = {
  'en': 'en',
  'tr': 'tr',
  'de': 'de',
  'fr': 'fr',
  'es': 'es',
  'es_419': 'es',
  'pt': 'pt',
  'pt_BR': 'pt',
  'it': 'it',
  'pl': 'pl',
  'id': 'id',
  'ja': 'ja',
  'ko': 'ko',
  'zh': 'zh',
  'zh_Hans': 'zh',
  'hi': 'hi',
  'ar': 'ar',
};

const _unreadWordsLanguage = {
  'en': 'en',
  'tr': 'tr',
  'de': 'de',
  'fr': 'fr',
  'es': 'es-419',
  'pt': 'pt-BR',
  'it': 'it',
  'pl': 'pl',
  'id': 'id',
  'ja': 'ja',
  'ko': 'ko',
  'zh': 'zh-Hans',
  'hi': 'hi',
  'ar': 'ar',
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
    final declared = RegExp(
      r'android\.permission\.health\.([A-Z_]+)"',
    ).allMatches(manifest).map((m) => m.group(1)!).toSet();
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
    final rows = RegExp(
      r'^\| `(READ_[A-Z_]+)` \|(.*)\|$',
      multiLine: true,
    ).allMatches(doc).toList();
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

  test('every ARB file has the words of the policy health line', () {
    final files = Directory('lib/l10n')
        .listSync()
        .map((f) => f.uri.pathSegments.last)
        .where((n) => n.startsWith('app_') && n.endsWith('.arb'))
        .map((n) => n.substring(4, n.length - 4))
        .toSet();
    expect(files, _policyArbs.keys.toSet());
  });

  for (final entry in _policyArbs.entries) {
    test('privacy policy health line of ${entry.key} names what is read', () {
      final arb =
          jsonDecode(_read('lib/l10n/app_${entry.key}.arb'))
              as Map<String, dynamic>;
      final line = arb['legalPrivacyS1P4'] as String;
      final source = arb['healthSourceAndroid'] as String;
      final at = line.indexOf(source);
      expect(at, isNot(-1), reason: 'the line names $source');
      // The first sentence is what the person types in; the sentences from
      // the one naming the source on are what the app reads from it.
      final breaks = RegExp(r'[.。।]').allMatches(line.substring(0, at));
      expect(breaks, isNotEmpty, reason: 'own entries come first');
      final read = line.substring(breaks.last.end).toLowerCase();
      final words = _policyReadWords[entry.value]!;
      for (final t in [...healthSyncTypes, #period]) {
        final word = words[t];
        expect(word, isNotNull, reason: '$t has no word in ${entry.value}');
        expect(read, contains(word!.toLowerCase()), reason: '$t');
      }
      final unread = [
        ..._unreadWords[_unreadWordsLanguage[entry.value]]!,
        _policyVitalWord[entry.value]!,
      ];
      for (final word in unread) {
        expect(read, isNot(contains(word.toLowerCase())), reason: word);
      }
    });
  }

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
