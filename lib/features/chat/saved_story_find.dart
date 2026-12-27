/// L2-080 — from a correction said in the chat to the records the story saved:
/// every record of the signed-in owner the words can mean. It only reads, and
/// it never says that one is certain: words can name another thing than the
/// one found ("the coffee with Bernard", "the coffee budget"), so the person
/// taps the record. The new value is typed in the form, saved by Save there.
library;

import 'package:lifeos/application/story/story_correction_words.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kind_support.dart'
    show parseStoryDay;
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureExplicitCurrencyCode;
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/chat/local_edit_intent.dart'
    show EditKind, editKindsOf;
import 'package:lifeos/features/chat/local_health_intent.dart' show foldTr;
import 'package:lifeos/features/chat/saved_record_find.dart' show RecordWords;

/// The [message] orders a change and nothing else (no deletion, nothing
/// refused): a tap on a record then leads into its form, else to its card.
bool ordersChange(
  String message,
  String ownerRef,
  DateTime now, {
  String? appLanguage,
}) => CorrectionWords(
  message,
  ownerRef: ownerRef,
  now: now,
  appLanguage: appLanguage,
).isPlainOrder;

/// The records [words] can mean, newest first.
Future<List<HistoryRecord>> findSaidRecords(
  StoryHistory history,
  String ownerRef,
  RecordWords words, {
  String? appLanguage,
}) async {
  final read = CorrectionWords(
    words.text,
    ownerRef: ownerRef,
    now: words.now,
    appLanguage: appLanguage,
  );
  final kinds = {
    ...editKindsOf(words.text),
    if (_theWater(words.text)) EditKind.water,
  };
  final named = <(HistoryRecord, int)>[], byKind = <HistoryRecord>[];
  for (final r in await history.list(ownerRef)) {
    if (r.ownerRef != ownerRef || !r.canChange) continue;
    if (!_onDay(r, words)) continue;
    final fit = _names(r).map(words.fits).fold(0, (a, b) => a > b ? a : b);
    if (fit > 0) {
      named.add((r, fit));
    } else if (_sameThing(history, r, read) || _sameMeasure(r, kinds)) {
      byKind.add(r);
    }
  }
  // A longer name said whole ("Netflix family") is not the shorter one in it.
  final best = named.fold(0, (a, r) => a > r.$2 ? a : r.$2);
  return named.isEmpty
      ? byKind
      : [
          for (final (r, fit) in named)
            if (fit == best || fit < 1000) r,
        ];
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

/// "suyu 700 ml yap", "dünkü suyumu düzelt": the water, by its case ending.
/// Behind another word it is a thing with its own name ("maden suyunu",
/// "portakal suyu"), and with a price it is something bought.
bool _theWater(String text) =>
    captureExplicitCurrencyCode(text) == null &&
    RegExp(
      r'^\s*(?:(?:dün|bugün)(?:kü)?\s+)?(?:içtiğim\s+)?suyu\p{L}*(?!\p{L})',
      unicode: true,
      caseSensitive: false,
    ).hasMatch(text);

/// Water and sleep hold nothing but an amount: the word itself names them.
bool _sameMeasure(HistoryRecord r, Set<EditKind> kinds) =>
    r.kindId == 'measure' &&
    r.proposal!.fields.any(
      (f) => switch (f.value) {
        Quantity(unit: 'ml') => kinds.contains(EditKind.water),
        Quantity(unit: 'h') => kinds.contains(EditKind.sleep),
        _ => false,
      },
    );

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
