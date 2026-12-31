// LIFE-019 life_strings dilim 3b (Sağlık ön ekranları): `life_strings_saglik.dart`
// metinleri ARB'de (`saglikStrings*`). Yalnız anahtar taşınır: TR/EN
// değerleri eski sabitlerle birebir, öbür 15 ARB'de değer İngilizce kalır
// (çeviri ayrı geçiştir; o geçiş bu dosyadaki "English until translated"
// beklentisini bilinçli olarak değiştirir). Getter adları korunur, ekranlar
// aynı metni gösterir.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_de.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_saglik.dart';

import 'translated_texts_helper.dart';

/// 17 ARB dosyası (14 ürün dili + es/pt/zh türetilmiş takma adlar).
const _allTags = [
  'en', 'tr', 'es', 'es_419', 'pt', 'pt_BR', 'zh', 'zh_Hans', //
  'de', 'fr', 'ja', 'ar', 'it', 'ko', 'id', 'pl', 'hi',
];

/// Eski `LifeStringsSaglik` sabitleri (TR, EN), ARB biçiminde
/// (yer tutucular `{ad}`): ARB değerleri bunlarla birebir.
const _old = <String, (String, String)>{
  'saglikStringsSleepDetail': ('Uyku ayrıntısı', 'Sleep details'),
  'saglikStringsWeek': ('Hafta', 'Week'),
  'saglikStringsMonth': ('Ay', 'Month'),
  'saglikStringsSleepAvgLabel': (
    'Son {days} gece · ortalama',
    'Last {days} nights · average',
  ),
  'saglikStringsSleepBest': ('En iyi', 'Best'),
  'saglikStringsSleepShortest': ('En kısa', 'Shortest'),
  'saglikStringsSleepChartTitle': ('Son {days} gece', 'Last {days} nights'),
  'saglikStringsSleepTarget7': ('hedef 7 sa', 'target 7 h'),
  'saglikStringsLastNight': ('Dün gece', 'Last night'),
  'saglikStringsSleepTotal': ('Toplam uyku', 'Time asleep'),
  'saglikStringsSleepInBed': ('Yatakta', 'In bed'),
  'saglikStringsSleepAwake': ('Uyanık', 'Awake'),
  'saglikStringsLastRecordOf': (
    'Son kayıt · {day}.{month}',
    'Last record · {month}/{day}',
  ),
  'saglikStringsSleepEfficiency': ('Verimlilik', 'Efficiency'),
  'saglikStringsSleepEmpty': (
    'Henüz uyku kaydı yok. Sohbette söyleyebilirsin.',
    'No sleep records yet. You can tell the chat.',
  ),
  'saglikStringsSleepInsightBelow': (
    'Bu dönemde ortalama uykun hedefin %{pct} altında.',
    'Your average sleep this period is {pct}% below your target.',
  ),
  'saglikStringsSleepInsightMeets': (
    '{nights} kayıtlı gecenin ortalaması hedefinde ya da üzerinde.',
    'The average of {nights} recorded nights is at or above your target.',
  ),
  'saglikStringsHourUnit': ('sa', 'h'),
  'saglikStringsMinUnit': ('dk', 'min'),
  'saglikStringsNoData': ('Henüz veri yok.', 'No data yet.'),
  'saglikStringsStressFactors': ('Etkenler', 'Factors'),
  'saglikStringsStressNoInputsNote': (
    'Skor yalnız cihazdan ve kayıtlardan gelen verilerle hesaplanır; eksik etkenler varsayılan değerle sayılır.',
    'The score uses data from your device and records only; missing factors count with a default value.',
  ),
  'saglikStringsMedsTaken': ('Alındı', 'Taken'),
  'saglikStringsMedsPending': ('Bekliyor', 'Pending'),
  'saglikStringsMedsEmpty': (
    'Bugün için ilaç ya da takviye planı yok.',
    'No medication or supplement plan for today.',
  ),
  'saglikStringsMealsEmpty': (
    'Bugün için öğün planı yok.',
    'No meal plan for today.',
  ),
  'saglikStringsWaterToday': ('Su · bugün', 'Water · today'),
  'saglikStringsWaterEmpty': (
    'Bugün henüz su kaydı yok.',
    'No water records for today yet.',
  ),
  'saglikStringsWaterLogs': ('Bugünün kayıtları', 'Today\'s records'),
  'saglikStringsWaterGoal': ('Hedef {ml} ml', 'Goal {ml} ml'),
  'saglikStringsWorkoutRest': ('Bugün dinlenme günü.', 'Today is a rest day.'),
  'saglikStringsProgramToday': ('Bugünün programı', 'Today\'s program'),
  'saglikStringsCardioEmpty': (
    'Bugün için kardiyo planı yok.',
    'No cardio plan for today.',
  ),
  'saglikStringsStretchEmpty': (
    'Bugün için esneme planı yok.',
    'No stretch plan for today.',
  ),
  'saglikStringsDone': ('Tamam', 'Done'),
};

/// Yer tutuculu anahtarlar ve tipleri (ARB şablonundaki `placeholders`).
const _placeholders = <String, Map<String, String>>{
  'saglikStringsSleepAvgLabel': {'days': 'int'},
  'saglikStringsSleepChartTitle': {'days': 'int'},
  'saglikStringsLastRecordOf': {'day': 'int', 'month': 'int'},
  'saglikStringsSleepInsightBelow': {'pct': 'int'},
  'saglikStringsSleepInsightMeets': {'nights': 'int'},
  'saglikStringsWaterGoal': {'ml': 'int'},
};

/// Getter → ARB anahtarı; getter adları taşımadan önceki adlardır. Yer
/// tutuculu getter'lar sabit örnek değerle çağrılır; beklenen metin
/// [_fill] ile aynı değerleri koyar.
Map<String, String> _getters(LifeStrings s) => {
  'saglikStringsSleepDetail': s.sleepDetail,
  'saglikStringsWeek': s.week,
  'saglikStringsMonth': s.month,
  'saglikStringsSleepAvgLabel': s.sleepAvgLabel(7),
  'saglikStringsSleepBest': s.sleepBest,
  'saglikStringsSleepShortest': s.sleepShortest,
  'saglikStringsSleepChartTitle': s.sleepChartTitle(7),
  'saglikStringsSleepTarget7': s.sleepTarget7,
  'saglikStringsLastNight': s.lastNight,
  'saglikStringsSleepTotal': s.sleepTotal,
  'saglikStringsSleepInBed': s.sleepInBed,
  'saglikStringsSleepAwake': s.sleepAwake,
  'saglikStringsLastRecordOf': s.lastRecordOf(14, 3),
  'saglikStringsSleepEfficiency': s.sleepEfficiency,
  'saglikStringsSleepEmpty': s.sleepEmpty,
  'saglikStringsSleepInsightBelow': s.sleepInsightBelow(12),
  'saglikStringsSleepInsightMeets': s.sleepInsightMeets(5),
  'saglikStringsHourUnit': s.hourUnit,
  'saglikStringsMinUnit': s.minUnit,
  'saglikStringsNoData': s.noData,
  'saglikStringsStressFactors': s.stressFactors,
  'saglikStringsStressNoInputsNote': s.stressNoInputsNote,
  'saglikStringsMedsTaken': s.medsTaken,
  'saglikStringsMedsPending': s.medsPending,
  'saglikStringsMedsEmpty': s.medsEmpty,
  'saglikStringsMealsEmpty': s.mealsEmpty,
  'saglikStringsWaterToday': s.waterToday,
  'saglikStringsWaterEmpty': s.waterEmpty,
  'saglikStringsWaterLogs': s.waterLogs,
  'saglikStringsWaterGoal': s.waterGoal(2500),
  'saglikStringsWorkoutRest': s.workoutRest,
  'saglikStringsProgramToday': s.programToday,
  'saglikStringsCardioEmpty': s.cardioEmpty,
  'saglikStringsStretchEmpty': s.stretchEmpty,
  'saglikStringsDone': s.done,
};

/// [_getters]'taki örnek değerleri yer tutuculara koyar.
String _fill(String key, String text) => switch (key) {
  'saglikStringsSleepAvgLabel' => text.replaceAll('{days}', '7'),
  'saglikStringsSleepChartTitle' => text.replaceAll('{days}', '7'),
  'saglikStringsLastRecordOf' =>
    text.replaceAll('{day}', '14').replaceAll('{month}', '3'),
  'saglikStringsSleepInsightBelow' => text.replaceAll('{pct}', '12'),
  'saglikStringsSleepInsightMeets' => text.replaceAll('{nights}', '5'),
  'saglikStringsWaterGoal' => text.replaceAll('{ml}', '2500'),
  _ => text,
};

Map<String, dynamic> _arb(String tag) =>
    jsonDecode(File('lib/l10n/app_$tag.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final arbs = {for (final t in _allTags) t: _arb(t)};
  final en = arbs['en']!;

  test('every saglikStrings key of this slice is in the template with a '
      'description', () {
    final keys = en.keys.where(_old.containsKey).toSet();
    expect(keys, _old.keys.toSet());
    for (final k in keys) {
      expect((en['@$k'] as Map?)?['description'], isNotNull, reason: k);
    }
  });

  test('placeholder keys declare their placeholders in the template', () {
    for (final e in _placeholders.entries) {
      final meta = en['@${e.key}'] as Map<String, dynamic>;
      final ph = meta['placeholders'] as Map<String, dynamic>;
      expect(ph.keys.toSet(), e.value.keys.toSet(), reason: e.key);
      for (final p in e.value.entries) {
        expect(
          (ph[p.key] as Map)['type'],
          p.value,
          reason: '${e.key}/${p.key}',
        );
      }
    }
  });

  test('every key is non-empty in all 17 ARB files', () {
    for (final tag in _allTags) {
      for (final k in _old.keys) {
        final v = arbs[tag]![k];
        expect(v, isA<String>(), reason: '$tag/$k missing');
        expect((v as String).trim(), isNotEmpty, reason: '$tag/$k empty');
      }
    }
  });

  test('tr/en ARB values equal the old constants', () {
    for (final e in _old.entries) {
      expect(
        otherForm(arbs['tr']![e.key] as String),
        e.value.$1,
        reason: e.key,
      );
      expect(
        otherForm(arbs['en']![e.key] as String),
        e.value.$2,
        reason: e.key,
      );
    }
  });

  test('other languages carry their own translation', () {
    expectOtherLanguagesTranslated(arbs, _old.keys);
  });

  test('wrapper getters return the old TR/EN text', () {
    final tr = _getters(const LifeStrings(true));
    final enS = _getters(const LifeStrings(false));
    for (final e in _old.entries) {
      expect(tr[e.key], _fill(e.key, e.value.$1), reason: e.key);
      expect(enS[e.key], _fill(e.key, e.value.$2), reason: e.key);
    }
  });

  test('wrapper reads the given localization (generated l10n)', () {
    final de = _getters(LifeStrings(false, AppLocalizationsDe()));
    // Bayrak EN derken verilen TR yerelleştirmesi kazanır: `loc` yolu gerçek.
    final trLoc = _getters(LifeStrings(false, AppLocalizationsTr()));
    for (final k in _old.keys) {
      expect(de[k], _fill(k, otherForm(arbs['de']![k] as String)), reason: k);
      expect(trLoc[k], _fill(k, _old[k]!.$1), reason: k);
    }
  });

  test('this string file no longer carries a TR/EN selector', () {
    final src = File(
      'lib/shared/design/life_strings_saglik.dart',
    ).readAsStringSync();
    expect(src.contains(RegExp(r'\btr\s*\?')), isFalse);
  });

  for (final (code, col) in [('tr', 0), ('en', 1)]) {
    testWidgets('a screen shows the same text in $code', (t) async {
      await t.pumpWidget(
        MaterialApp(
          locale: Locale(code),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              final s = LifeStrings.of(context);
              final g = _getters(s);
              return Scaffold(
                body: ListView(
                  children: [
                    Text(g['saglikStringsSleepDetail']!),
                    Text(g['saglikStringsSleepAvgLabel']!),
                  ],
                ),
              );
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      String o(String k) => _fill(k, col == 0 ? _old[k]!.$1 : _old[k]!.$2);
      expect(find.text(o('saglikStringsSleepDetail')), findsOneWidget);
      expect(find.text(o('saglikStringsSleepAvgLabel')), findsOneWidget);
    });
  }
}
