// LIFE-019b-2 — LifeStrings metinleri ARB'de (`lifeStrings*`) ve önceki
// dilimlerden kalan `nehir*` çevirileri: 17 dosyada dolu, 13 EN dışı ürün
// dilinde İngilizceye düşen metin yok (istisnalar açık ve gerçek), TR/EN
// değerleri eski sabitlerle birebir aynı. Test yalnız ARB'de var olan
// anahtarlar üzerinden kurulur; kardeş dilimle (019b-1) birleşince de çalışır.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations_de.dart';
import 'package:lifeos/shared/design/life_strings.dart';

import 'translated_texts_helper.dart';

/// 17 ARB dosyası (14 ürün dili + es/pt/zh türetilmiş takma adlar).
const _allTags = [
  'en', 'tr', 'es', 'es_419', 'pt', 'pt_BR', 'zh', 'zh_Hans', //
  'de', 'fr', 'ja', 'ar', 'it', 'ko', 'id', 'pl', 'hi',
];

/// 13 EN dışı ürün dili: EN ile aynı metin olmamalı.
const _productNonEn = [
  'tr', 'es_419', 'pt_BR', 'zh_Hans', 'de', 'fr', 'ja', 'ar', //
  'it', 'ko', 'id', 'pl', 'hi',
];

/// L2-194: `lifeText*` anahtarlarından hiçbir dilde çevrilmeyen tek grup:
/// sayı kalıpları ve "Premium" planı adı (plan_name_copy_test.dart İngilizce
/// kalmasını ister). Başka hiçbir `lifeText*` metni EN ile aynı kalamaz.
const _sameInEveryLanguage = {
  'lifeTextFinMonthRange',
  'lifeTextFinMethod503020',
  'lifeTextEduSubjectOf',
  'lifeTextEduPremiumTag',
  'lifeTextCatRangeDays', // "{d} d": es, pt ve id kısaltması EN ile aynı
  'lifeTextFinPctLine', // "{pct}%"
  // Aynı sözcük: de "Details", fr "Options", id "Target" ve "Transfer".
  'lifeTextAssetsDetailInfo',
  'lifeTextTrkMenu',
  'lifeTextTrkTarget',
  'lifeTextFinTypeTransfer',
};

/// Dokununca ham girdi olarak gönderilen Nehir örnekleri (tüm dillerde EN).
const _parserInputExamples = {
  'nehirExample1',
  'nehirExample2',
  'nehirExample3',
};

/// Doğal dilde İngilizceyle aynı yazılan zorunlu istisnalar: dil -> anahtarlar.
/// (Çeviri eksikliği değil; sözcük/simge o dilde de aynı yazılır.)
const _allowedSameAsEnglish = <String, Set<String>>{
  'tr': {
    'nehirWaterAdd250', 'nehirWaterAdd500', // "+250 ml"
    // YENİ-69 (c): "Lifestyle Hub" ve "box" artık Türkçe (istisna değil).
  },
  'es_419': {
    'nehirWaterAdd250', 'nehirWaterAdd500', // "+250 ml"
    'lifeGoalTotal', // "TOTAL"
    'lifeFreqFlexible', // "Flexible"
  },
  'pt_BR': {
    'nehirWaterAdd250', 'nehirWaterAdd500', // "+250 ml"
    'lifeGoalTotal', // "TOTAL"
    'lifeProjectStatus', // "STATUS"
  },
  'de': {
    'nehirWaterAdd250', 'nehirWaterAdd500', // "+250 ml"
    'nehirStatusPrefix', // "Status"
    'lifePillVision', // "Vision"
    'lifeQpVision', // "Vision"
    'lifeFreedomAssumptionInflation', // "Inflation"
    'lifeProjectStatus', // "STATUS"
  },
  'fr': {
    'nehirWaterAdd250', 'nehirWaterAdd500', // "+250 ml"
    'nehirFieldKind', // "Type"
    'nehirFieldDate', // "Date"
    'nehirSourcePrefix', // "Source"
    'nehirSourcePhoto', // "Photo"
    'nehirRoutineSource', // "Routine"
    'lifeStringsRoutines', // "Routines"
    'lifeStringsSuggestionTag', // "Suggestion"
    'lifePillVision', // "Vision"
    'lifeQpVision', // "Vision"
    'lifeGoalTotal', // "TOTAL"
    'lifeJournalDefaultTitle', // "Journal"
    'lifeFreqFlexible', // "Flexible"
    'lifeModule', // "Module"
    'lifeGoalFieldDescription', // "Description"
    'lifeBreathingPause', // "Pause"
    'lifeFreedomAssumptionInflation', // "Inflation"
    'lifeBreathingRhythmCycle', // "{rhythm} · cycle {cycle}/{total}"
    'lifeBreathingCyclesHeartbeat', // "Cycle {cycle}/{total}"
  },
  'ja': {'nehirWaterAdd250', 'nehirWaterAdd500'}, // "+250 ml"
  'it': {'nehirWaterAdd250', 'nehirWaterAdd500'}, // "+250 ml"
  'id': {
    'nehirWaterAdd250', 'nehirWaterAdd500', // "+250 ml"
    'nehirStatusPrefix', // "Status"
    'lifeGoalTotal', // "TOTAL"
    'lifeVisionEdit', // "Edit"
    'lifeProjectStatus', // "STATUS"
  },
  'pl': {'nehirWaterAdd250', 'nehirWaterAdd500'}, // "+250 ml"
};

/// Eski `LifeStrings` sabitleri (TR, EN) — ARB değerleri bunlarla birebir.
/// Yer tutuculu olanlar `{...}` ile yazılır, test bunları doldurur.
const _old = <String, (String, String)>{
  'lifeStringsChatAdd': ('Sohbette ekle', 'Add in chat'),
  'lifeStringsChatReply': ('Sohbette yanıtla', 'Reply in chat'),
  'lifeStringsChatFix': ('Sohbette düzelt', 'Fix in chat'),
  'lifeStringsChatAsk': ('Sohbette sor', 'Ask in chat'),
  'lifeStringsNotMedical': (
    'Bu bir tıbbi tavsiye değildir.',
    'This is not medical advice.',
  ),
  'lifeStringsNotInvestment': (
    'Yatırım tavsiyesi değildir.',
    'This is not investment advice.',
  ),
  'lifeStringsCorrelationNote': (
    'Örüntüler korelasyondur, nedensellik değil. Teşhis ya da tavsiye değil, '
        'izlemeye değer bir sinyal.',
    'Patterns are correlations, not causes. Not a diagnosis or advice, just '
        'a signal worth watching.',
  ),
  'lifeStringsToday': ('Bugün', 'Today'),
  'lifeStringsGoalsLabel': ('Günün hedefleri', "Today's goals"),
  'lifeStringsSearch': ('Ara', 'Search'),
  'lifeStringsTasksProgress': ('Görev tamamlama %7', 'Tasks done 7%'),
  'lifeStringsTasksName': ('Günlük görevler', 'Daily tasks'),
  'lifeStringsWaterName': ('Su', 'Water'),
  'lifeStringsCaloriesIn': ('Alınan kalori', 'Calories in'),
  'lifeStringsTasksValue': ('3 / 5 görev', '3 / 5 tasks'),
  'lifeStringsRoutines': ('Rutinler', 'Routines'),
  'lifeStringsRoutinesDone': ('3 / 5 tamam', '3 / 5 done'),
  'lifeStringsRoutinesEmpty': ('Henüz rutin yok.', 'No routines yet.'),
  'lifeStringsTasksTitle': ('Bugünün görevleri', "Today's tasks"),
  'lifeStringsDiscover': ('Keşfet', 'Discover'),
  'lifeStringsAreaCount': ('4 alan', '4 areas'),
  'lifeStringsInsights': ('İçgörü', 'Insights'),
  'lifeStringsPatternsTag': ('Örüntü', 'Pattern'),
  'lifeStringsInsightTag': ('İçgörü', 'Insight'),
  'lifeStringsSuggestionTag': ('Öneri', 'Suggestion'),
};

Map<String, dynamic> _arb(String tag) =>
    jsonDecode(File('lib/l10n/app_$tag.arb').readAsStringSync())
        as Map<String, dynamic>;

bool _covered(String k) =>
    !k.startsWith('@') && (k.startsWith('life') || k.startsWith('nehir'));

void main() {
  final arbs = {for (final t in _allTags) t: _arb(t)};
  final en = arbs['en']!;
  final keys = [
    for (final k in en.keys)
      if (_covered(k)) k,
  ];
  final lifeStringsKeys = [
    for (final k in keys)
      if (k.startsWith('lifeStrings')) k,
  ];

  test('lifeStrings keys exist in the template with a description', () {
    expect(lifeStringsKeys.length, _old.length);
    for (final k in lifeStringsKeys) {
      expect((en['@$k'] as Map?)?['description'], isNotNull, reason: k);
    }
    expect(lifeStringsKeys.toSet(), _old.keys.toSet());
  });

  test('every life* and nehir* key is non-empty in all 17 ARB files', () {
    for (final tag in _allTags) {
      for (final k in keys) {
        final v = arbs[tag]![k];
        expect(v, isA<String>(), reason: '$tag/$k missing');
        expect((v as String).trim(), isNotEmpty, reason: '$tag/$k empty');
      }
    }
  });

  test('placeholders survive translation in all 17 ARB files', () {
    final holders = RegExp(r'\{(\w+)(?:,|\})');
    for (final k in keys) {
      final want = holders
          .allMatches(en[k] as String)
          .map((m) => m.group(1))
          .toSet();
      for (final tag in _allTags) {
        final got = holders
            .allMatches(arbs[tag]![k] as String)
            .map((m) => m.group(1))
            .toSet();
        expect(got, want, reason: '$tag/$k');
      }
    }
  });

  // CLDR keyword categories (one, few, …) legitimately differ per language;
  // explicit =N branches must survive (store metadata contract).
  test('explicit plural branches of English survive in all 17 ARB files', () {
    final cats = RegExp(r'(=\d+)\s*\{');
    for (final k in keys) {
      final want = cats
          .allMatches(en[k] as String)
          .map((m) => m.group(1))
          .toSet();
      if (want.isEmpty) continue;
      for (final tag in _allTags) {
        final got = cats
            .allMatches(arbs[tag]![k] as String)
            .map((m) => m.group(1))
            .toSet();
        expect(got.containsAll(want), isTrue, reason: '$tag/$k: $got ⊉ $want');
      }
    }
  });

  test('no life*/nehir* text falls back to English in the 13 non-EN product '
      'languages (exceptions are explicit)', () {
    final fallbacks = <String>[];
    for (final tag in _productNonEn) {
      final allowed = {
        ...?_allowedSameAsEnglish[tag],
        // Girdi örnekleri: ayrıştırıcı yalnız tr/en tanır (bkz.
        // nehir_examples_parser_test.dart); diğer dillerde EN kalmalı.
        ..._parserInputExamples,
        ..._sameInEveryLanguage,
      };
      for (final k in keys) {
        if (arbs[tag]![k] == en[k] && !allowed.contains(k)) {
          fallbacks.add('$tag/$k');
        }
      }
    }
    expect(fallbacks, isEmpty);
    // İstisnalar gerçekten EN ile aynı olmalı (eskimiş istisna kalmasın).
    _allowedSameAsEnglish.forEach((tag, ks) {
      for (final k in ks) {
        if (!en.containsKey(k)) continue; // kardeş dilimin anahtarı henüz yok
        expect(arbs[tag]![k], en[k], reason: 'stale exception $tag/$k');
      }
    });
  });

  test('derived alias ARBs match their product variant text', () {
    for (final (alias, product) in [
      ('es', 'es_419'),
      ('pt', 'pt_BR'),
      ('zh', 'zh_Hans'),
    ]) {
      for (final k in keys) {
        expect(arbs[alias]![k], arbs[product]![k], reason: '$alias/$k');
      }
    }
  });

  test('tr/en ARB values equal the old LifeStrings constants', () {
    // Örnek değerler: pct=7, done=3, total=5, n=4.
    String fill(String s) => s
        .replaceAll('{pct}', '7')
        .replaceAll('{done}', '3')
        .replaceAll('{total}', '5')
        .replaceAll('{n}', '4');
    for (final e in _old.entries) {
      expect(
        fill(otherForm(arbs['tr']![e.key] as String)),
        e.value.$1,
        reason: e.key,
      );
      expect(
        fill(otherForm(arbs['en']![e.key] as String)),
        e.value.$2,
        reason: e.key,
      );
    }
  });

  test('LifeStrings wrapper returns the old TR/EN text', () {
    const tr = LifeStrings(true);
    const enS = LifeStrings(false);
    for (final (s, i) in [(tr, 0), (enS, 1)]) {
      String o(String k) => i == 0 ? _old[k]!.$1 : _old[k]!.$2;
      expect(s.chatAdd, o('lifeStringsChatAdd'));
      expect(s.chatReply, o('lifeStringsChatReply'));
      expect(s.chatFix, o('lifeStringsChatFix'));
      expect(s.chatAsk, o('lifeStringsChatAsk'));
      expect(s.notMedical, o('lifeStringsNotMedical'));
      expect(s.notInvestment, o('lifeStringsNotInvestment'));
      expect(s.correlationNote, o('lifeStringsCorrelationNote'));
      expect(s.today, o('lifeStringsToday'));
      expect(s.goalsLabel, o('lifeStringsGoalsLabel'));
      expect(s.search, o('lifeStringsSearch'));
      expect(s.tasksProgress(7), o('lifeStringsTasksProgress'));
      expect(s.tasksName, o('lifeStringsTasksName'));
      expect(s.waterName, o('lifeStringsWaterName'));
      expect(s.caloriesIn, o('lifeStringsCaloriesIn'));
      expect(s.tasksValue(3, 5), o('lifeStringsTasksValue'));
      expect(s.routines, o('lifeStringsRoutines'));
      expect(s.routinesDone(3, 5), o('lifeStringsRoutinesDone'));
      expect(s.routinesEmpty, o('lifeStringsRoutinesEmpty'));
      expect(s.tasksTitle, o('lifeStringsTasksTitle'));
      expect(s.discover, o('lifeStringsDiscover'));
      expect(s.areaCount(4), o('lifeStringsAreaCount'));
      expect(s.insights, o('lifeStringsInsights'));
      expect(s.patternsTag, o('lifeStringsPatternsTag'));
      expect(s.insightTag, o('lifeStringsInsightTag'));
      expect(s.suggestionTag, o('lifeStringsSuggestionTag'));
    }
  });

  test('LifeStrings with a localization reads that language, not English', () {
    final de = LifeStrings(false, AppLocalizationsDe());
    expect(de.today, arbs['de']!['lifeStringsToday']);
    expect(de.chatAdd, 'Im Chat hinzufügen');
    expect(de.areaCount(3), '3 Bereiche');
  });
}
