// LIFE-019 life_strings dilim 5b (Rutin, "Rutin ayrıntısı"):
// `life_strings_rutin.dart` metinlerinin son bölümü ARB'de (`rutinStrings*`,
// 30 anahtar). Yalnız anahtar taşınır: TR/EN değerleri eski sabitlerle
// birebir, öbür 15 ARB'de değer İngilizce kalır (çeviri ayrı geçiştir). Getter
// adları korunur; ekranlar aynı metni gösterir. `_r` yardımcısı bu dilimde
// kullanılmaz olduğu için silindi.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_de.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_rutin.dart';

import 'translated_texts_helper.dart';

/// 17 ARB dosyası (14 ürün dili + es/pt/zh türetilmiş takma adlar).
const _allTags = [
  'en', 'tr', 'es', 'es_419', 'pt', 'pt_BR', 'zh', 'zh_Hans', //
  'de', 'fr', 'ja', 'ar', 'it', 'ko', 'id', 'pl', 'hi',
];

/// Eski `LifeStringsRutin` sabitleri (TR, EN), ARB biçiminde
/// (yer tutucular `{ad}`): ARB değerleri bunlarla birebir.
const _old = <String, (String, String)>{
  'rutinStringsRoutineStreakCaption': ('günlük seri', 'day streak'),
  'rutinStringsRoutineLongest': ('En uzun', 'Longest'),
  'rutinStringsRoutineStrength': ('Alışkanlık gücü', 'Habit strength'),
  'rutinStringsRoutineLast30': ('Son 30 gün', 'Last 30 days'),
  'rutinStringsRoutineDaysShort': ('{n} gün', '{n} d'),
  'rutinStringsRoutineFreezeNote': (
    'Esnek gün kullanıldı, seri sürüyor.',
    'A grace day was used; the streak continues.',
  ),
  'rutinStringsRoutineTodayTitle': ('Bugün', 'Today'),
  'rutinStringsRoutineDetailsTitle': ('Ayrıntılar', 'Details'),
  'rutinStringsRoutineKvArea': ('Alan', 'Area'),
  'rutinStringsRoutineKvFrequency': ('Sıklık', 'Frequency'),
  'rutinStringsRoutineKvStreakType': ('Seri türü', 'Streak type'),
  'rutinStringsRoutineKvCritical': ('Önemli', 'Important'),
  'rutinStringsRoutineKvReminder': ('Hatırlatma', 'Reminder'),
  'rutinStringsRoutineKvTracking': ('Takip', 'Tracking'),
  'rutinStringsRoutineKvIdentity': ('Kimlik cümlesi', 'Identity statement'),
  'rutinStringsRoutineKvTemplate': ('Şablon kaynağı', 'Template source'),
  'rutinStringsRoutineYes': ('Evet', 'Yes'),
  'rutinStringsHeatmapTitle': ('Son 12 hafta', 'Last 12 weeks'),
  'rutinStringsHeatmapLegendDone': ('Tamam', 'Done'),
  'rutinStringsHeatmapLegendSkipped': ('Atlandı', 'Skipped'),
  'rutinStringsHeatmapLegendNone': ('Kayıt yok', 'No record'),
  'rutinStringsHeatmapSummary': (
    'Son 12 haftada {done} gün tamam, {skipped} gün atlandı.',
    'In the last 12 weeks: {done} days done, {skipped} skipped.',
  ),
  'rutinStringsHeatmapStateDone': ('tamam', 'done'),
  'rutinStringsHeatmapStateSkipped': ('atlandı', 'skipped'),
  'rutinStringsHeatmapStateNone': ('kayıt yok', 'no record'),
  'rutinStringsWeeklyTitle': ('Haftalık tamamlama', 'Weekly completion'),
  'rutinStringsWeeklyChartLabel': (
    'Haftalık tamamlanan gün sayısı: {list}',
    'Days done per week: {list}',
  ),
  'rutinStringsWeeklySummary': (
    'Son 12 haftada toplam {total} gün tamam. En yüksek hafta: {best} gün.',
    '{total} days done in 12 weeks. Best week: {best} days.',
  ),
  'rutinStringsWeeklyEmpty': (
    'Bu dönemde tamamlanan gün yok.',
    'No completed days in this period.',
  ),
  'rutinStringsRoutineNotesTitle': ('Notlar', 'Notes'),
};

/// Yer tutuculu anahtarlar ve tipleri (ARB şablonundaki `placeholders`).
const _placeholders = <String, Map<String, String>>{
  'rutinStringsRoutineDaysShort': {'n': 'int'},
  'rutinStringsHeatmapSummary': {'done': 'int', 'skipped': 'int'},
  'rutinStringsWeeklyChartLabel': {'list': 'String'},
  'rutinStringsWeeklySummary': {'total': 'int', 'best': 'int'},
};

/// Getter → ARB anahtarı; getter adları taşımadan önceki adlardır. Yer
/// tutuculu getter'lar sabit örnek değerle çağrılır; beklenen metin
/// [_fill] ile aynı değerleri koyar.
Map<String, String> _getters(LifeStrings s) => {
  'rutinStringsRoutineStreakCaption': s.routineStreakCaption,
  'rutinStringsRoutineLongest': s.routineLongest,
  'rutinStringsRoutineStrength': s.routineStrength,
  'rutinStringsRoutineLast30': s.routineLast30,
  'rutinStringsRoutineDaysShort': s.routineDaysShort(5),
  'rutinStringsRoutineFreezeNote': s.routineFreezeNote,
  'rutinStringsRoutineTodayTitle': s.routineTodayTitle,
  'rutinStringsRoutineDetailsTitle': s.routineDetailsTitle,
  'rutinStringsRoutineKvArea': s.routineKvArea,
  'rutinStringsRoutineKvFrequency': s.routineKvFrequency,
  'rutinStringsRoutineKvStreakType': s.routineKvStreakType,
  'rutinStringsRoutineKvCritical': s.routineKvCritical,
  'rutinStringsRoutineKvReminder': s.routineKvReminder,
  'rutinStringsRoutineKvTracking': s.routineKvTracking,
  'rutinStringsRoutineKvIdentity': s.routineKvIdentity,
  'rutinStringsRoutineKvTemplate': s.routineKvTemplate,
  'rutinStringsRoutineYes': s.routineYes,
  'rutinStringsHeatmapTitle': s.heatmapTitle,
  'rutinStringsHeatmapLegendDone': s.heatmapLegendDone,
  'rutinStringsHeatmapLegendSkipped': s.heatmapLegendSkipped,
  'rutinStringsHeatmapLegendNone': s.heatmapLegendNone,
  'rutinStringsHeatmapSummary': s.heatmapSummary(40, 6),
  'rutinStringsHeatmapStateDone': s.heatmapStateDone,
  'rutinStringsHeatmapStateSkipped': s.heatmapStateSkipped,
  'rutinStringsHeatmapStateNone': s.heatmapStateNone,
  'rutinStringsWeeklyTitle': s.weeklyTitle,
  'rutinStringsWeeklyChartLabel': s.weeklyChartLabel('1, 2, 3'),
  'rutinStringsWeeklySummary': s.weeklySummary(30, 9),
  'rutinStringsWeeklyEmpty': s.weeklyEmpty,
  'rutinStringsRoutineNotesTitle': s.routineNotesTitle,
};

/// [_getters]'taki örnek değerleri yer tutuculara koyar.
String _fill(String text) => text
    .replaceAll('{n}', '5')
    .replaceAll('{done}', '40')
    .replaceAll('{skipped}', '6')
    .replaceAll('{list}', '1, 2, 3')
    .replaceAll('{total}', '30')
    .replaceAll('{best}', '9');

Map<String, dynamic> _arb(String tag) =>
    jsonDecode(File('lib/l10n/app_$tag.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final arbs = {for (final t in _allTags) t: _arb(t)};
  final en = arbs['en']!;

  test('every rutinStrings key of this slice is in the template with a '
      'description', () {
    final keys = en.keys.where(_old.containsKey).toSet();
    expect(keys, _old.keys.toSet());
    expect(keys.length, 30);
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
      expect(tr[e.key], _fill(e.value.$1), reason: e.key);
      expect(enS[e.key], _fill(e.value.$2), reason: e.key);
    }
  });

  test('wrapper reads the given localization (generated l10n)', () {
    final de = _getters(LifeStrings(false, AppLocalizationsDe()));
    final trLoc = _getters(LifeStrings(true, AppLocalizationsTr()));
    for (final k in _old.keys) {
      expect(de[k], _fill(otherForm(arbs['de']![k] as String)), reason: k);
      expect(trLoc[k], _fill(_old[k]!.$1), reason: k);
    }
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
                    Text(g['rutinStringsHeatmapTitle']!),
                    Text(g['rutinStringsHeatmapSummary']!),
                    Text(g['rutinStringsWeeklySummary']!),
                  ],
                ),
              );
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      String o(String k) => _fill(col == 0 ? _old[k]!.$1 : _old[k]!.$2);
      expect(find.text(o('rutinStringsHeatmapTitle')), findsOneWidget);
      expect(find.text(o('rutinStringsHeatmapSummary')), findsOneWidget);
      expect(find.text(o('rutinStringsWeeklySummary')), findsOneWidget);
    });
  }
}
