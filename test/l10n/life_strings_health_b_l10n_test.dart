// LIFE-019 life_strings dilim 4b (Sağlık, Antrenman bölümünden dosya sonuna):
// `life_strings_health.dart` metinlerinin ikinci yarısı ARB'de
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
  'healthStringsTrainingSessions': ('Son seanslar', 'Recent sessions'),
  'healthStringsTrainingEmpty': (
    'Henüz antrenman kaydı yok.',
    'No training yet.',
  ),
  'healthStringsBodyComposition': ('Vücut kompozisyonu', 'Body composition'),
  'healthStringsBodyEmpty': ('Henüz vücut verisi yok.', 'No body data yet.'),
  'healthStringsNutritionToday': ('Bugünün dengesi', 'Today\'s balance'),
  'healthStringsNutritionEmpty': ('Bugün öğün kaydı yok.', 'No meals today.'),
  'healthStringsMeals': ('Öğünler', 'Meals'),
  'healthStringsCalories': ('Kalori', 'Calories'),
  'healthStringsProtein': ('Protein', 'Protein'),
  'healthStringsCarbs': ('Karbonhidrat', 'Carbs'),
  'healthStringsFat': ('Yağ', 'Fat'),
  'healthStringsCaloriesOfTarget': (
    'Hedef {target} kcal',
    'Target {target} kcal',
  ),
  'healthStringsVitals': ('Vitaller', 'Vitals'),
  'healthStringsVitalsEmpty': ('Henüz vital kaydı yok.', 'No vitals yet.'),
  'healthStringsMedsToday': ('Bugünün programı', 'Today\'s schedule'),
  'healthStringsMedsEmpty': ('Bugün için ilaç yok.', 'No medications today.'),
  'healthStringsTaken': ('Alındı', 'Taken'),
  'healthStringsPending': ('Bekliyor', 'Pending'),
  'healthStringsSupplementStack': ('Takviye listesi', 'Supplement stack'),
  'healthStringsChronicTitle': ('Kronik takip', 'Chronic care'),
  'healthStringsChronicIntro': (
    'Düzenli ilaç, ölçüm ve tahlil takibin tek ekranda.',
    'Your regular medication, measurement and lab tracking in one screen.',
  ),
  'healthStringsBodyTitle': ('Vücut ölçüleri', 'Body measurements'),
  'healthStringsBodyRecords': ('Kayıtlar', 'Records'),
  'healthStringsBodyNone': ('Henüz ölçüm yok.', 'No measurements yet.'),
  'healthStringsScoreTitle': ('Sağlık skoru', 'Health score'),
  'healthStringsComponents': ('Bileşenler', 'Components'),
  'healthStringsHowTitle': (
    'Skor nasıl hesaplanıyor',
    'How the score is calculated',
  ),
  'healthStringsLowConfidence': (
    'Güven düşük; skor eksik veriye dayanıyor.',
    'Confidence is low; the score rests on partial data.',
  ),
  'healthStringsPssBody': (
    'PSS-10\'u sohbette yanıtlarsın: 10 soruyu sırayla sorarım, sonda toplamı onayına sunarım. Başlatmak için sohbete "PSS-10 yapalım" yaz. Bu bir tanı ya da tıbbi yorum değildir.',
    'You answer PSS-10 in chat: I ask the 10 questions one by one and show the total for your approval at the end. To start, write "let\'s do PSS-10" in chat. This is not a diagnosis or medical interpretation.',
  ),
  'healthStringsPssSafety': (
    'Kendini çok bunalmış ya da güvende değil hissediyorsan sohbette yaz; destek yollarını gösteririz. Acil durumda yerel acil hattını ara.',
    'If you feel overwhelmed or unsafe, write in chat and we will show support options. In an emergency call your local emergency number.',
  ),
};

/// Yer tutuculu anahtarlar ve tipleri (ARB şablonundaki `placeholders`).
const _placeholders = <String, Map<String, String>>{
  'healthStringsCaloriesOfTarget': {'target': 'int'},
};

/// Getter → ARB anahtarı; getter adları taşımadan önceki adlardır. Yer
/// tutuculu getter'lar sabit örnek değerle çağrılır; beklenen metin
/// [_fill] ile aynı değerleri koyar.
Map<String, String> _getters(LifeStrings s) => {
  'healthStringsTrainingSessions': s.trainingSessions,
  'healthStringsTrainingEmpty': s.trainingEmpty,
  'healthStringsBodyComposition': s.bodyComposition,
  'healthStringsBodyEmpty': s.bodyEmpty,
  'healthStringsNutritionToday': s.nutritionToday,
  'healthStringsNutritionEmpty': s.nutritionEmpty,
  'healthStringsMeals': s.meals,
  'healthStringsCalories': s.calories,
  'healthStringsProtein': s.protein,
  'healthStringsCarbs': s.carbs,
  'healthStringsFat': s.fat,
  'healthStringsCaloriesOfTarget': s.caloriesOfTarget(2200),
  'healthStringsVitals': s.vitals,
  'healthStringsVitalsEmpty': s.vitalsEmpty,
  'healthStringsMedsToday': s.medsToday,
  'healthStringsMedsEmpty': s.medsEmpty,
  'healthStringsTaken': s.taken,
  'healthStringsPending': s.pending,
  'healthStringsSupplementStack': s.supplementStack,
  'healthStringsChronicTitle': s.chronicTitle,
  'healthStringsChronicIntro': s.chronicIntro,
  'healthStringsBodyTitle': s.bodyTitle,
  'healthStringsBodyRecords': s.bodyRecords,
  'healthStringsBodyNone': s.bodyNone,
  'healthStringsScoreTitle': s.scoreTitle,
  'healthStringsComponents': s.components,
  'healthStringsHowTitle': s.howTitle,
  'healthStringsLowConfidence': s.lowConfidence,
  'healthStringsPssBody': s.pssBody,
  'healthStringsPssSafety': s.pssSafety,
};

/// [_getters]'taki örnek değerleri yer tutuculara koyar.
String _fill(String key, String text) => switch (key) {
  'healthStringsCaloriesOfTarget' => text.replaceAll('{target}', '2200'),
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
      'lib/shared/design/life_strings_health.dart',
    ).readAsStringSync();
    expect(src.contains(RegExp(r'\btr\s*\?')), isFalse);
    expect(src.contains('_h('), isFalse);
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
                    Text(g['healthStringsTrainingSessions']!),
                    Text(g['healthStringsCaloriesOfTarget']!),
                  ],
                ),
              );
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      String o(String k) => _fill(k, col == 0 ? _old[k]!.$1 : _old[k]!.$2);
      expect(find.text(o('healthStringsTrainingSessions')), findsOneWidget);
      expect(find.text(o('healthStringsCaloriesOfTarget')), findsOneWidget);
    });
  }
}
