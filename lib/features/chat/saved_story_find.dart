/// L2-080 — from a correction said in the chat to the records the story saved:
/// every record of the signed-in owner the words can mean. It only reads. Which
/// one is meant is certain when exactly one fits; else the person picks. The
/// new value is typed in the form: words can be read wrongly, and then nobody
/// would look twice. Nothing is saved before Save there.
library;

import 'package:lifeos/application/story/story_correction_words.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kind_support.dart'
    show parseStoryDay;
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/chat/local_health_intent.dart' show foldTr;
import 'package:lifeos/features/chat/saved_record_find.dart' show RecordWords;

/// The records [words] can mean, newest first, and whether the one found is
/// certain (named by its name, on the day the words say, called no other
/// kind of thing, in an order to change it). No value is read here: the person types it in the form.
Future<({List<HistoryRecord> found, bool sure})> findSaidRecords(
  StoryHistory history,
  String ownerRef,
  RecordWords words, {
  required String message,
  String? appLanguage,
}) async {
  final read = CorrectionWords(
    words.text,
    ownerRef: ownerRef,
    now: words.now,
    appLanguage: appLanguage,
  );
  // "Change the coffee. No, don't.": the refusal stands outside the order.
  final whole = CorrectionWords(
    message,
    ownerRef: ownerRef,
    now: words.now,
    appLanguage: appLanguage,
  );
  final named = <(HistoryRecord, int)>[], byKind = <HistoryRecord>[];
  for (final r in await history.list(ownerRef)) {
    if (r.ownerRef != ownerRef || !r.canChange) continue;
    if (!_onDay(r, words)) continue;
    final fit = _names(r).map(words.fits).fold(0, (a, b) => a > b ? a : b);
    if (fit > 0) {
      named.add((r, fit));
    } else if (_sameThing(history, r, read)) {
      byKind.add(r);
    }
  }
  // A longer name said whole ("Netflix family") is not the shorter one in it.
  final best = named.fold(0, (a, r) => a > r.$2 ? a : r.$2);
  final hits = named.isEmpty
      ? byKind
      : [
          for (final (r, fit) in named)
            if (fit == best || fit < 1000) r,
        ];
  return (
    found: hits,
    sure:
        hits.length == 1 &&
        whole.isPlainOrder &&
        !_otherThing(hits.single, words.text) &&
        !words.dayOpen &&
        (words.day == null || _dated(words) || _day(hits.single) != null) &&
        (named.isNotEmpty || !_hasName(hits.single)),
  );
}

/// What a person can call [r] by: the names it holds now and the words it was
/// saved from, without their amounts ("45 minutes" names nothing).
Iterable<String> _names(HistoryRecord r) sync* {
  for (final f in r.proposal!.fields) {
    final v = f.value;
    if (f.spec is TextSpec && v is String && _letters(withoutAmounts(v))) {
      yield v;
    }
    if (v is EntityRef) yield v.label;
  }
  final words = withoutAmounts(r.origin.words).trim();
  if (_letters(words)) yield words;
}

bool _letters(String s) => RegExp(r'\p{L}', unicode: true).hasMatch(s);

bool _hasName(HistoryRecord r) => r.proposal!.fields.any(
  (f) =>
      f.spec is TextSpec &&
      f.value is String &&
      (f.value! as String).trim().isNotEmpty,
);

/// The day the words name is the record's day. A record that also holds
/// another date (a warranty, a next payment) may get that one from the words,
/// written with its year; "yesterday's Netflix" is the one of yesterday.
bool _onDay(HistoryRecord r, RecordWords words) {
  if (words.dayOpen) return true;
  final fields = r.proposal!.fields;
  final own = _day(r);
  final said = words.day;
  if (said == null || own == null) return true;
  if (own == said) return true;
  // "Last night" is the sleep written on the morning after.
  if (r.origin.kindId == 'measure' &&
      fields.any((f) => f.value is Quantity && _hours(f.value! as Quantity))) {
    return own == words.night;
  }
  return _dated(words) &&
      fields.any((f) => f.key != 'day' && f.spec is DaySpec);
}

/// null: a record without a day of its own (a subscription, a category).
DateTime? _day(HistoryRecord r) =>
    parseStoryDay(r.proposal!.field('day')?.value as String?);

/// A date written with its year may be a new value, not the record's day.
bool _dated(RecordWords words) =>
    RegExp(r'(?<!\d)\d{4}(?!\d)').hasMatch(words.text);

bool _hours(Quantity q) => q.unit == 'h';

/// "the coffee budget" is not the coffee, "my weight goal" not the weight.
bool _otherThing(HistoryRecord r, String words) {
  final own = _names(r).join(' ').toLowerCase();
  for (final (noun, kinds) in _things) {
    final said = noun.firstMatch(words)?[0]?.toLowerCase();
    if (said != null && !own.contains(said) && !kinds.hasMatch(r.kindId)) {
      return true;
    }
  }
  return false;
}

final _things = [
  for (final (nouns, kinds) in const [
    (
      r'budgets?|budżet\p{L}*|presupuesto|orçamento|anggaran|bütçe\p{L}*|butce\p{L}*',
      'budget',
    ),
    (
      r'goals?|targets?|ziel|objetivo|objectif|obiettivo|hedef\p{L}*',
      'goal|plan|tracker',
    ),
    (
      r'subscriptions?|abo|abonnement|suscripción|abbonamento|assinatura|aboneli\p{L}*',
      'subscription',
    ),
    (r'expenses?|harcama\p{L}*|masraf\p{L}*', 'expense'),
    (r'warrant(?:y|ies)|garanti\p{L}*', 'asset'),
  ])
    (
      RegExp(
        '(?<!\\p{L})(?:$nouns)(?!\\p{L})',
        unicode: true,
        caseSensitive: false,
      ),
      RegExp(kinds),
    ),
];

/// "make my weight 71.9": the kind itself reads the words as the same thing,
/// with the same unit and the same choice (weight, not waist).
bool _sameThing(StoryHistory history, HistoryRecord r, CorrectionWords words) {
  final kind = history.kinds.byId(r.kindId);
  if (kind == null) return false;
  final all = words.readings(kind);
  if (all.length != 1) return false;
  final p = all.single;
  var same = false;
  for (final f in r.proposal!.fields) {
    final said = p.field(f.key);
    if (said == null || said.value == null) continue;
    if (f.key == 'activity' && f.value is String && said.value is String) {
      // A swim is not the run, though both are the same sort of workout.
      if (!_sameActivity('${said.value}', '${f.value}')) return false;
    }
    if (f.spec is ChoiceSpec) {
      if (said.value != f.value) return false;
      same = same || said.span != null;
    }
    if (f.value case Quantity(:final unit)) {
      if (said.value case Quantity(unit: final u)) {
        if (u != unit) return false;
        // Water and sleep hold nothing but their amount.
        same = same || r.kindId == 'measure';
      }
    }
  }
  return same;
}

/// "run" and "ran", "koşuyu" and "koştum": the same beginning, or one of the
/// English verbs that change it. A word for any workout fits each.
bool _sameActivity(String said, String held) {
  String stem(String w) {
    final f = foldTr(w.trim().split(RegExp(r'\s+')).first);
    return switch (f) {
      'ran' || 'jog' || 'jogged' || 'jogging' => 'run',
      'swam' => 'swi',
      'rode' => 'rid',
      _ => f.length > 3 ? f.substring(0, 3) : f,
    };
  }

  const any = {'wor', 'ant', 'egz', 'exe', 'tra', 'spo'};
  final a = stem(said), b = stem(held);
  return a == b || any.contains(a) || any.contains(b);
}
