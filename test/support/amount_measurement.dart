// L2-058 — measures the amounts: what the story card and the quick entry show
// for labelled sentences, without AI and offline. Kind, amount and unit count;
// the day does not (the other sets measure it).
//
// Stricter than the older sets: an amount shown on a card counts as made even
// when the card still asks for something else.
import 'dart:convert';
import 'dart:io';

import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';

import 'capture_base_measurement.dart';

class AmountExample {
  AmountExample(Map<String, Object?> j)
    : text = j['text']! as String,
      lang = j['lang']! as String,
      want = j['want'] is List ? 'record' : j['want']! as String,
      records = [
        if (j['want'] is List)
          for (final r in (j['want']! as List).cast<Map<String, Object?>>())
            describeAmount(
              r['kind']! as String,
              (r['amount']! as num).toDouble(),
              r['unit']! as String,
            ),
      ];

  final String text;
  final String lang;

  /// `record`, `ask` or `none`.
  final String want;
  final List<String> records;
}

List<AmountExample> loadAmountExamples(String path) => [
  for (final j in jsonDecode(File(path).readAsStringSync()) as List)
    AmountExample((j as Map).cast<String, Object?>()),
];

String describeAmount(String kind, double amount, String unit) =>
    '$kind ${amount.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '')} '
    '$unit';

const _measureKinds = {
  'ml': 'water',
  'h': 'sleep',
  'count': 'caffeine',
  'steps': 'steps',
};

/// The amounts on the story cards of [text], and the kinds it asks about.
({List<String> records, List<String> asked}) amountsOnCard(
  String text,
  String lang,
) {
  final records = <String>[];
  final asked = <String>[];
  final items = proposeStory(
    StoryInput(
      inputId: 'i',
      text: text,
      ownerRef: 'guest',
      writtenAt: baseNow,
      appLanguage: lang,
      profileCurrency: lang == 'tr' ? 'TRY' : 'USD',
    ),
    allListedKinds(),
    now: baseNow,
  );
  for (final i in items) {
    final p = i.proposal;
    for (final f in p.fields) {
      if (f.spec is! MoneySpec && f.spec is! QuantitySpec) continue;
      switch (f.value) {
        case Money(:final minor, :final currency):
          final kind = switch (p) {
            ExpenseProposal(income: true) => 'income',
            _ when p.kindId == 'finance_subscription' => 'subscription',
            _ => p.kindId,
          };
          final whole = const {'JPY', 'KRW'}.contains(currency);
          records.add(
            describeAmount(kind, whole ? minor * 1.0 : minor / 100, currency),
          );
        case Quantity(:final value, :final unit):
          final kind = switch (p.kindId) {
            'measure' => _measureKinds[unit] ?? 'measure',
            'body' when unit == 'kg' || unit == 'lb' => 'weight',
            // "I ran for 45 minutes": the card may ask which routine it was;
            // the minutes it shows are the activity's.
            'routine' when unit == 'min' => 'workout',
            _ => p.kindId,
          };
          records.add(describeAmount(kind, value, unit));
        default:
          asked.add(p.kindId);
      }
    }
  }
  return (records: records, asked: asked);
}

/// What the quick entry offers as ready, in the same words. It knows no
/// weight, and it asks about a subscription.
({List<String> records, List<String> asked}) amountsOfQuickEntry(
  String text,
  String lang,
) {
  const units = {
    'workout': 'min',
    'water': 'ml',
    'sleep': 'h',
    'caffeine': 'count',
    'steps': 'steps',
  };
  final got = readAsApp(text, lang);
  return (
    records: [
      for (final r in got.records)
        () {
          final w = r.split(' ')..removeLast();
          return units.containsKey(w.first)
              ? '${w.join(' ')} ${units[w.first]}'
              : w.join(' ');
        }(),
    ],
    asked: got.asked,
  );
}

typedef AmountReader =
    ({List<String> records, List<String> asked}) Function(String, String);

class AmountReport {
  int said = 0;
  int made = 0;
  int right = 0;
  int unclear = 0;
  int missed = 0;

  /// Questions about sentences whose amount is open, and about sentences
  /// that hold nothing to log.
  int rightlyAsked = 0;
  int needless = 0;
  int sentencesAsked = 0;
  int sentences = 0;
  final wrong = <String>[];
  final open = <String>[];

  double get precision => made == 0 ? 1 : right / made;

  @override
  String toString() {
    String pct(int a, int b) =>
        '$a of $b (${b == 0 ? 0 : (a / b * 100).toStringAsFixed(1)} %)';
    return 'right ${pct(right, made)} made · wrong and offered ${made - right}'
        ' · clear ones asked ${pct(unclear, said)} · missed '
        '${pct(missed, said)} · needless $needless · sentences with a question '
        '${pct(sentencesAsked, sentences)}';
  }
}

AmountReport measureAmounts(
  Iterable<AmountExample> examples,
  AmountReader read,
) {
  final out = AmountReport();
  for (final e in examples) {
    final got = read(e.text, e.lang);
    final left = [...e.records];
    final bad = <String>[];
    out
      ..sentences += 1
      ..said += e.records.length;
    if (got.asked.isNotEmpty) out.sentencesAsked++;
    for (final r in got.records) {
      out.made++;
      if (left.remove(r)) {
        out.right++;
      } else {
        bad.add(r);
      }
    }
    if (bad.isNotEmpty) {
      out.wrong.add(
        '[${e.lang}] ${e.text} → ${bad.join(', ')} '
        '(want ${e.records.isEmpty ? e.want : e.records.join(', ')})',
      );
    }
    // Said, but written down wrongly: counted once, as a wrong record.
    final rest = left.skip(bad.length).toList();
    var asked = got.asked.length;
    for (final r in rest) {
      final unclear = asked-- > 0;
      unclear ? out.unclear++ : out.missed++;
      out.open.add(
        '[${e.lang}] ${e.text} → ${unclear ? 'asked' : 'missed'} ($r)',
      );
    }
    if (e.want == 'ask' && got.asked.isNotEmpty) out.rightlyAsked++;
    if (e.want == 'none' && got.asked.isNotEmpty) out.needless++;
  }
  return out;
}
