// LIFE-019 life_strings dilim 3a (Sağlık ayrıntı): `life_strings_health_detail.dart`
// metinleri ARB'de (`saglikDetayStrings*`). Yalnız anahtar taşınır: TR/EN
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
import 'package:lifeos/shared/design/life_strings_health_detail.dart';

import 'translated_texts_helper.dart';

/// 17 ARB dosyası (14 ürün dili + es/pt/zh türetilmiş takma adlar).
const _allTags = [
  'en', 'tr', 'es', 'es_419', 'pt', 'pt_BR', 'zh', 'zh_Hans', //
  'de', 'fr', 'ja', 'ar', 'it', 'ko', 'id', 'pl', 'hi',
];

/// Eski `LifeStringsHealthDetail` sabitleri (TR, EN), ARB biçiminde
/// (yer tutucular `{ad}`): ARB değerleri bunlarla birebir.
const _old = <String, (String, String)>{
  'saglikDetayStringsBloodLastTest': (
    'Son tahlil · {date}',
    'Latest test · {date}',
  ),
  'saglikDetayStringsBloodValuesWord': ('değer', 'values'),
  'saglikDetayStringsBloodReference': (
    'referans {low}–{high} {unit}',
    'reference {low}–{high} {unit}',
  ),
  'saglikDetayStringsThisValue': ('Bu değer', 'This value'),
  'saglikDetayStringsConsultTag': ('Doktora danış', 'Talk to a doctor'),
  'saglikDetayStringsRecoveryToday': ('Toparlanma · bugün', 'Recovery · today'),
  'saglikDetayStringsFactors': ('Etkenler', 'Factors'),
  'saglikDetayStringsRecoveryEmptyBody': (
    'Uyku, HRV ya da nabız verisi eklendiğinde toparlanma burada görünür.',
    'Recovery appears here once sleep, HRV or heart-rate data is available.',
  ),
  'saglikDetayStringsStressDailyEmpty': (
    'Henüz stres kaydı yok.',
    'No stress entries yet.',
  ),
  'saglikDetayStringsAnalysisHeroLabel': (
    'Analiz · son durum',
    'Analysis · latest',
  ),
  'saglikDetayStringsAnalysisHeroCaption': (
    '{perf} performans · {def} beslenme ve metabolik',
    '{perf} performance · {def} nutrition and metabolic',
  ),
  'saglikDetayStringsAnalysisCountWord': ('içgörü', 'insights'),
  'saglikDetayStringsSeverityAlert': ('Uyarı', 'Alert'),
  'saglikDetayStringsSeverityWarning': ('Dikkat', 'Attention'),
  'saglikDetayStringsSeverityNudge': ('Öneri', 'Suggestion'),
  'saglikDetayStringsSeverityInfo': ('Bilgi', 'Info'),
  'saglikDetayStringsProgramTrainingTab': ('Antrenman', 'Training'),
  'saglikDetayStringsProgramNutritionTab': ('Beslenme', 'Nutrition'),
  'saglikDetayStringsProgramMedsTab': ('İlaç', 'Meds'),
  'saglikDetayStringsProgramRoutineTab': ('Rutin', 'Routine'),
  'saglikDetayStringsProgramReadOnlyNote': (
    'Bu ekran kayıtlı programını gösterir. Programı sohbetle değiştirme özelliği yakında geliyor.',
    'This screen shows your saved program. Changing it by chat is coming soon.',
  ),
  'saglikDetayStringsProgramActive': ('Etkin', 'Active'),
  'saglikDetayStringsProgramPaused': ('Duraklatıldı', 'Paused'),
};

/// Yer tutuculu anahtarlar ve tipleri (ARB şablonundaki `placeholders`).
const _placeholders = <String, Map<String, String>>{
  'saglikDetayStringsBloodLastTest': {'date': 'String'},
  'saglikDetayStringsBloodReference': {
    'low': 'String',
    'high': 'String',
    'unit': 'String',
  },
  'saglikDetayStringsAnalysisHeroCaption': {'perf': 'int', 'def': 'int'},
};

/// Getter → ARB anahtarı; getter adları taşımadan önceki adlardır. Yer
/// tutuculu getter'lar sabit örnek değerle çağrılır; beklenen metin
/// [_fill] ile aynı değerleri koyar.
Map<String, String> _getters(LifeStrings s) => {
  'saglikDetayStringsBloodLastTest': s.bloodLastTest('14.03.2026'),
  'saglikDetayStringsBloodValuesWord': s.bloodValuesWord,
  'saglikDetayStringsBloodReference': s.bloodReference('70', '100', 'mg/dL'),
  'saglikDetayStringsThisValue': s.thisValue,
  'saglikDetayStringsConsultTag': s.consultTag,
  'saglikDetayStringsRecoveryToday': s.recoveryToday,
  'saglikDetayStringsFactors': s.factors,
  'saglikDetayStringsRecoveryEmptyBody': s.recoveryEmptyBody,
  'saglikDetayStringsStressDailyEmpty': s.stressDailyEmpty,
  'saglikDetayStringsAnalysisHeroLabel': s.analysisHeroLabel,
  'saglikDetayStringsAnalysisHeroCaption': s.analysisHeroCaption(3, 2),
  'saglikDetayStringsAnalysisCountWord': s.analysisCountWord,
  'saglikDetayStringsSeverityAlert': s.severityAlert,
  'saglikDetayStringsSeverityWarning': s.severityWarning,
  'saglikDetayStringsSeverityNudge': s.severityNudge,
  'saglikDetayStringsSeverityInfo': s.severityInfo,
  'saglikDetayStringsProgramTrainingTab': s.programTrainingTab,
  'saglikDetayStringsProgramNutritionTab': s.programNutritionTab,
  'saglikDetayStringsProgramMedsTab': s.programMedsTab,
  'saglikDetayStringsProgramRoutineTab': s.programRoutineTab,
  'saglikDetayStringsProgramReadOnlyNote': s.programReadOnlyNote,
  'saglikDetayStringsProgramActive': s.programActive,
  'saglikDetayStringsProgramPaused': s.programPaused,
};

/// [_getters]'taki örnek değerleri yer tutuculara koyar.
String _fill(String key, String text) => switch (key) {
  'saglikDetayStringsBloodLastTest' => text.replaceAll('{date}', '14.03.2026'),
  'saglikDetayStringsBloodReference' =>
    text
        .replaceAll('{low}', '70')
        .replaceAll('{high}', '100')
        .replaceAll('{unit}', 'mg/dL'),
  'saglikDetayStringsAnalysisHeroCaption' =>
    text.replaceAll('{perf}', '3').replaceAll('{def}', '2'),
  _ => text,
};

Map<String, dynamic> _arb(String tag) =>
    jsonDecode(File('lib/l10n/app_$tag.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final arbs = {for (final t in _allTags) t: _arb(t)};
  final en = arbs['en']!;

  test('every saglikDetayStrings key of this slice is in the template with a '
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
      'lib/shared/design/life_strings_health_detail.dart',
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
                    Text(g['saglikDetayStringsBloodValuesWord']!),
                    Text(g['saglikDetayStringsBloodLastTest']!),
                  ],
                ),
              );
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      String o(String k) => _fill(k, col == 0 ? _old[k]!.$1 : _old[k]!.$2);
      expect(find.text(o('saglikDetayStringsBloodValuesWord')), findsOneWidget);
      expect(find.text(o('saglikDetayStringsBloodLastTest')), findsOneWidget);
    });
  }
}
