// LIFE-019 life_strings dilim 4a (Sağlık, ana ekran + ortak): `life_strings_health.dart`
// metinlerinin ilk yarısı (dosya başından `bloodworkLink`e) ARB'de
// (`healthStrings*`). Yalnız anahtar taşınır: TR/EN değerleri eski sabitlerle
// birebir, öbür 15 ARB'de değer İngilizce kalır (çeviri ayrı geçiştir; o geçiş
// bu dosyadaki "English until translated" beklentisini bilinçli olarak
// değiştirir). Getter adları korunur, ekranlar aynı metni gösterir.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_de.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health.dart';

import 'translated_texts_helper.dart';

/// 17 ARB dosyası (14 ürün dili + es/pt/zh türetilmiş takma adlar).
const _allTags = [
  'en', 'tr', 'es', 'es_419', 'pt', 'pt_BR', 'zh', 'zh_Hans', //
  'de', 'fr', 'ja', 'ar', 'it', 'ko', 'id', 'pl', 'hi',
];

/// Eski `LifeStringsHealth` sabitleri (TR, EN), ARB biçiminde
/// (yer tutucular `{ad}`): ARB değerleri bunlarla birebir.
const _old = <String, (String, String)>{
  'healthStringsHealthTitle': ('Sağlık', 'Health'),
  'healthStringsHealthReadiness': (
    'Hazırlık skoru · bugün',
    'Readiness · today',
  ),
  'healthStringsHealthOutOf100': ('/ 100', '/ 100'),
  'healthStringsHealthConfidence': ('Güven %{pct}', 'Confidence {pct}%'),
  'healthStringsHealthNoScore': (
    'Henüz skor yok. Veri biriktikçe hesaplanır.',
    'No score yet. It is calculated as data builds up.',
  ),
  'healthStringsAreaTraining': ('Antrenman', 'Training'),
  'healthStringsAreaTrainingSub': (
    'Seanslar ve vücut kompozisyonu',
    'Sessions and body composition',
  ),
  'healthStringsAreaNutrition': ('Beslenme', 'Nutrition'),
  'healthStringsAreaNutritionSub': ('Öğünler ve makrolar', 'Meals and macros'),
  'healthStringsAreaHydration': ('Su', 'Hydration'),
  'healthStringsAreaHydrationSub': (
    'Bugünkü su ve hedef',
    'Today\'s water and target',
  ),
  'healthStringsAreaSleep': ('Uyku', 'Sleep'),
  'healthStringsAreaSleepSub': ('Süre ve düzen', 'Duration and regularity'),
  'healthStringsAreaMeds': ('İlaçlar', 'Medications'),
  'healthStringsAreaMedsSub': ('Bugünün programı', 'Today\'s schedule'),
  'healthStringsAreaBiology': ('Biyoloji ve vitaller', 'Biology and vitals'),
  'healthStringsAreaBiologySub': (
    'Nabız, tansiyon, oksijen',
    'Heart rate, blood pressure, oxygen',
  ),
  'healthStringsAreaBloodwork': ('Kan tahlili', 'Bloodwork'),
  'healthStringsAreaBloodworkSub': (
    'Belirteçler ve paneller',
    'Markers and panels',
  ),
  'healthStringsAreaBody': ('Vücut ölçüleri', 'Body measurements'),
  'healthStringsAreaBodySub': (
    'Kilo, yağ, çevre ölçüleri',
    'Weight, fat, circumferences',
  ),
  'healthStringsAreaStress': ('Stres ve zihin', 'Stress and mind'),
  'healthStringsAreaStressSub': (
    'Stres düzeyi ve nefes',
    'Stress level and breathing',
  ),
  'healthStringsAreaChronic': ('Kronik takip', 'Chronic care'),
  'healthStringsAreaChronicSub': (
    'İlaç, ölçüm ve tahlil tek yerde',
    'Meds, measurements and labs in one place',
  ),
  'healthStringsAreaTimeline': ('Zaman çizelgesi', 'Timeline'),
  'healthStringsAreaTimelineSub': (
    'Sağlık olaylarının akışı',
    'Flow of health events',
  ),
  'healthStringsAreaHealthAnalytics': ('Sağlık analitiği', 'Health analytics'),
  'healthStringsAreaHealthAnalyticsSub': (
    'Eğilimler ve ayrıntılı analiz',
    'Trends and detailed analysis',
  ),
  'healthStringsSessionsValue': ('{n} seans', '{n} sessions'),
  'healthStringsActiveMedsValue': ('{n} aktif', '{n} active'),
  'healthStringsLoading': ('Yükleniyor', 'Loading'),
  'healthStringsLoadError': ('Veri yüklenemedi.', 'Could not load data.'),
  'healthStringsSeeAll': ('Tüm ölçümler', 'All measurements'),
  'healthStringsBloodworkLink': ('Kan tahlili', 'Bloodwork'),
};

/// Yer tutuculu anahtarlar ve tipleri (ARB şablonundaki `placeholders`).
const _placeholders = <String, Map<String, String>>{
  'healthStringsHealthConfidence': {'pct': 'int'},
  'healthStringsSessionsValue': {'n': 'int'},
  'healthStringsActiveMedsValue': {'n': 'int'},
};

/// Getter → ARB anahtarı; getter adları taşımadan önceki adlardır. Yer
/// tutuculu getter'lar sabit örnek değerle çağrılır; beklenen metin
/// [_fill] ile aynı değerleri koyar.
Map<String, String> _getters(LifeStrings s) => {
  'healthStringsHealthTitle': s.healthTitle,
  'healthStringsHealthReadiness': s.healthReadiness,
  'healthStringsHealthOutOf100': s.healthOutOf100,
  'healthStringsHealthConfidence': s.healthConfidence(72),
  'healthStringsHealthNoScore': s.healthNoScore,
  'healthStringsAreaTraining': s.areaTraining,
  'healthStringsAreaTrainingSub': s.areaTrainingSub,
  'healthStringsAreaNutrition': s.areaNutrition,
  'healthStringsAreaNutritionSub': s.areaNutritionSub,
  'healthStringsAreaHydration': s.areaHydration,
  'healthStringsAreaHydrationSub': s.areaHydrationSub,
  'healthStringsAreaSleep': s.areaSleep,
  'healthStringsAreaSleepSub': s.areaSleepSub,
  'healthStringsAreaMeds': s.areaMeds,
  'healthStringsAreaMedsSub': s.areaMedsSub,
  'healthStringsAreaBiology': s.areaBiology,
  'healthStringsAreaBiologySub': s.areaBiologySub,
  'healthStringsAreaBloodwork': s.areaBloodwork,
  'healthStringsAreaBloodworkSub': s.areaBloodworkSub,
  'healthStringsAreaBody': s.areaBody,
  'healthStringsAreaBodySub': s.areaBodySub,
  'healthStringsAreaStress': s.areaStress,
  'healthStringsAreaStressSub': s.areaStressSub,
  'healthStringsAreaChronic': s.areaChronic,
  'healthStringsAreaChronicSub': s.areaChronicSub,
  'healthStringsAreaTimeline': s.areaTimeline,
  'healthStringsAreaTimelineSub': s.areaTimelineSub,
  'healthStringsAreaHealthAnalytics': s.areaHealthAnalytics,
  'healthStringsAreaHealthAnalyticsSub': s.areaHealthAnalyticsSub,
  'healthStringsSessionsValue': s.sessionsValue(4),
  'healthStringsActiveMedsValue': s.activeMedsValue(3),
  'healthStringsLoading': s.loading,
  'healthStringsLoadError': s.loadError,
  'healthStringsSeeAll': s.seeAll,
  'healthStringsBloodworkLink': s.bloodworkLink,
};

/// [_getters]'taki örnek değerleri yer tutuculara koyar.
String _fill(String key, String text) => switch (key) {
  'healthStringsHealthConfidence' => text.replaceAll('{pct}', '72'),
  'healthStringsSessionsValue' => text.replaceAll('{n}', '4'),
  'healthStringsActiveMedsValue' => text.replaceAll('{n}', '3'),
  _ => text,
};

Map<String, dynamic> _arb(String tag) =>
    jsonDecode(File('lib/l10n/app_$tag.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final arbs = {for (final t in _allTags) t: _arb(t)};
  final en = arbs['en']!;

  test('every healthStrings key of this slice is in the template with a '
      'description', () {
    final keys = en.keys.where(_old.containsKey).toSet();
    expect(keys, _old.keys.toSet());
    expect(keys.length, 35);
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
                    Text(g['healthStringsHealthTitle']!),
                    Text(g['healthStringsHealthConfidence']!),
                  ],
                ),
              );
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      String o(String k) => _fill(k, col == 0 ? _old[k]!.$1 : _old[k]!.$2);
      expect(find.text(o('healthStringsHealthTitle')), findsOneWidget);
      expect(find.text(o('healthStringsHealthConfidence')), findsOneWidget);
    });
  }
}
