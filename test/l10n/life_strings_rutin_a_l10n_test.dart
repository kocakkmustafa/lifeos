// LIFE-019 life_strings dilim 5a (Rutin, "Rutinlerim" ve "Rutin içgörüleri"):
// `life_strings_rutin.dart` metinlerinin ilk iki bölümü ARB'de
// (`rutinStrings*`, 27 anahtar). Yalnız anahtar taşınır: TR/EN değerleri eski
// sabitlerle birebir, öbür 15 ARB'de değer İngilizce kalır (çeviri ayrı
// geçiştir). Getter adları korunur; `rutinPct` biçimleyicisi `tr` ile kalır ve
// ARB'ye `{pct}` String yer tutucusu olarak girer (TR `%62`, EN `62%`).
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
  'rutinStringsRoutinesTitle': ('Rutinlerim', 'My routines'),
  'rutinStringsRoutineScreenTitle': ('Rutin', 'Routine'),
  'rutinStringsRoutinesTodayLabel': ('Bugün', 'Today'),
  'rutinStringsRoutinesTodayCaption': (
    'rutin tamamlandı',
    'routines completed',
  ),
  'rutinStringsRoutinesTodayNoRoutine': (
    'Bugün için rutin yok',
    'No routines for today',
  ),
  'rutinStringsRoutineDoneToday': ('Bugün tamam', 'Done today'),
  'rutinStringsRoutineWaitingToday': ('Bugün bekliyor', 'Waiting today'),
  'rutinStringsRoutineLast7': ('son 7 gün {pct}', 'last 7 days {pct}'),
  'rutinStringsRoutineMarkDone': ('Bugün tamamla', 'Complete today'),
  'rutinStringsRoutineMarkDoneFor': (
    '{name} rutinini bugün tamamla',
    'Complete {name} today',
  ),
  'rutinStringsRoutineMarkedDone': ('Tamamlandı', 'Completed'),
  'rutinStringsRoutinesInsightsLink': ('Rutin içgörüleri', 'Routine insights'),
  'rutinStringsRoutinesEmptyTitle': ('Henüz rutin yok', 'No routines yet'),
  'rutinStringsRoutinesEmptyBody': (
    'Kayıtlı bir rutinin yok. Rutinlerin oluştuğunda burada listelenir.',
    'You have no saved routines. They will be listed here once they exist.',
  ),
  'rutinStringsRoutinesCountSuffix': ('rutin', 'routines'),
  'rutinStringsInsightsTitle': ('Rutin içgörüleri', 'Routine insights'),
  'rutinStringsInsightsConsistency': ('Tutarlılık', 'Consistency'),
  'rutinStringsInsightsConsistencyCaption': (
    'son 30 gün, rutin başına ortalama',
    'last 30 days, average per routine',
  ),
  'rutinStringsInsightsStatActive': ('Aktif rutin', 'Active routines'),
  'rutinStringsInsightsStatLast30': ('Son 30 gün', 'Last 30 days'),
  'rutinStringsInsightsStatTotal': ('Toplam', 'Total'),
  'rutinStringsInsightTop': (
    'Son 30 günde en çok tamamladığın rutin: {name} ({n} gün).',
    'Your most completed routine in the last 30 days: {name} ({n} days).',
  ),
  'rutinStringsInsightWeekday': (
    'En çok tamamlama yaptığın gün: {day}.',
    'Your strongest weekday: {day}.',
  ),
  'rutinStringsInsightsModulesTitle': ('Alanlara göre', 'By area'),
  'rutinStringsInsightsModuleValue': (
    '{count} tamamlama · {pct}',
    '{count} completions · {pct}',
  ),
  'rutinStringsInsightsHealthTitle': ('Sağlık verisi', 'Health data'),
};

/// Yer tutuculu anahtarlar ve tipleri (ARB şablonundaki `placeholders`).
const _placeholders = <String, Map<String, String>>{
  'rutinStringsRoutineLast7': {'pct': 'String'},
  'rutinStringsRoutineMarkDoneFor': {'name': 'String'},
  'rutinStringsInsightTop': {'name': 'String', 'n': 'int'},
  'rutinStringsInsightWeekday': {'day': 'String'},
  'rutinStringsInsightsModuleValue': {'count': 'int', 'pct': 'String'},
};

/// Getter → ARB anahtarı; getter adları taşımadan önceki adlardır. Yer
/// tutuculu getter'lar sabit örnek değerle çağrılır; beklenen metin
/// [_fill] ile aynı değerleri koyar.
Map<String, String> _getters(LifeStrings s) => {
  'rutinStringsRoutinesTitle': s.routinesTitle,
  'rutinStringsRoutineScreenTitle': s.routineScreenTitle,
  'rutinStringsRoutinesTodayLabel': s.routinesTodayLabel,
  'rutinStringsRoutinesTodayCaption': s.routinesTodayCaption,
  'rutinStringsRoutinesTodayNoRoutine': s.routinesTodayNoRoutine,
  'rutinStringsRoutineDoneToday': s.routineDoneToday,
  'rutinStringsRoutineWaitingToday': s.routineWaitingToday,
  'rutinStringsRoutineLast7': s.routineLast7(0.62),
  'rutinStringsRoutineMarkDone': s.routineMarkDone,
  'rutinStringsRoutineMarkDoneFor': s.routineMarkDoneFor('Yoga'),
  'rutinStringsRoutineMarkedDone': s.routineMarkedDone,
  'rutinStringsRoutinesInsightsLink': s.routinesInsightsLink,
  'rutinStringsRoutinesEmptyTitle': s.routinesEmptyTitle,
  'rutinStringsRoutinesEmptyBody': s.routinesEmptyBody,
  'rutinStringsRoutinesCountSuffix': s.routinesCountSuffix,
  'rutinStringsInsightsTitle': s.insightsTitle,
  'rutinStringsInsightsConsistency': s.insightsConsistency,
  'rutinStringsInsightsConsistencyCaption': s.insightsConsistencyCaption,
  'rutinStringsInsightsStatActive': s.insightsStatActive,
  'rutinStringsInsightsStatLast30': s.insightsStatLast30,
  'rutinStringsInsightsStatTotal': s.insightsStatTotal,
  'rutinStringsInsightTop': s.insightTop('Yoga', 12),
  'rutinStringsInsightWeekday': s.insightWeekday('Salı'),
  'rutinStringsInsightsModulesTitle': s.insightsModulesTitle,
  'rutinStringsInsightsModuleValue': s.insightsModuleValue(7, 0.62),
  'rutinStringsInsightsHealthTitle': s.insightsHealthTitle,
};

/// [_getters]'taki örnek değerleri yer tutuculara koyar; yüzde biçimi
/// (`rutinPct`) TR `%62`, EN `62%`.
String _fill(String text, {required bool tr, String? pct}) => text
    .replaceAll('{pct}', pct ?? (tr ? '%62' : '62%'))
    .replaceAll('{name}', 'Yoga')
    .replaceAll('{n}', '12')
    .replaceAll('{day}', 'Salı')
    .replaceAll('{count}', '7');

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
    expect(keys.length, 26);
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
      expect(tr[e.key], _fill(e.value.$1, tr: true), reason: e.key);
      expect(enS[e.key], _fill(e.value.$2, tr: false), reason: e.key);
    }
  });

  test('rutinPct follows the percent rule of the app language', () {
    final de = LifeStrings(false, AppLocalizationsDe());
    expect(de.rutinPct(0.62), '62\u00A0%');
    expect(de.rutinPct(double.nan), '0\u00A0%');
    expect(de.rutinPctOf100(62), '62\u00A0%');
  });

  test('rutinPct keeps the TR %62 / EN 62% format', () {
    expect(const LifeStrings(true).routineLast7(0.62), 'son 7 gün %62');
    expect(const LifeStrings(false).routineLast7(0.62), 'last 7 days 62%');
    expect(
      const LifeStrings(true).insightsModuleValue(7, 0.62),
      '7 tamamlama · %62',
    );
    expect(
      const LifeStrings(false).insightsModuleValue(7, 0.62),
      '7 completions · 62%',
    );
  });

  test('wrapper reads the given localization (generated l10n)', () {
    final de = _getters(LifeStrings(false, AppLocalizationsDe()));
    final trLoc = _getters(LifeStrings(true, AppLocalizationsTr()));
    for (final k in _old.keys) {
      // German writes the percent sign after a no-break space (CLDR), not `62%`.
      expect(
        de[k],
        _fill(otherForm(arbs['de']![k] as String), tr: false, pct: '62\u00A0%'),
        reason: k,
      );
      expect(trLoc[k], _fill(_old[k]!.$1, tr: true), reason: k);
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
                    Text(g['rutinStringsRoutinesTitle']!),
                    Text(g['rutinStringsRoutineLast7']!),
                    Text(g['rutinStringsInsightsModuleValue']!),
                  ],
                ),
              );
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      String o(String k) =>
          _fill(col == 0 ? _old[k]!.$1 : _old[k]!.$2, tr: col == 0);
      expect(find.text(o('rutinStringsRoutinesTitle')), findsOneWidget);
      expect(find.text(o('rutinStringsRoutineLast7')), findsOneWidget);
      expect(find.text(o('rutinStringsInsightsModuleValue')), findsOneWidget);
    });
  }
}
