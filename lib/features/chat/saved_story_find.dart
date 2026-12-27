/// L2-080 — from a correction said in the chat to the records the story saved:
/// every record of the signed-in owner the words can mean, with the values
/// they give it. It only reads. Which one is meant is certain when exactly one
/// fits; else the person picks. Nothing is saved before Save in the form.
library;

import 'package:lifeos/application/story/story_correction_words.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kind_support.dart'
    show parseStoryDay;
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/chat/saved_record_find.dart' show RecordWords;

/// One record the words can mean and what they say about it.
typedef SaidRecord = ({HistoryRecord record, Map<String, Object?> said});

/// The records [words] can mean, newest first, and whether the one found is
/// certain (named by its name, on the day the words say). The values are read
/// from [message], everything the person wrote: "3 euros and 50 cents" cut at
/// the "and" would say 3.
Future<({List<SaidRecord> found, bool sure})> findSaidRecords(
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
    found: [for (final r in hits) (record: r, said: history.saidOf(r, whole))],
    sure:
        hits.length == 1 &&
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
