/// L2-055 — when the confirm switch is off, which strip item may be saved
/// without a tap. The rule is closed: it says yes only for what stands on
/// the list below, and every thing it does not know (a kind, a kind version,
/// a field, a conversion, a source, an origin) stops and asks.
///
/// Always stop (roadmap 2.0, K 139): an unclear amount or day, a write over
/// a saved record, a delete, a bulk input, a conflict, an automatic source,
/// and every value read by a model (an inference is never written without
/// the person's word, in any setting). A saved item keeps its visible undo,
/// and its journal row carries [WriteOrigin.unconfirmed], so the history
/// shows it as added without asking and the gate's undo takes it back.
library;

import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_kind_support.dart'
    show readsAsWritten, storyDay;
import 'package:lifeos/domain/capture/capture_candidate.dart'
    show CandidateKind;
import 'package:lifeos/domain/capture/capture_candidate_days.dart'
    show captureAmountSure;
import 'package:lifeos/domain/capture/capture_candidate_parser.dart'
    show parseCaptureCandidates;
import 'package:lifeos/domain/compute/quick_capture_claim.dart'
    show capturePayerOpen;
import 'package:lifeos/domain/sources/source_duplicates.dart'
    show DuplicateVerdict;
import 'package:lifeos/domain/story/clear_expense.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Why an item is not saved without asking. Every reason is its own rule
/// with its own test.
enum AutoSaveStop {
  /// Not an open item on its first attempt: saved, dropped, refused, undone
  /// and opened again, or a write that failed before (a retry is a tap).
  notFresh,

  /// A field is asked, a gap of the check is open, or the validator found a
  /// problem: an unclear amount or day.
  openField,

  /// The currency cannot be known from the words (L2-061).
  currencyBlocked,

  /// More than one reading of the same words.
  alternatives,

  /// The item meets a saved record: a write over it or a conflict.
  conflict,

  /// A source item (health, calendar, bank): always a candidate.
  source,

  /// Not typed by the person (voice, picture, pasted, example) or not read
  /// by the rule path from the words (a model row is an inference).
  notStated,

  /// A kind, a kind version or a reading of a kind the list does not hold.
  unknownKind,

  /// A field the list does not hold for this kind, or a required one
  /// missing.
  unknownField,

  /// A value that is not in the words as written or by a listed conversion
  /// (the profile currency, a fix, a day no word names).
  notInWords,

  /// The quick entry, reading the whole message, does not hold this record
  /// for sure (who paid, how much): what it asks is asked here too.
  quickEntryAsks,

  /// The message holds a word that no closed shape of a clear expense
  /// explains (`clear_expense.dart`): do not save it, ask me, every day,
  /// another clause, or anything else nobody thought of.
  notWholeSentence,

  /// More records from one input than [kAutoSaveMostPerInput].
  bulk,

  /// The kind is on the list but not ready: its write does not yet carry
  /// the origin into the journal, or it cannot yet find a saved twin (so a
  /// conflict could not be seen).
  notReady,
}

/// At most this many records of one input are saved without asking; above
/// it every item of the input asks (a bulk input).
const kAutoSaveMostPerInput = 3;

/// One kind on the list: its version, its fields (required ones and those
/// that may stay empty) and which of its readings may be saved.
class AutoSaveKind {
  const AutoSaveKind({
    required this.version,
    required this.required,
    this.optional = const {},
    required this.reading,
    this.ready = false,
  });

  /// True only when the kind's write path carries [KindWriteContext.origin]
  /// into its journal row AND its twin reader finds saved records of the
  /// day (a conflict is seen). Until both hold, the kind asks.
  final bool ready;

  final int version;
  final Set<String> required;
  final Set<String> optional;

  /// The proposal is one the list allows (a spend, not an income; water or
  /// sleep, not a mood score).
  final bool Function(Proposal p) reading;
}

/// The list. A kind that is not here asks, always. The expense is ready: its
/// port carries the origin into the journal row and `movementsOn` reads the
/// saved movements of the day. The measure is not: its store takes no origin
/// and its twin reader does not know water or sleep. A kind is made ready in
/// the same change that gives it both.
final Map<String, AutoSaveKind> kAutoSaveKinds = Map.unmodifiable({
  ExpenseKind.kindId: AutoSaveKind(
    version: 1,
    required: const {'amount', 'day'},
    optional: const {'note'},
    reading: (p) => p is ExpenseProposal && !p.income,
    ready: true,
  ),
  MeasureKind.kindId: AutoSaveKind(
    version: 1,
    required: const {'value', 'day'},
    reading: (p) =>
        p is MeasureProposal &&
        (p.type == MeasureType.water || p.type == MeasureType.sleep),
  ),
});

/// Conversions that keep a value in the words as written. Everything else
/// (spelled numbers, the profile currency, a confirmed fix, a conversion
/// added later) asks. A unit conversion counts only when the number of its
/// span reads as the value before the conversion ([_inWords]).
const Set<SourceConversion> kAutoSaveConversions = {
  SourceConversion.asWritten,
  SourceConversion.litresToMl,
  SourceConversion.centilitresToMl,
  SourceConversion.decilitresToMl,
  SourceConversion.minutesToHours,
  SourceConversion.hoursToMinutes,
  SourceConversion.dayWords,
};

/// How the items of an input were read.
enum StoryReading {
  /// Not known: asks.
  unknown,

  /// The rule path from the words alone (proposeStory without model rows).
  words,

  /// A model answer: always asks.
  model,
}

/// The confirm switch concerns [p]: its kind is on [kAutoSaveKinds], ready,
/// in a reading the list allows. The card offers the switch only there.
bool confirmSwitchConcerns(Proposal p) {
  final entry = kAutoSaveKinds[p.kindId];
  return entry != null && entry.ready && entry.reading(p);
}

/// The reasons [item] is not saved without asking; empty = it may be.
/// [kind] is the registered kind of the item's proposal; [itemsOfInput] the
/// number of items the same input gave; [reading] how they were read;
/// [list] the kinds allowed (tests give their own).
Set<AutoSaveStop> autoSaveStops(
  StripItem item, {
  required StoryKind? kind,
  required StoryReading reading,
  required int itemsOfInput,
  Map<String, AutoSaveKind>? list,
}) {
  final stops = <AutoSaveStop>{};
  if (item.state != StripItemState.open ||
      item.attempt != 1 ||
      item.note != StripNote.none ||
      item.journalId != null) {
    stops.add(AutoSaveStop.notFresh);
  }
  final p = item.proposal;
  final entry = (list ?? kAutoSaveKinds)[p.kindId];
  final allowed = entry == null
      ? const <String>{}
      : {...entry.required, ...entry.optional};
  if (item.problems.isNotEmpty ||
      !item.verdict.canSave(0) ||
      item.verdict.gapsOf(0).isNotEmpty ||
      p.fields.any(
        (f) => f.asked && (entry == null || entry.required.contains(f.key)),
      )) {
    stops.add(AutoSaveStop.openField);
  }
  if (item.verdict.gapsOf(0).any((g) => g.blocked && g.key == 'currency')) {
    stops.add(AutoSaveStop.currencyBlocked);
  }
  if (item.alternatives.length != 1) stops.add(AutoSaveStop.alternatives);
  if (item.duplicate != DuplicateVerdict.none || item.existing != null) {
    stops.add(AutoSaveStop.conflict);
  }
  if (item.source != null) stops.add(AutoSaveStop.source);
  if (reading != StoryReading.words ||
      item.origin != StoryOrigin.typed ||
      item.input.origin != StoryOrigin.typed ||
      p.partIndex < 0) {
    stops.add(AutoSaveStop.notStated);
  }
  if (entry == null ||
      kind == null ||
      kind.id != p.kindId ||
      kind.version != entry.version ||
      !entry.reading(p)) {
    stops.add(AutoSaveStop.unknownKind);
  }
  final keys = {for (final f in p.fields) f.key};
  if (entry == null ||
      !allowed.containsAll(keys) ||
      !keys.containsAll(entry.required)) {
    stops.add(AutoSaveStop.unknownField);
  }
  for (final f in p.fields) {
    if (f.asked) continue;
    if (!kAutoSaveConversions.contains(f.conversion) ||
        !_inWords(f, item.input)) {
      stops.add(AutoSaveStop.notInWords);
      break;
    }
  }
  if (p is ExpenseProposal && !_wholeSentence(p, item.input)) {
    stops.add(AutoSaveStop.notWholeSentence);
  }
  if (p is ExpenseProposal && !_quickEntrySure(p, item.input)) {
    stops.add(AutoSaveStop.quickEntryAsks);
  }
  if (itemsOfInput < 1 || itemsOfInput > kAutoSaveMostPerInput) {
    stops.add(AutoSaveStop.bulk);
  }
  if (entry != null && !entry.ready) stops.add(AutoSaveStop.notReady);
  return stops;
}

/// Every word of the message is explained, and its amount, read as a whole, is
/// the one the kind found: a reader may have taken a part of the digits.
bool _wholeSentence(ExpenseProposal p, StoryInput input) {
  final sum = clearExpenseAmount(input.text);
  final money = p.money;
  return sum != null &&
      money != null &&
      sum == fromMinor(money.minor, money.currency);
}

/// The quick entry reads the whole message, the kind only its part: a clause
/// beside the sum can leave open who paid. True when the whole message gives
/// the same spend once, and surely.
bool _quickEntrySure(ExpenseProposal p, StoryInput input) {
  final money = p.money;
  if (money == null ||
      capturePayerOpen(input.text, languageCode: input.appLanguage)) {
    return false;
  }
  final amount = fromMinor(money.minor, money.currency);
  final same = [
    for (final c in parseCaptureCandidates(
      input.text,
      now: input.writtenAt,
      dayFirst: input.dayFirst,
      languageCode: input.appLanguage,
    ))
      if (c.amount == amount) c,
  ];
  return same.length == 1 &&
      same.single.kind == CandidateKind.expense &&
      captureAmountSure(
        same.single,
        languageCode: input.appLanguage,
        now: input.writtenAt,
      );
}

/// A value points at words of the input, and a number is the number of
/// those words (after a listed unit conversion). The only value without
/// words is a day equal to the day the person wrote ('250 TL harcadım' is
/// today); any other day without words asks.
bool _inWords(SourcedField f, StoryInput input) {
  final s = f.span;
  if (s != null) {
    if (s.start < 0 || s.end <= s.start || s.end > input.text.length) {
      return false;
    }
    final words = input.text.substring(s.start, s.end);
    return switch (f.value) {
      Money(:final minor, :final currency) => readsAsWritten(
        words,
        minor / _pow10(currencyDigits(currency)),
      ),
      Quantity(:final value) => switch (_factorOf(f.conversion)) {
        final k? => readsAsWritten(words, value / k),
        null => false,
      },
      String() || null => true,
      _ => false,
    };
  }
  if (f.spec is DaySpec && f.conversion == SourceConversion.dayWords) {
    return f.value == storyDay(input.writtenAt);
  }
  return false;
}

/// The factor of a unit conversion from the written number to the value.
double? _factorOf(SourceConversion c) => switch (c) {
  SourceConversion.asWritten => 1,
  SourceConversion.litresToMl => 1000,
  SourceConversion.centilitresToMl => 10,
  SourceConversion.decilitresToMl => 100,
  SourceConversion.minutesToHours => 1 / 60,
  SourceConversion.hoursToMinutes => 60,
  _ => null,
};

int _pow10(int n) {
  var r = 1;
  for (var i = 0; i < n; i++) {
    r *= 10;
  }
  return r;
}

/// The journal row of a write saved without asking (for the history).
bool savedWithoutAsking(JournalEntry e) =>
    e.origin == WriteOrigin.unconfirmed &&
    e.source == WriteSource.chat &&
    e.undoOf == null;
