// LIFE-019 life_strings dilim 2a (Yaşam ayrıntı): `life_strings_yasam_detay.dart`
// metinleri ARB'de (`yasamStrings*`). Yalnız anahtar taşınır: TR/EN değerleri
// eski sabitlerle birebir, öbür 15 ARB'de değer İngilizce kalır (çeviri ayrı
// geçiştir; o geçiş bu dosyadaki "English until translated" beklentisini
// bilinçli olarak değiştirir). Getter adları korunur, ekranlar aynı metni
// gösterir.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_de.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_yasam_detay.dart';

import 'translated_texts_helper.dart';

/// 17 ARB dosyası (14 ürün dili + es/pt/zh türetilmiş takma adlar).
const _allTags = [
  'en', 'tr', 'es', 'es_419', 'pt', 'pt_BR', 'zh', 'zh_Hans', //
  'de', 'fr', 'ja', 'ar', 'it', 'ko', 'id', 'pl', 'hi',
];

/// Eski `LifeStringsYasamDetay` sabitleri (TR, EN), ARB biçiminde
/// (yer tutucular `{ad}`): ARB değerleri bunlarla birebir.
const _old = <String, (String, String)>{
  'yasamStringsGratitudeScreenTitle': ('Şükran günlüğü', 'Gratitude journal'),
  'yasamStringsGratitudeWeekLabel': ('Son 7 gün', 'Last 7 days'),
  'yasamStringsGratitudeNoteCount': ('{n} not', '{n} notes'),
  'yasamStringsGratitudeYesterday': ('Dün', 'Yesterday'),
  'yasamStringsGratitudeEmpty': (
    'Henüz şükran notu yok.',
    'No gratitude notes yet.',
  ),
  'yasamStringsMeditationScreenTitle': ('Meditasyon', 'Meditation'),
  'yasamStringsBreathingScreenTitle': ('Nefes', 'Breathing'),
  'yasamStringsLifestyleActivitiesTitle': (
    'Yaşam tarzı',
    'Lifestyle activities',
  ),
  'yasamStringsStatusTodo': ('Sırada', 'To do'),
  'yasamStringsStatusInProgress': ('Sürüyor', 'In progress'),
  'yasamStringsStatusCompleted': ('Bitti', 'Done'),
  'yasamStringsStatusDropped': ('Bırakıldı', 'Dropped'),
  'yasamStringsJournalNoEntry': (
    'Bugün için kayıt yok.',
    'No entry for today.',
  ),
  'yasamStringsJournalRecent': ('Son kayıtlar', 'Recent entries'),
  'yasamStringsJournalCaffeine': ('Kafein (fincan)', 'Caffeine (cups)'),
  'yasamStringsJournalAlcohol': ('Alkol (birim)', 'Alcohol (units)'),
  'yasamStringsJournalScreen': ('Ekran süresi', 'Screen time'),
  'yasamStringsJournalOutdoor': ('Dışarıda geçen süre', 'Time outdoors'),
  'yasamStringsJournalSocial': ('Sosyal temas', 'Social contacts'),
  'yasamStringsJournalStress': ('Stres düzeyi', 'Stress level'),
  'yasamStringsJournalNotes': ('Not', 'Note'),
  'yasamStringsMinutesShort': ('{m} dk', '{m} min'),
  'yasamStringsHoursMinutesShort': ('{h} sa {r} dk', '{h}h {r} min'),
  'yasamStringsHoursShort': ('{h} sa', '{h}h'),
  'yasamStringsCharacterScreenTitle': ('Karakter', 'Character'),
  'yasamStringsVisionScreenTitle': ('Vizyon', 'Vision'),
  'yasamStringsVisionEmpty': (
    'Bu ufuk için henüz vizyon yazılmadı.',
    'No vision written yet.',
  ),
  'yasamStringsAreaHealth': ('Sağlık', 'Health'),
  'yasamStringsAreaWealth': ('Para', 'Money'),
  'yasamStringsAreaRelationships': ('İlişkiler', 'Relationships'),
  'yasamStringsAreaGrowth': ('Gelişim', 'Growth'),
  'yasamStringsAreaContribution': ('Katkı', 'Contribution'),
  'yasamStringsAreaLifestyle': ('Yaşam tarzı', 'Lifestyle'),
  'yasamStringsProjectScreenTitle': ('Proje', 'Project'),
  'yasamStringsProjectNoSteps': ('Henüz adım yok.', 'No steps yet.'),
  'yasamStringsProjectSteps': ('Adımlar', 'Steps'),
  'yasamStringsFreedomScreenTitle': ('Özgürlük hesabı', 'Freedom calculator'),
  'yasamStringsTemplatesChatHint': (
    'Şablonu sohbetle uygulama yakında.',
    'Applying a template by chat is coming soon.',
  ),
};

/// Yer tutuculu anahtarlar ve tipleri (ARB şablonundaki `placeholders`).
const _placeholders = <String, List<String>>{
  'yasamStringsGratitudeNoteCount': ['n'],
  'yasamStringsMinutesShort': ['m'],
  'yasamStringsHoursMinutesShort': ['h', 'r'],
  'yasamStringsHoursShort': ['h'],
};

/// Getter → ARB anahtarı; getter adları taşımadan önceki adlardır. Yer
/// tutuculu getter'lar sabit örnek değerle çağrılır; beklenen metin
/// [_fill] ile aynı değerleri koyar.
Map<String, String> _getters(LifeStrings s) => {
  'yasamStringsGratitudeScreenTitle': s.gratitudeScreenTitle,
  'yasamStringsGratitudeWeekLabel': s.gratitudeWeekLabel,
  'yasamStringsGratitudeNoteCount': s.gratitudeNoteCount(3),
  'yasamStringsGratitudeYesterday': s.gratitudeYesterday,
  'yasamStringsGratitudeEmpty': s.gratitudeEmpty,
  'yasamStringsMeditationScreenTitle': s.meditationScreenTitle,
  'yasamStringsBreathingScreenTitle': s.breathingScreenTitle,
  'yasamStringsLifestyleActivitiesTitle': s.lifestyleActivitiesTitle,
  'yasamStringsStatusTodo': s.statusTodo,
  'yasamStringsStatusInProgress': s.statusInProgress,
  'yasamStringsStatusCompleted': s.statusCompleted,
  'yasamStringsStatusDropped': s.statusDropped,
  'yasamStringsJournalNoEntry': s.journalNoEntry,
  'yasamStringsJournalRecent': s.journalRecent,
  'yasamStringsJournalCaffeine': s.journalCaffeine,
  'yasamStringsJournalAlcohol': s.journalAlcohol,
  'yasamStringsJournalScreen': s.journalScreen,
  'yasamStringsJournalOutdoor': s.journalOutdoor,
  'yasamStringsJournalSocial': s.journalSocial,
  'yasamStringsJournalStress': s.journalStress,
  'yasamStringsJournalNotes': s.journalNotes,
  'yasamStringsMinutesShort': s.minutesShort(45),
  'yasamStringsHoursMinutesShort': s.minutesShort(125),
  'yasamStringsHoursShort': s.minutesShort(120),
  'yasamStringsCharacterScreenTitle': s.characterScreenTitle,
  'yasamStringsVisionScreenTitle': s.visionScreenTitle,
  'yasamStringsVisionEmpty': s.visionEmpty,
  'yasamStringsAreaHealth': s.areaHealth,
  'yasamStringsAreaWealth': s.areaWealth,
  'yasamStringsAreaRelationships': s.areaRelationships,
  'yasamStringsAreaGrowth': s.areaGrowth,
  'yasamStringsAreaContribution': s.areaContribution,
  'yasamStringsAreaLifestyle': s.areaLifestyle,
  'yasamStringsProjectScreenTitle': s.projectScreenTitle,
  'yasamStringsProjectNoSteps': s.projectNoSteps,
  'yasamStringsProjectSteps': s.projectSteps,
  'yasamStringsFreedomScreenTitle': s.freedomScreenTitle,
  'yasamStringsTemplatesChatHint': s.templatesChatHint,
};

/// [_getters]'taki örnek değerler: 3 not; 45 dk; 125 dk = 2 sa 5 dk; 120 dk.
String _fill(String key, String text) => switch (key) {
  'yasamStringsGratitudeNoteCount' => text.replaceAll('{n}', '3'),
  'yasamStringsMinutesShort' => text.replaceAll('{m}', '45'),
  'yasamStringsHoursMinutesShort' =>
    text.replaceAll('{h}', '2').replaceAll('{r}', '5'),
  'yasamStringsHoursShort' => text.replaceAll('{h}', '2'),
  _ => text,
};

Map<String, dynamic> _arb(String tag) =>
    jsonDecode(File('lib/l10n/app_$tag.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final arbs = {for (final t in _allTags) t: _arb(t)};
  final en = arbs['en']!;

  test('every yasamStrings key of slice 2a is in the template with a '
      'description', () {
    final keys = en.keys.where(_old.containsKey).toSet();
    expect(keys, _old.keys.toSet());
    for (final k in keys) {
      expect((en['@$k'] as Map?)?['description'], isNotNull, reason: k);
    }
  });

  test('placeholder keys declare int placeholders in the template', () {
    for (final e in _placeholders.entries) {
      final meta = en['@${e.key}'] as Map<String, dynamic>;
      final ph = meta['placeholders'] as Map<String, dynamic>;
      expect(ph.keys.toSet(), e.value.toSet(), reason: e.key);
      for (final p in e.value) {
        expect((ph[p] as Map)['type'], 'int', reason: '${e.key}/$p');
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

  test('minutesShort keeps its old boundaries', () {
    const tr = LifeStrings(true);
    const enS = LifeStrings(false);
    expect(tr.minutesShort(0), '0 dk');
    expect(tr.minutesShort(59), '59 dk');
    expect(tr.minutesShort(60), '1 sa');
    expect(tr.minutesShort(61), '1 sa 1 dk');
    expect(enS.minutesShort(59), '59 min');
    expect(enS.minutesShort(60), '1h');
    expect(enS.minutesShort(90), '1h 30 min');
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

  test('Yaşam detail string file no longer carries a TR/EN selector', () {
    final src = File(
      'lib/shared/design/life_strings_yasam_detay.dart',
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
              return Scaffold(
                body: ListView(
                  children: [
                    Text(s.gratitudeScreenTitle),
                    Text(s.gratitudeNoteCount(3)),
                    Text(s.minutesShort(125)),
                  ],
                ),
              );
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      String o(String k) => _fill(k, col == 0 ? _old[k]!.$1 : _old[k]!.$2);
      expect(find.text(o('yasamStringsGratitudeScreenTitle')), findsOneWidget);
      expect(find.text(o('yasamStringsGratitudeNoteCount')), findsOneWidget);
      expect(find.text(o('yasamStringsHoursMinutesShort')), findsOneWidget);
    });
  }
}
