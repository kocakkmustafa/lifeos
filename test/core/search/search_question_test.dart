// L2-105: the parts of a whole question: letters in one form, days and
// months of a language, what is asked for, forms of a word. The measured
// comparison over every language is source_finding_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/search_language_provider.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_language.dart';
import 'package:lifeos/core/search/search_letters.dart';
import 'package:lifeos/core/search/search_question.dart';
import 'package:lifeos/core/search/search_words.dart';
import 'package:lifeos/core/search/sourced_answer.dart';

final _now = DateTime(2026, 12, 26, 12);

SearchLanguage _of(String tag) => SearchLanguage.of(tag)!;

(String, int?, int?) _days(String text, String tag, {DateTime? now}) {
  final w = takeDays(SearchWords(text: text), _of(tag), now: now ?? _now);
  return (w.text, w.fromDay, w.toDay);
}

void main() {
  test('letters typed one for the other are one; the last character of an '
      'unspaced run begins a piece of its own', () {
    expect(plainLetters('Łukasz Straße Œuvre'), 'lukasz strasse oeuvre');
    expect(plainLetters('أحمد'), plainLetters('احمد'));
    expect(plainLetters('फ़रहान'), plainLetters('फरहान'));
    expect(plainLetters('ＡＢＣ　１２'), 'abc 12');
    expect(plainLetters('٥'), '5');
    expect(queryLetters('サクラ'), queryLetters('さくら'));
    expect(queryLetters('航空券'), '航空 空券');
    expect(indexLetters('航空券'), '航空 空券 券');
    expect(indexLetters('الصيدلية').split(' '), hasLength(2));
    // A Hindi word stays one word for the index's tokenizer.
    expect(
      plainLetters('पानी').runes.where((r) => r >= 0x0900 && r < 0xA00),
      hasLength(2),
    );
  });

  test('days said in a language, also around a new year', () {
    expect(_days('gestern gelaufen', 'de'), ('gelaufen', 20261225, 20261225));
    expect(_days('corsa di ieri', 'it'), ('corsa', 20261225, 20261225));
    expect(_days('先週の家賃', 'ja'), ('家賃', 20261214, 20261220));
    final january = DateTime(2027, 1, 1, 0, 5);
    expect(_days('el mes pasado alquiler', 'es', now: january), (
      'alquiler',
      20261201,
      20261231,
    ));
    expect(_days('어제 달리기', 'ko', now: january).$2, 20261231);
    // Particles written onto the day.
    expect(_days('지난달에 약국', 'ko'), ('약국', 20261101, 20261130));
    expect(_days('어제는 달리기', 'ko').$2, 20261225);
    expect(_days('पिछले महीने दवा', 'hi').$2, 20261101);
    expect(_days('इस हफ्ते दवा', 'hi').$2, 20261221);
    expect(_days('परसों दवा', 'hi').$2, 20261224);
    // "kemarin" alone is yesterday, after week or month the last one.
    expect(_days('belanja kemarin', 'id').$2, 20261225);
    expect(_days('belanja minggu kemarin', 'id'), (
      'belanja',
      20261214,
      20261220,
    ));
    expect(_days('belanja bulan kemarin', 'id').$2, 20261101);
    // A word that only holds one is no day.
    expect(_days('heutzutage', 'de').$2, isNull);
  });

  test('a day found is one day of the calendar when the clock changes', () {
    // 2026-03-29: the clock goes forward in Europe, 25 hours in October.
    for (final now in [DateTime(2026, 3, 30, 0, 30), DateTime(2026, 10, 26)]) {
      final before = DateTime(now.year, now.month, now.day - 1);
      expect(
        _days('hier', 'fr', now: now).$2,
        before.year * 10000 + before.month * 100 + before.day,
      );
    }
  });

  test('a month alone, with a year and as a number', () {
    (String, int?, int?)? month(String text, String tag, {DateTime? now}) {
      final w = takeMonth(SearchWords(text: text), _of(tag), now: now ?? _now);
      return w == null ? null : (w.text, w.fromDay, w.toDay);
    }

    expect(month('farmacia noviembre', 'es'), ('farmacia', 20261101, 20261130));
    expect(month('loyer en février 2024', 'fr'), ('loyer', 20240201, 20240229));
    expect(month('11月の薬局', 'ja'), ('薬局', 20261101, 20261130));
    expect(month('十一月 药店', 'zh'), ('药店', 20261101, 20261130));
    expect(month('2025년 3월 월세', 'ko')!.$2, 20250301);
    // A month that has not begun is last year's.
    expect(month('rent march', 'en', now: DateTime(2027, 2, 1))!.$2, 20260301);
    expect(month('loyer', 'fr'), isNull);
  });

  test('what a question asks for', () {
    expect(questionTerms('when did I last go to the dentist', _of('en')), [
      'dentist',
    ]);
    expect(questionTerms('ne kadar kira ödedim', _of('tr')), ['kira']);
    expect(questionTerms('歯医者に行ったのはいつ', _of('ja')), ['歯医者']);
    expect(questionTerms('我在药店买了什么', _of('zh')), ['药店']);
    expect(questionTerms('what did I buy', _of('en')), isEmpty);
    expect(questionTerms('when did I buy a watch', _of('en')), ['watch']);
    // A quiet character inside a word belongs to it.
    expect(questionTerms('銀行の手数料', _of('ja')), ['銀行', '手数料']);
    expect(questionTerms('ねこのワクチン', _of('ja')), hasLength(2));
    expect(questionTerms('信用卡', _of('zh')), ['信用卡']);
    expect(questionTerms('花园', _of('zh')), ['花园']);
    expect(SearchLanguage.of('xx'), isNull);
    expect(SearchLanguage.of('zh-Hans'), same(SearchLanguage.of('zh')));
  });

  test('forms of one word, and words that are not', () {
    for (final (a, b) in [
      ('run', 'running'),
      ('hekimi', 'hekimine'),
      ('aptece', 'apteka'),
      ('약국', '약국에서'),
    ]) {
      expect(relatedWords(a, b), isTrue, reason: '$a $b');
      expect(relatedWords(b, a), isTrue, reason: '$b $a');
    }
    for (final (a, b) in [
      ('car', 'carpet'),
      ('rent', 'ran'),
      ('2026', '20267'),
      ('엄마', '엄지'),
    ]) {
      expect(relatedWords(a, b), isFalse, reason: '$a $b');
    }
  });

  test('stored values have the app\'s word, unknown ones none', () {
    var tag = 'de';
    final labels = searchLabelsOf(() => tag);
    expect(labels.word('metric', 'water_ml'), 'Wasser');
    tag = 'pt-BR';
    expect(labels.word('metric', 'water_ml'), 'Água');
    expect(labels.word('metric', 'no_such_metric'), isNull);
    expect(labels.word('direction', 'out'), isNull);
    tag = 'zh-Hans';
    expect(labels.word('metric', 'sleep_hours'), '睡眠');
  });

  test('no number is computed over the hits of a question', () {
    const hit = SearchHit(
      ref: 'r1',
      kind: 'movement',
      day: 20261201,
      areas: 2,
      body: 'rent',
    );
    expect(draftFromHits([hit], limit: 50), isNotNull);
    expect(draftFromHits([hit.asNear()], limit: 50), isNull);
  });

  test('what is said of water and of sleep names what was measured, in '
      'every language of the app; other words name nothing', () {
    const asked = {
      'tr': ('ne kadar su içtim', 'dün kaç saat uyudum'),
      'en': ('how much water did I drink', 'how long have I slept'),
      'de': ('wie viel Wasser habe ich getrunken', 'wie lange geschlafen'),
      'es': ('cuánta agua bebí', 'cuánto dormí'),
      'fr': ("combien d'eau ai-je bu", 'combien ai-je dormi'),
      'it': ('quanta acqua ho bevuto', 'quanto ho dormito'),
      'pt': ('quanta água bebi', 'quanto dormi'),
      'pl': ('ile wody wypiłam', 'ile spałem'),
      'id': ('berapa banyak air saya minum', 'berapa lama saya tidur'),
      'ar': ('كم شربت من الماء', 'كم ساعة نمت'),
      'hi': ('कितना पानी पिया', 'कितने घंटे सोया'),
      'ko': ('물을 얼마나 마셨나요', '몇 시간 잤어요'),
      'ja': ('水をどれくらい飲みましたか', '何時間寝たか'),
      'zh': ('我喝了多少水', '我睡了多久'),
    };
    for (final locale in AppLocale.supported) {
      final tag = locale.toLanguageTag();
      final language = _of(tag);
      Set<String> measures(String text) => {
        for (final t in questionTerms(text, language))
          ...language.measuresOf(t),
      };
      final (water, sleep) = asked[locale.languageCode]!;
      expect(measures(water), {'water', 'water_ml'}, reason: tag);
      expect(measures(sleep), {'sleep', 'sleep_hours'}, reason: tag);
      for (final w in {...language.water, ...language.sleep}) {
        expect(language.quiet, isNot(contains(w)), reason: '$tag $w');
      }
    }
    expect(_of('en').measuresOf('dentist'), isEmpty);
    expect(_of('en').measuresOf('drinks'), isEmpty);
  });
}
