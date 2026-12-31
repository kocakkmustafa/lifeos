// L2-240 — a sum written in words gives the entry of the same sum in digits:
// a few closed sentences are read as in digits, everything else is never surer
// than in digits.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_clear.dart';
import 'package:lifeos/domain/compute/quick_capture_in_words.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';

import '../../support/amount_measurement.dart';
import '../../support/capture_base_measurement.dart';

const _readers = {
  'quick entry': amountsOfQuickEntry,
  'story card': amountsOnCard,
};

/// Digits, words, and the unit of the record.
const _sums = {
  'en': [
    ('600 dollars', 'six hundred dollars', '600 USD'),
    ('1250 euros', 'one thousand two hundred fifty euros', '1250 EUR'),
  ],
  'tr': [
    ('600 lira', 'altı yüz lira', '600 TRY'),
    ('1250 lira', 'bin iki yüz elli lira', '1250 TRY'),
  ],
};

typedef _Case = (String text, String quick, String card);

/// `out`, `in`, `ask`, `none` or `sub` in the quick entry and on the card.
const Map<String, List<_Case>> _closed = {
  'en': [
    ('paid my invoice #', 'out', 'out'),
    ('I finally paid the electric bill #', 'out', 'out'),
    ('paid # for the phone bill today', 'out', 'out'),
    ('my client paid my invoice #', 'in', 'in'),
    ('the company has paid our invoice #', 'in', 'in'),
    ('lunch - #', 'out', 'out'),
    ('today groceries - #', 'out', 'out'),
    ('salary - #', 'in', 'in'),
    ('vet bill paid, #', 'out', 'out'),
    ('haircut on Saturday cost me #', 'out', 'out'),
    ('annual gym membership renewed for #', 'ask', 'sub'),
    ('renewed my annual Netflix subscription for #', 'ask', 'sub'),
    ('# monthly', 'ask', 'sub'),
    ('Netflix # a month', 'ask', 'sub'),
    ('my Netflix subscription is # a month', 'ask', 'sub'),
    ('paid for my gym membership # per year', 'ask', 'sub'),
    ('Spotify subscription renewed, #', 'ask', 'sub'),
    ('# a month for Netflix', 'ask', 'sub'),
  ],
  'tr': [
    ('faturamı # ödedim', 'out', 'out'),
    ('elektrik faturasını yatırdım #', 'out', 'out'),
    ('dün su faturası için # ödedik', 'out', 'out'),
    ('market - #', 'out', 'out'),
    ('maaş - #', 'in', 'in'),
    ('# elektrik faturası yatırdım', 'out', 'out'),
    ('Spotify aylık # ödendi', 'ask', 'sub'),
    ('ChatGPT aboneliği # çekildi', 'ask', 'sub'),
    ('aylık #', 'ask', 'sub'),
    ('Netflix aboneliğim aylık #', 'ask', 'sub'),
    ('Spotify üyeliğim yenilendi, #', 'ask', 'sub'),
    ('yıllık gazete aboneliği # ödüyorum', 'ask', 'sub'),
  ],
};

const _beside = {
  'en': [
    'lunch 8 dollars',
    'my tenant called',
    'to the plumber',
    'by my tenant',
    'not really',
    'I think',
    'it was cancelled',
    'he paid me back',
    'next week',
    'for my mom',
    'per person',
    'for Maria',
  ],
  'tr': [
    'öğle yemeği 80 lira',
    'kiracı aradı',
    'annem için',
    'galiba',
    'iptal ettim',
    'patron ödedi',
    'yarın',
    'müşteri verdi',
    'ama hesabıma geçmedi',
    'kişi başı',
  ],
};
const _joins = {
  'en': [', ', '. ', ' ', '\n', ' - ', '; ', ' and ', ' but '],
  'tr': [', ', '. ', ' ', '\n', ' - ', '; ', ' ve ', ' ama '],
};

StoryInput _story(String text, String lang) => StoryInput(
  inputId: 'i',
  text: text,
  ownerRef: 'guest',
  writtenAt: baseNow,
  appLanguage: lang,
  profileCurrency: lang == 'tr' ? 'TRY' : 'USD',
);

void main() {
  for (final MapEntry(key: lang, value: cases) in _closed.entries) {
    for (final (text, quick, card) in cases) {
      test('as in digits ($lang): $text', () {
        for (final (digits, words, sum) in _sums[lang]!) {
          for (final MapEntry(key: name, value: read) in _readers.entries) {
            final got = read(text.replaceAll('#', words), lang);
            final want = name == 'quick entry' ? quick : card;
            expect(got.records, switch (want) {
              'out' => ['expense $sum'],
              'in' => ['income $sum'],
              'sub' => ['subscription $sum'],
              _ => isEmpty,
            }, reason: '$name: $words');
            if (want == 'ask') expect(got.asked, isNotEmpty);
            final same = read(text.replaceAll('#', digits), lang);
            expect(got.records, same.records, reason: '$name: $words');
            expect(got.asked, same.asked, reason: '$name: $words');
          }
        }
      });
    }
  }

  test('one word or clause more: no closed sentence', () {
    for (final MapEntry(key: lang, value: cases) in _closed.entries) {
      for (final (text, _, _) in cases) {
        final said = text.replaceAll('#', _sums[lang]!.first.$2);
        expect(captureSumInWordsOf(said), isNotNull, reason: said);
        for (final more in _beside[lang]!) {
          for (final join in _joins[lang]!) {
            for (final t in ['$said$join$more', '$more$join$said']) {
              expect(captureSumInWordsOf(t), isNull, reason: t);
            }
          }
        }
      }
    }
  });

  test('beside other words never surer than in digits', () {
    for (final MapEntry(key: lang, value: cases) in _closed.entries) {
      final (digits, words, _) = _sums[lang]!.first;
      for (final (i, (text, _, _)) in cases.indexed) {
        for (final (k, more) in _beside[lang]!.indexed) {
          final join = _joins[lang]![(i + k) % _joins[lang]!.length];
          for (final t in ['$text$join$more', '$more$join$text']) {
            for (final read in _readers.values) {
              // A payment that comes back may be shown as the payment alone.
              List<String> records(String sum) => [
                for (final r in read(t.replaceAll('#', sum), lang).records)
                  r.replaceFirst('subscription', 'expense'),
              ];
              final left = records(digits);
              for (final r in records(words)) {
                expect(left.remove(r), isTrue, reason: '$t: $r');
              }
            }
          }
        }
      }
    }
  });

  test('asked in digits is asked in words', () {
    for (final (text, lang) in [
      ('etiketi iki yüz lira, kasada 240 dediler, aldım', 'tr'),
      ('market 12.11 otuz lira', 'tr'),
      (
        'tag said forty dollars, register said forty eight dollars, i bought it',
        'en',
      ),
    ]) {
      for (final read in _readers.values) {
        final got = read(text, lang);
        expect(got.records, isEmpty, reason: text);
        expect(got.asked, isNotEmpty, reason: text);
      }
    }
    // A payment is no visit to come.
    final visit = amountsOfQuickEntry(
      'Tom says the haircut cost me thirty five euros on Wednesday',
      'en',
    );
    expect(visit.records, isEmpty);
    expect(visit.asked, isNotEmpty);
  });

  test('a number beside a sum in words is not the sum', () {
    for (final text in [
      'phone bill thirty two pounds due Dec 18',
      'credit card bill three hundred ten dollars due december 28',
      'my Netflix subscription is sixty dollars a month lunch 8 dollars',
    ]) {
      final got = amountsOnCard(text, 'en');
      expect(got.records, isEmpty, reason: text);
      expect(got.asked, contains('finance_subscription'), reason: text);
    }
  });

  test('who paid stays open', () {
    for (final text in [
      'my invoice was paid six hundred dollars to the plumber',
      'our invoices were paid six hundred dollars, by my tenant',
      'my dentist paid my invoice six hundred dollars',
      'the client paid my invoice six hundred dollars and lunch',
    ]) {
      for (final read in _readers.values) {
        expect(read(text, 'en').records, isEmpty, reason: text);
      }
    }
  });

  test('the card points at the words of the person', () {
    for (final (text, lang, sum, name) in [
      ('Netflix fifteen dollars a month', 'en', 'fifteen dollars', 'Netflix'),
      (
        'Netflix aboneliğim aylık iki yüz lira',
        'tr',
        'iki yüz lira',
        'Netflix',
      ),
      ('sixty dollars a month for Spotify', 'en', 'sixty dollars', null),
    ]) {
      final p = proposeStory(
        _story(text, lang),
        allListedKinds(),
        now: baseNow,
      ).single.proposal;
      expect(p.kindId, 'finance_subscription');
      final amount = p.field('amount')!;
      expect(amount.span!.of(text), sum);
      expect(amount.asked, isFalse);
      if (name != null) {
        expect(p.field('name')!.value, name);
        expect(p.field('name')!.span!.of(text), name);
      }
      expect(p.field('period')!.value, 'monthly');
      expect(p.span.end, lessThanOrEqualTo(text.length));
    }
  });

  test('the words of the person are kept, and only a whole text decides', () {
    const text = 'paid my invoice six hundred dollars';
    List<CaptureCandidate> read() =>
        parseCaptureCandidates(text, now: baseNow, languageCode: 'en');
    final whole = captureReadWhole(text, read).single;
    expect(whole.kind, CandidateKind.expense);
    expect(whole.raw, text);
    expect(read().single.kind, CandidateKind.bill);
  });
}
