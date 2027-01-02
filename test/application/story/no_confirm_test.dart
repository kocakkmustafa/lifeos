// L2-055 — the closed rule of the no-confirm mode: one test per risk, each
// asserting its own reason, so each turns red without its check.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/no_confirm.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

final now = DateTime(2026, 3, 10, 21);

StoryInput story(
  String text, {
  StoryOrigin origin = StoryOrigin.typed,
  bool? dayFirst = true,
}) => StoryInput(
  inputId: 'in1',
  text: text,
  ownerRef: 'acct:a',
  writtenAt: now,
  appLanguage: 'tr',
  profileCurrency: 'TRY',
  origin: origin,
  dayFirst: dayFirst,
);

final kinds = StoryKinds.forTest([ExpenseKind(), MeasureKind()]);

/// The list as it will be once its kinds carry the origin and read twins.
final readyList = {
  for (final e in kAutoSaveKinds.entries)
    e.key: AutoSaveKind(
      version: e.value.version,
      required: e.value.required,
      optional: e.value.optional,
      reading: e.value.reading,
      ready: true,
    ),
};

StripItem one(String text, {StoryOrigin origin = StoryOrigin.typed}) =>
    proposeStory(story(text, origin: origin), kinds.all, now: now).single;

Set<AutoSaveStop> stopsOf(
  StripItem i, {
  StoryReading reading = StoryReading.words,
  int count = 1,
  StoryKind? kind,
  bool noKind = false,
  Map<String, AutoSaveKind>? list,
}) => autoSaveStops(
  i,
  kind: noKind ? null : (kind ?? kinds.byId(i.proposal.kindId)),
  reading: reading,
  itemsOfInput: count,
  list: list ?? readyList,
);

/// [i] with another item origin or source (not in copyWith).
StripItem rebuilt(
  StripItem i, {
  StoryOrigin? origin,
  SourceRecordRef? source,
  List<StripAlternative>? alternatives,
}) => StripItem(
  itemId: i.itemId,
  alternatives: alternatives ?? i.alternatives,
  verdict: i.verdict,
  problems: i.problems,
  origin: origin ?? i.origin,
  source: source ?? i.source,
);

/// A kind that is the measure kind in every way but its version.
class NewVersion implements StoryKind {
  NewVersion(this.inner);
  final StoryKind inner;
  @override
  int get version => inner.version + 1;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
  @override
  String get id => inner.id;
}

/// An expense proposal with one field the list does not hold.
class Wider extends Proposal {
  Wider(this.inner);
  final Proposal inner;
  @override
  String get kindId => inner.kindId;
  @override
  int get partIndex => inner.partIndex;
  @override
  SourceSpan get span => inner.span;
  @override
  List<SourcedField> get fields => [
    ...inner.fields,
    SourcedField(
      key: 'payee',
      spec: const TextSpec(),
      value: 'x',
      span: inner.span,
    ),
  ];
  @override
  Proposal withField(String key, Object? value) => this;
  @override
  Map<String, Object?> toJson() => const {};
}

void main() {
  test('the listed cases pass: a stated water of yesterday, a spend in TL '
      'today', () {
    expect(stopsOf(one('dün 2 litre su içtim')), isEmpty);
    expect(stopsOf(one('kahveye 250 TL harcadım')), isEmpty);
  });

  test('today the expense is ready; the measure is not: its store takes no '
      'origin and no twin of water or sleep is read', () {
    expect(stopsOf(one('dün 2 litre su içtim'), list: kAutoSaveKinds), {
      AutoSaveStop.notReady,
    });
    expect(
      stopsOf(one('kahveye 250 TL harcadım'), list: kAutoSaveKinds),
      isEmpty,
    );
    expect(
      () => kAutoSaveKinds['x'] = readyList['expense']!,
      throwsUnsupportedError,
    );
  });

  test('the switch concerns what may be saved without asking only', () {
    expect(
      confirmSwitchConcerns(one('kahveye 250 TL harcadım').proposal),
      isTrue,
    );
    expect(confirmSwitchConcerns(one('maaş 30000 TL geldi').proposal), isFalse);
    expect(
      confirmSwitchConcerns(one('dün 2 litre su içtim').proposal),
      isFalse,
    );
  });

  group('every risk stops on its own rule', () {
    test('a number that is not the number of its words stops: spelled, '
        'glasses, a span outside the text', () {
      final i = one('dün 2 litre su içtim');
      final p = i.proposal as MeasureProposal;
      MeasureProposal withValue(SourcedField v) => MeasureProposal(
        partIndex: p.partIndex,
        span: p.span,
        type: p.type,
        value: v,
        day: p.day,
        writtenAt: now,
      );
      StripItem withIt(SourcedField v) =>
          rebuilt(i, alternatives: [StripAlternative(withValue(v), i.input)]);
      final spelled = p.value.copyWith(
        conversion: SourceConversion.wordsToNumber,
      );
      expect(stopsOf(withIt(spelled)), {AutoSaveStop.notInWords});
      // '2 bardak su' read as 500 ml: the words say 2, not 0.5 litres.
      final glasses = SourcedField(
        key: 'value',
        spec: const QuantitySpec(['ml']),
        value: const Quantity(500, 'ml'),
        span: SourceSpan(0, i.input.text.length),
        conversion: SourceConversion.litresToMl,
        checkFields: p.value.checkFields,
      );
      expect(stopsOf(withIt(glasses)), {AutoSaveStop.notInWords});
      final outside = p.value.copyWith(
        span: SourceSpan(0, i.input.text.length + 5),
      );
      expect(stopsOf(withIt(outside)), {
        AutoSaveStop.notInWords,
      }); // A money amount read from spelled words, even where its span holds
      // the digits.
      final ei = one('kahveye 250 TL harcadım');
      final e = ei.proposal as ExpenseProposal;
      final spelledMoney = ExpenseProposal(
        partIndex: e.partIndex,
        span: e.span,
        income: false,
        amount: e.amount.copyWith(conversion: SourceConversion.wordsToNumber),
        day: e.day,
        note: e.note,
        writtenAt: now,
      );
      expect(
        stopsOf(
          rebuilt(ei, alternatives: [StripAlternative(spelledMoney, ei.input)]),
        ),
        {AutoSaveStop.notInWords},
      );
    });

    test('saved, failed before, opened again after an undo', () {
      final i = one('dün 2 litre su içtim');
      expect(
        stopsOf(i.copyWith(state: StripItemState.saved)),
        contains(AutoSaveStop.notFresh),
      );
      expect(stopsOf(i.copyWith(attempt: 2)), {AutoSaveStop.notFresh});
      expect(stopsOf(i.copyWith(note: StripNote.failed)), {
        AutoSaveStop.notFresh,
      });
      expect(stopsOf(i.copyWith(journalId: 'j-x')), {AutoSaveStop.notFresh});
    });

    test('an unclear amount is asked', () {
      expect(stopsOf(one('dün kahve aldım')), contains(AutoSaveStop.openField));
      // Asked, although the check and the validator saw nothing.
      final i = one('dün 2 litre su içtim');
      final p = i.proposal as MeasureProposal;
      final asked = MeasureProposal(
        partIndex: p.partIndex,
        span: p.span,
        type: p.type,
        value: const SourcedField(key: 'value', spec: QuantitySpec(['ml'])),
        day: p.day,
        writtenAt: now,
      );
      expect(
        stopsOf(rebuilt(i, alternatives: [StripAlternative(asked, i.input)])),
        {AutoSaveStop.openField},
      );
    });

    test('an unclear day is asked', () {
      final i = proposeStory(
        story('03/04 2 litre su içtim', dayFirst: null),
        kinds.all,
        now: now,
      ).single;
      expect(stopsOf(i), contains(AutoSaveStop.openField));
    });

    test('a problem of the validator stops', () {
      final i = one(
        'dün 2 litre su içtim',
      ).copyWith(problems: const [FieldProblem('value', 'range')]);
      expect(stopsOf(i), {AutoSaveStop.openField});
    });

    test('an open gap of the check stops, even when not blocked', () {
      final i = one('dün 2 litre su içtim').copyWith(
        verdict: const SourceVerdict(
          gaps: [SourceGap(0, SourceField.day, 'day')],
          refused: {},
          conversions: {},
        ),
      );
      expect(stopsOf(i), {AutoSaveStop.openField});
    });

    test('a currency the words do not give stops', () {
      final i = one('kahveye 250 TL harcadım').copyWith(
        verdict: const SourceVerdict(
          gaps: [SourceGap(0, SourceField.currency, 'currency', blocked: true)],
          refused: {},
          conversions: {},
        ),
      );
      expect(stopsOf(i), contains(AutoSaveStop.currencyBlocked));
    });

    test('two readings of the same words stop', () {
      final i = one('dün 2 litre su içtim');
      expect(stopsOf(rebuilt(i, alternatives: [i.current, i.current])), {
        AutoSaveStop.alternatives,
      });
    });

    test('a write over a saved record or a likely twin stops', () {
      final i = one('dün 2 litre su içtim');
      const existing = ExistingRecord(
        recordId: 'r1',
        kindId: 'measure',
        summary: '2 l',
      );
      expect(
        stopsOf(
          i.copyWith(
            duplicate: DuplicateVerdict.likely,
            existing: existing,
            conflict: ConflictChoice.replace,
          ),
        ),
        {AutoSaveStop.conflict},
      );
      expect(stopsOf(i.copyWith(duplicate: DuplicateVerdict.known)), {
        AutoSaveStop.conflict,
      });
      expect(stopsOf(i.copyWith(existing: existing)), {AutoSaveStop.conflict});
    });

    test('an item of an automatic source is always a candidate', () {
      final i = rebuilt(
        one('dün 2 litre su içtim'),
        source: SourceRecordRef(
          sourceId: 'health',
          externalId: 'e1',
          readAt: now,
        ),
      );
      expect(stopsOf(i), {AutoSaveStop.source});
    });

    test('a model reading, an unknown reading, voice, paste, example stop', () {
      final i = one('dün 2 litre su içtim');
      expect(stopsOf(i, reading: StoryReading.model), {AutoSaveStop.notStated});
      expect(stopsOf(i, reading: StoryReading.unknown), {
        AutoSaveStop.notStated,
      });
      expect(stopsOf(one('dün 2 litre su içtim', origin: StoryOrigin.voice)), {
        AutoSaveStop.notStated,
      });
      expect(stopsOf(rebuilt(i, origin: StoryOrigin.pasted)), {
        AutoSaveStop.notStated,
      });
      // The input was spoken although the item says typed.
      final spoken = StoryInput(
        inputId: 'in1',
        text: i.input.text,
        ownerRef: 'acct:a',
        writtenAt: now,
        origin: StoryOrigin.voice,
      );
      expect(
        stopsOf(
          rebuilt(i, alternatives: [StripAlternative(i.proposal, spoken)]),
        ),
        {AutoSaveStop.notStated},
      );
      // A model row no part holds.
      final p = i.proposal as MeasureProposal;
      final row = MeasureProposal(
        partIndex: -1,
        span: p.span,
        type: p.type,
        value: p.value,
        day: p.day,
        writtenAt: now,
      );
      expect(
        stopsOf(rebuilt(i, alternatives: [StripAlternative(row, i.input)])),
        {AutoSaveStop.notStated},
      );
      expect(
        stopsOf(rebuilt(i, origin: StoryOrigin.example)),
        contains(AutoSaveStop.notStated),
      );
    });

    test('a kind, version or reading not on the list stops', () {
      final i = one('dün 2 litre su içtim');
      expect(stopsOf(i, noKind: true), {AutoSaveStop.unknownKind});
      expect(stopsOf(i, kind: NewVersion(kinds.byId('measure')!)), {
        AutoSaveStop.unknownKind,
      });
      expect(
        stopsOf(i, kind: kinds.byId('expense')),
        contains(AutoSaveStop.unknownKind),
      );
      final ei = one('kahveye 250 TL harcadım');
      final e = ei.proposal as ExpenseProposal;
      final income = ExpenseProposal(
        partIndex: e.partIndex,
        span: e.span,
        income: true,
        amount: e.amount,
        day: e.day,
        note: e.note,
        writtenAt: now,
      );
      expect(
        stopsOf(
          rebuilt(ei, alternatives: [StripAlternative(income, ei.input)]),
        ),
        {AutoSaveStop.unknownKind},
      );
      final mood = MeasureProposal(
        partIndex: 0,
        span: const SourceSpan(0, 3),
        type: MeasureType.mood,
        value: const SourcedField(
          key: 'value',
          spec: QuantitySpec(['score']),
          value: Quantity(3, 'score'),
          span: SourceSpan(0, 1),
        ),
        day: (i.proposal as MeasureProposal).day,
        writtenAt: now,
      );
      expect(
        stopsOf(rebuilt(i, alternatives: [StripAlternative(mood, i.input)])),
        contains(AutoSaveStop.unknownKind),
      );
    });

    test('a field not on the list stops', () {
      final i = one('kahveye 250 TL harcadım');
      final wide = rebuilt(
        i,
        alternatives: [StripAlternative(Wider(i.proposal), i.input)],
      );
      expect(stopsOf(wide), contains(AutoSaveStop.unknownField));
      final strict = {
        ...readyList,
        'expense': AutoSaveKind(
          version: 1,
          required: const {'amount', 'day', 'payee'},
          optional: const {'note'},
          reading: readyList['expense']!.reading,
          ready: true,
        ),
      };
      expect(stopsOf(i, list: strict), {AutoSaveStop.unknownField});
    });

    test('a value not in the words stops: a fix, the profile currency, a '
        'day no word names', () {
      final i = one('dün 2 litre su içtim');
      final fixed = i.proposal.withField('value', const Quantity(3000, 'ml'));
      expect(
        stopsOf(rebuilt(i, alternatives: [StripAlternative(fixed, i.input)])),
        contains(AutoSaveStop.notInWords),
      );
      final p = i.proposal as MeasureProposal;
      final silentDay = MeasureProposal(
        partIndex: p.partIndex,
        span: p.span,
        type: p.type,
        value: p.value,
        day: const SourcedField(
          key: 'day',
          spec: DaySpec(),
          value: '2026-03-07',
          conversion: SourceConversion.dayWords,
        ),
        writtenAt: now,
      );
      expect(
        stopsOf(
          rebuilt(i, alternatives: [StripAlternative(silentDay, i.input)]),
        ),
        {AutoSaveStop.notInWords},
      );
      final e = one('kahveye 250 TL harcadım').proposal as ExpenseProposal;
      final profile = ExpenseProposal(
        partIndex: e.partIndex,
        span: e.span,
        income: false,
        amount: e.amount.copyWith(conversion: SourceConversion.profileCurrency),
        day: e.day,
        note: e.note,
        writtenAt: now,
      );
      final ei = one('kahveye 250 TL harcadım');
      expect(
        stopsOf(
          rebuilt(ei, alternatives: [StripAlternative(profile, ei.input)]),
        ),
        {AutoSaveStop.notInWords},
      );
    });

    test('more than three records of one input is a bulk input', () {
      final i = one('dün 2 litre su içtim');
      expect(stopsOf(i, count: kAutoSaveMostPerInput), isEmpty);
      expect(stopsOf(i, count: kAutoSaveMostPerInput + 1), {AutoSaveStop.bulk});
      expect(stopsOf(i, count: 0), {AutoSaveStop.bulk});
    });
  });

  test('the history knows a write saved without asking', () {
    JournalEntry entry(WriteOrigin o, {String? undoOf}) => JournalEntry(
      journalId: 'j-1',
      ts: 0,
      source: WriteSource.chat,
      origin: o,
      kind: 'health_entry',
      op: WriteOp.create,
      recordId: 'r',
      occurredAt: 0,
      status: JournalStatus.applied,
      stepCount: 1,
      schemaVersion: 1,
      inverseEnc: JournalEntry.emptyInverse,
      undoOf: undoOf,
    );
    expect(savedWithoutAsking(entry(WriteOrigin.unconfirmed)), isTrue);
    expect(savedWithoutAsking(entry(WriteOrigin.confirmed)), isFalse);
    expect(
      savedWithoutAsking(entry(WriteOrigin.unconfirmed, undoOf: 'j-0')),
      isFalse,
    );
  });
}
