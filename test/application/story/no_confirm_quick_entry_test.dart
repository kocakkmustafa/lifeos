// L2-055 with L2-058: with asking off an expense is saved by itself only
// where every word of the message is explained (`clear_expense.dart`) and the
// quick entry, reading the whole message, holds the same expense for sure. Who
// paid, how much or which day left open: it asks.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/no_confirm.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';

import '../../support/amount_measurement.dart';
import '../../support/capture_base_measurement.dart' show baseNow;

final _kinds = StoryKinds.forTest([ExpenseKind()]);

/// The expenses of [text] that would be saved by themselves.
List<String> saved(String text, String lang) => [
  for (final (what, _) in savedDays(text, lang)) what,
];

/// The same with the day of each.
List<(String, String)> savedDays(String text, String lang, {String? currency}) {
  final items = proposeStory(
    StoryInput(
      inputId: 'i',
      text: text,
      ownerRef: 'guest',
      writtenAt: baseNow,
      appLanguage: lang,
      profileCurrency: currency ?? (lang == 'tr' ? 'TRY' : 'USD'),
    ),
    _kinds.all,
    now: baseNow,
  );
  return [
    for (final i in items)
      if (autoSaveStops(
        i,
        kind: _kinds.byId(i.proposal.kindId),
        reading: StoryReading.words,
        itemsOfInput: items.length,
      ).isEmpty)
        if ((i.proposal as ExpenseProposal).money case final m?)
          (
            describeAmount(
              'expense',
              fromMinor(m.minor, m.currency),
              m.currency,
            ),
            '${i.proposal.fields.firstWhere((f) => f.key == 'day').value}',
          ),
  ];
}

void main() {
  test('a clear expense is saved', () {
    expect(saved('kahveye 250 TL harcadım', 'tr'), ['expense 250 TRY']);
    expect(saved('spent 25 dollars on a taxi', 'en'), ['expense 25 USD']);
  });

  test('what the quick entry asks is asked', () {
    for (final (lang, text) in [
      ('tr', 'kiracıya 500 lira gönderdim'),
      ('en', 'saw my tenant and sent the rent 500 dollars'),
      ('en', 'my tenant called and sent the rent 900 dollars'),
      ('en', 'my client said she sent 300 dollars'),
      ('en', 'my client called, deposited 600 dollars'),
      ('en', 'my tenant sent the rent and I paid the plumber 90 dollars'),
      ('en', 'paid the nanny her salary 500 dollars'),
      ('en', 'paid income tax 400 dollars'),
      ('en', 'the plumber got paid 80 dollars'),
      ('tr', 'patron için çiçek yolladı 300 lira'),
      ('tr', 'müşteri hizmetleri 300 lira gönderdi'),
      ('tr', 'kiracı kirayı gönderdi ben de faturayı ödedim 300 lira'),
      ('tr', 'kahveye para harcadım'),
      ('tr', 'kahveye 250 harcadım'),
      ('tr', 'geçen hafta bir gün kahveye 250 TL harcadım'),
      ('en', 'spent 1.500 or 2.000 dollars on a laptop'),
      ('en', 'I may have spent 40 dollars on lunch'),
      ('en', 'the client wired 400 dollars'),
    ]) {
      expect(saved(text, lang), isEmpty, reason: text);
    }
  });

  test('every opening, payer and deed: another person in it, it asks', () {
    const openings = ['', 'yesterday', 'saw my', 'my', 'talked to my', 'the'];
    const people = ['tenant', 'client', 'plumber', 'friend'];
    const deeds = [
      'sent 300 dollars',
      'and sent 300 dollars',
      'called, deposited 300 dollars',
      'called, I paid 300 dollars',
      'and paid the bill 300 dollars',
      'got paid 300 dollars',
      'and I spent 300 dollars on dinner',
      'left. I paid 300 dollars for paint',
      'came, lunch 300 dollars',
    ];
    for (final o in openings) {
      for (final who in people) {
        for (final did in deeds) {
          final text = '$o $who $did'.trim();
          expect(saved(text, 'en'), isEmpty, reason: text);
        }
      }
    }
  });
}
