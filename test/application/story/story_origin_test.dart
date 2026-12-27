// L2-063 — origin label, the way back to the words, and the entity link of an
// expense with a choice on a name clash.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../support/story/fake_origin_store.dart';

final now = DateTime(2026, 3, 10, 21);

class _Gate implements JournaledWriter {
  final rows = <String, String>{};
  final undone = <String>{};
  bool failNext = false;

  @override
  Future<WriteResult> run(TxWrite w, Future<void> Function() apply) async {
    final id = 'j-${w.idempotencyKey}';
    if (failNext) {
      failNext = false;
      return WriteResult(status: WriteStatus.rolledBack, journalId: id);
    }
    if (rows.containsKey(id)) {
      return WriteResult(
        status: WriteStatus.applied,
        journalId: id,
        duplicate: true,
      );
    }
    await apply();
    rows[id] = w.ownerRef;
    return WriteResult(status: WriteStatus.applied, journalId: id);
  }

  @override
  Future<UndoResult> undo(String journalId, {required String ownerRef}) async {
    final owner = rows[journalId];
    if (owner == null) return const UndoResult(UndoStatus.unknown);
    if (owner != ownerRef) return const UndoResult(UndoStatus.foreignOwner);
    if (!undone.add(journalId)) return const UndoResult(UndoStatus.duplicate);
    return UndoResult(UndoStatus.undone, journalId: 'j-undo-$journalId');
  }
}

/// Movements in memory over the gate.
class _Port implements ExpenseMovementPort {
  final written = <String>[];

  @override
  Future<WriteResult> writeMovement(
    KindWriteContext c, {
    required Money amount,
    required String day,
    required bool income,
    required String note,
  }) => c.gate.run(
    TxWrite(
      kind: 'finance_tx',
      op: c.op,
      recordId: c.recordId,
      ownerRef: c.ownerRef,
      source: c.source,
      occurredAt: c.occurredAt.millisecondsSinceEpoch,
      idempotencyKey: c.key,
    ),
    () async => written.add(c.recordId),
  );

  @override
  Future<void> settle(String ownerRef, String day) async {}

  @override
  Future<Map<String, num>> spend(
    String ownerRef,
    String day,
    TotalPeriod p,
  ) async => const {};

  @override
  Future<List<ExistingRecord>> movementsOn(String ownerRef, String day) async =>
      const [];
}

StoryInput story(String text, {String id = 'in1', String owner = 'acct:a'}) =>
    StoryInput(
      inputId: id,
      text: text,
      ownerRef: owner,
      writtenAt: now,
      appLanguage: 'tr',
      profileCurrency: 'TRY',
    );

const ayse = EntityRef(kind: EntityKind.person, id: 'p1', label: 'Ayşe');
const aliPerson = EntityRef(kind: EntityKind.person, id: 'p2', label: 'Ali');
const aliAccount = EntityRef(kind: EntityKind.account, id: 'a1', label: 'Ali');
const aliVeli = EntityRef(kind: EntityKind.person, id: 'p3', label: 'Ali Veli');
const isil = EntityRef(kind: EntityKind.person, id: 'p4', label: 'Işıl');

void main() {
  late _Gate gate;
  late _Port port;
  late FakeOriginStore origins;
  late FakeEntityDirectory dir;
  late StoryKinds kinds;
  late StoryCommit commit;
  late String active;

  setUp(() {
    active = 'acct:a';
    gate = _Gate();
    port = _Port();
    origins = FakeOriginStore();
    dir = FakeEntityDirectory({
      'acct:a': [ayse, aliPerson, aliAccount, isil],
      'acct:b': [aliVeli],
    });
    kinds = StoryKinds.forTest([ExpenseKind(port: port, entities: dir)]);
    commit = StoryCommit(
      kinds: kinds,
      activeOwner: () => active,
      isUndone: (j) async => gate.undone.contains(j),
      gate: () => gate,
      origins: () => origins,
    );
  });

  Future<StripItem> one(String text, {String owner = 'acct:a'}) async {
    final items = proposeStory(story(text, owner: owner), kinds.all, now: now);
    expect(items, hasLength(1), reason: text);
    return commit.prepare(items.single, now);
  }

  group('origin label', () {
    test('amount, currency and day in the words: said', () async {
      final item = await one('dün 250 TL harcadım');
      expect(originOf(item), RecordOrigin.said);
    });

    test('a day the story did not name: inferred, until the person sets '
        'it', () async {
      final item = await one('250 TL harcadım');
      expect(item.proposal.field('day')!.span, isNull);
      expect(originOf(item), RecordOrigin.inferred);
      final fixed = commit.fix(item, 'day', '2026-03-10', now);
      expect(originOf(fixed), RecordOrigin.said);
    });

    test('the profile currency: inferred', () {
      const amount = SourcedField(
        key: 'amount',
        spec: MoneySpec(),
        value: Money(100, 'TRY'),
        conversion: SourceConversion.profileCurrency,
      );
      final item = StripItem(
        itemId: 'x',
        alternatives: [
          StripAlternative(_Plain([amount]), story('100')),
        ],
        verdict: _empty,
      );
      expect(originOf(item), RecordOrigin.inferred);
      final named = StripItem(
        itemId: 'x',
        alternatives: [
          StripAlternative(
            _Plain([
              amount.copyWith(conversion: SourceConversion.wordsToNumber),
            ]),
            story('yüz'),
          ),
        ],
        verdict: _empty,
      );
      expect(originOf(named), RecordOrigin.said);
    });

    test('a source record: fromSource, with no story words', () {
      final item = StripItem(
        itemId: 'src:health:1',
        alternatives: [StripAlternative(_Plain(const []), story('secret'))],
        verdict: _empty,
        source: SourceRecordRef(
          sourceId: 'health',
          externalId: '1',
          readAt: now,
        ),
      );
      expect(originOf(item), RecordOrigin.fromSource);
      final ref = originRefOf(item);
      expect(ref.story, '');
      expect(ref.words, '');
    });
  });

  group('the way back to the words', () {
    test('choose keeps the sentence under the journal id, once; undo forgets '
        'it', () async {
      final item = await one('dün kahveye 85 TL verdim');
      final saved = await commit.choose(item, ownerRefNow: 'acct:a');
      expect(saved.state, StripItemState.saved);
      final ref = await origins.of('acct:a', saved.journalId!);
      expect(ref, isNotNull);
      expect(ref!.story, 'dün kahveye 85 TL verdim');
      expect(ref.words, isNotEmpty);
      expect(ref.story.contains(ref.words), isTrue);
      expect(ref.inputId, 'in1');
      expect(ref.itemId, item.itemId);
      expect(ref.kindId, 'expense');
      expect(ref.origin, RecordOrigin.said);
      // A second choose of the same item: one movement, one entry.
      final again = await commit.choose(item, ownerRefNow: 'acct:a');
      expect(again.note, StripNote.duplicate);
      expect(port.written, hasLength(1));
      expect(origins.count, 1);
      // Another owner never reads it.
      expect(await origins.of('acct:b', saved.journalId!), isNull);
      await commit.undo(saved, ownerRefNow: 'acct:a');
      expect(await origins.of('acct:a', saved.journalId!), isNull);
    });

    test('nothing written: nothing kept', () async {
      final item = await one('dün 85 TL harcadım');
      final foreign = await commit.choose(item, ownerRefNow: 'acct:b');
      expect(foreign.note, StripNote.foreignOwner);
      expect(origins.count, 0);
      final asked = commit.fix(item, 'amount', null, now);
      expect(asked.canChoose, isFalse);
      await commit.choose(asked, ownerRefNow: 'acct:a');
      expect(origins.count, 0);
    });

    test('a store that fails never changes the answer of the write or the '
        'undo', () async {
      origins.broken = true;
      final item = await one('dün 85 TL harcadım');
      final saved = await commit.choose(item, ownerRefNow: 'acct:a');
      expect(saved.state, StripItemState.saved);
      expect(port.written, hasLength(1));
      final u = await commit.undo(saved, ownerRefNow: 'acct:a');
      expect(u.state, StripItemState.undone);
    });

    test('the entry is kept before the write; when that failed it stays '
        'missing (a restore never makes one from a rebuilt item), the next '
        'choose of the same item adds it once', () async {
      final item = await one('dün 85 TL harcadım');
      // Both tries of the save fail.
      origins.broken = true;
      final saved = await commit.choose(item, ownerRefNow: 'acct:a');
      origins.broken = false;
      expect(saved.state, StripItemState.saved);
      expect(origins.count, 0);
      final back = await commit.restore(
        [item],
        isApplied: (j) async => gate.rows.containsKey(j),
        isUndone: (j) async => gate.undone.contains(j),
      );
      expect(back.single.state, StripItemState.saved);
      expect(origins.count, 0);
      final again = await commit.choose(item, ownerRefNow: 'acct:a');
      expect(again.note, StripNote.duplicate);
      expect(port.written, hasLength(1));
      expect(origins.count, 1);
    });

    test('L2-067: a link that cannot be kept is said on the saved item, and '
        'goes with its undo', () async {
      final linked = await one('dün Işıl için 40 TL verdim');
      expect((linked.proposal as ExpenseProposal).entityRef, isil);
      origins.broken = true;
      final saved = await commit.choose(linked, ownerRefNow: 'acct:a');
      expect(saved.state, StripItemState.saved);
      expect(saved.note, StripNote.none);
      expect(saved.linkLost, isTrue);
      expect(port.written, hasLength(1));
      final undone = await commit.undo(saved, ownerRefNow: 'acct:a');
      expect(undone.linkLost, isFalse);
      // Saved again once the store answers: the link is kept.
      origins.broken = false;
      final again = await commit.choose(
        commit.reopen(undone),
        ownerRefNow: 'acct:a',
      );
      expect(again.state, StripItemState.saved);
      expect(again.linkLost, isFalse);
      expect((await origins.of('acct:a', again.journalId!))?.entity, isil);
    });

    test('L2-067: a store that fails once keeps the link on the second try '
        'of the same save', () async {
      final linked = await one('dün Işıl için 40 TL verdim');
      origins.failNextPut = true;
      final saved = await commit.choose(linked, ownerRefNow: 'acct:a');
      expect(saved.linkLost, isFalse);
      expect((await origins.of('acct:a', saved.journalId!))?.entity, isil);
      expect(origins.count, 1);
      expect(port.written, hasLength(1));
    });

    test('L2-067: a record without a link has none to lose', () async {
      origins.broken = true;
      final item = await one('dün 85 TL harcadım');
      final saved = await commit.choose(item, ownerRefNow: 'acct:a');
      expect(saved.state, StripItemState.saved);
      expect(saved.linkLost, isFalse);
    });

    test('a write that wrote nothing takes its entry back', () async {
      final item = await one('dün 85 TL harcadım');
      gate.failNext = true;
      final failed = await commit.choose(item, ownerRefNow: 'acct:a');
      expect(failed.note, StripNote.failed);
      expect(origins.count, 0);
      kinds = StoryKinds.forTest([ExpenseKind(port: _NoPort())]);
      final r = await StoryCommit(
        kinds: kinds,
        activeOwner: () => active,
        isUndone: (j) async => false,
        gate: () => gate,
        origins: () => origins,
      ).choose(item, ownerRefNow: 'acct:a');
      expect(r.note, StripNote.rejected);
      expect(origins.count, 0);
    });

    test('a long story keeps its first characters, the span clipped', () {
      final long = 'a' * 5000;
      final item = StripItem(
        itemId: 'x',
        alternatives: [
          StripAlternative(
            _Plain(const [], const SourceSpan(3990, 4100)),
            story(long),
          ),
        ],
        verdict: _empty,
      );
      final ref = originRefOf(item);
      expect(ref.story.length, StoryOriginRef.maxStory);
      expect((ref.start, ref.end), (3990, 4000));
    });

    test('json round trip; a broken entry is no entry', () {
      const ref = StoryOriginRef(
        inputId: 'in1',
        itemId: 'in1:0:0',
        kindId: 'expense',
        origin: RecordOrigin.inferred,
        story: 'Ali ile 50 TL',
        start: 0,
        end: 3,
        entity: aliPerson,
      );
      expect(StoryOriginRef.fromJson(ref.toJson()), ref);
      final noEntity = StoryOriginRef.fromJson(
        {...ref.toJson()}..remove('entity'),
      );
      expect(noEntity!.entity, isNull);
      for (final bad in <Object?>[
        null,
        'x',
        {...ref.toJson(), 'origin': 'guess'},
        {
          ...ref.toJson(),
          'span': [2, 1],
        },
        {
          ...ref.toJson(),
          'span': [0, 99],
        },
        {
          ...ref.toJson(),
          'span': [0],
        },
        {...ref.toJson(), 'story': 3},
        {...ref.toJson(), 'input': null},
      ]) {
        expect(StoryOriginRef.fromJson(bad), isNull, reason: '$bad');
      }
      expect(
        EntityRef.fromJson({'kind': 'person', 'id': '', 'label': 'x'}),
        isNull,
      );
      expect(
        EntityRef.fromJson({'kind': 'pet', 'id': '1', 'label': 'x'}),
        isNull,
      );
    });
  });

  group('entity link', () {
    test('one entity of that name: linked to its words, kept with the '
        'sentence', () async {
      final item = await one("dün Ayşe'ye 200 TL verdim");
      final p = item.proposal as ExpenseProposal;
      expect(p.entityRef, ayse);
      final span = p.entity!.span!;
      expect(span.of(item.input.text), 'Ayşe');
      expect(item.canChoose, isTrue);
      final saved = await commit.choose(item, ownerRefNow: 'acct:a');
      expect((await origins.of('acct:a', saved.journalId!))!.entity, ayse);
      expect(port.written, hasLength(1));
    });

    test('two of one name: asked, never chosen alone; the person picks one '
        'or none', () async {
      final item = await one('dün Ali ile 120 TL harcadım');
      final p = item.proposal as ExpenseProposal;
      expect(p.entity!.value, isNull);
      final spec = p.entity!.spec as EntitySpec;
      expect(spec.candidates, [aliPerson, aliAccount]);
      expect(spec.options, [
        'entity:person:p2',
        'entity:account:a1',
        noEntityOption,
      ]);
      expect(item.problems, contains(const FieldProblem('entity', 'choose')));
      expect(item.canChoose, isFalse);
      final blocked = await commit.choose(item, ownerRefNow: 'acct:a');
      expect(blocked.note, StripNote.rejected);
      expect(port.written, isEmpty);

      final picked = commit.fix(item, 'entity', 'entity:account:a1', now);
      expect((picked.proposal as ExpenseProposal).entityRef, aliAccount);
      expect(picked.canChoose, isTrue);
      // A prepare after the choice keeps the person's answer.
      final again = await commit.prepare(picked, now);
      expect((again.proposal as ExpenseProposal).entityRef, aliAccount);
      final saved = await commit.choose(again, ownerRefNow: 'acct:a');
      final ref = await origins.of('acct:a', saved.journalId!);
      expect(ref!.entity, aliAccount);
      expect(ref.origin, RecordOrigin.said);

      final none = commit.fix(item, 'entity', noEntityOption, now);
      expect(
        (none.proposal as ExpenseProposal).entity!.value,
        const NoEntity(),
      );
      expect((none.proposal as ExpenseProposal).entityRef, isNull);
      expect(none.canChoose, isTrue);
    });

    test('a link the words did not offer is never taken', () async {
      final item = await one('dün Ali ile 120 TL harcadım');
      for (final v in <Object?>[ayse, 'entity:person:p1', 'Ali', 3, null]) {
        final f = commit.fix(item, 'entity', v, now);
        expect(
          (f.proposal as ExpenseProposal).entity!.value,
          isNull,
          reason: '$v',
        );
        expect(f.canChoose, isFalse);
      }
      final linked = await one("dün Ayşe'ye 200 TL verdim");
      final kept = commit.fix(linked, 'entity', ayse, now);
      expect((kept.proposal as ExpenseProposal).entityRef, ayse);
      final other = commit.fix(linked, 'entity', isil, now);
      expect((other.proposal as ExpenseProposal).entityRef, isNull);
      expect(other.canChoose, isFalse);
    });

    test('no name, no directory, a directory that fails: no link, no '
        'question, the expense stays choosable', () async {
      final plain = await one('dün 85 TL harcadım');
      expect((plain.proposal as ExpenseProposal).entity, isNull);
      expect(plain.canChoose, isTrue);
      dir.broken = true;
      final failed = await one('dün Ali ile 120 TL harcadım');
      expect((failed.proposal as ExpenseProposal).entity, isNull);
      expect(failed.canChoose, isTrue);
      kinds = StoryKinds.forTest([ExpenseKind(port: port)]);
      commit = StoryCommit(
        kinds: kinds,
        activeOwner: () => active,
        isUndone: (j) async => false,
        gate: () => gate,
        origins: () => origins,
      );
      final unbound = await one('dün Ali ile 120 TL harcadım');
      expect((unbound.proposal as ExpenseProposal).entity, isNull);
    });

    test("only the owner's own entities are read", () async {
      active = 'acct:b';
      final item = await one('dün Ali ile 120 TL harcadım', owner: 'acct:b');
      expect(dir.asked, ['acct:b']);
      // b has only "Ali Veli": "Ali" alone is not that name.
      expect((item.proposal as ExpenseProposal).entity, isNull);
      active = 'acct:a';
      final foreign = await commit.prepare(
        proposeStory(
          story('dün Ali ile 120 TL', owner: 'acct:b'),
          kinds.all,
          now: now,
        ).single,
        now,
      );
      expect(foreign.note, StripNote.foreignOwner);
      expect(dir.asked, ['acct:b']);
    });
  });

  group('names in the words', () {
    test('whole words only, case and every form of i folded', () {
      expect(entityMentionIn('Alican ile', [aliPerson]), isNull);
      expect(entityMentionIn('kalibre', [aliPerson]), isNull);
      expect(entityMentionIn("ALİ'ye", [aliPerson])!.candidates, [aliPerson]);
      expect(entityMentionIn('işil ile', [isil])!.candidates, [isil]);
      expect(entityMentionIn('IŞIL ile', [isil])!.candidates, [isil]);
      final m = entityMentionIn('dün Ayşe ile', [ayse])!;
      expect('dün Ayşe ile'.substring(m.start, m.end), 'Ayşe');
      expect(
        entityMentionIn('x', [
          const EntityRef(kind: EntityKind.place, id: 'e', label: '  '),
        ]),
        isNull,
      );
    });

    test('a thing of four letters or more takes a Turkish ending (L2-067), '
        'a person never does', () {
      const car = EntityRef(kind: EntityKind.thing, id: 't1', label: 'araba');
      const fridge = EntityRef(
        kind: EntityKind.thing,
        id: 't2',
        label: 'buzdolabı',
      );
      const tv = EntityRef(kind: EntityKind.thing, id: 't3', label: 'TV');
      final m = entityMentionIn('arabaya 40 dolar benzin', [car])!;
      expect(m.candidates, [car]);
      expect('arabaya 40 dolar benzin'.substring(m.start, m.end), 'araba');
      expect(entityMentionIn('buzdolabının tamiri', [fridge])!.candidates, [
        fridge,
      ]);
      expect(entityMentionIn('arabamın lastiği', [car])!.candidates, [car]);
      expect(entityMentionIn('arabadaki koku', [car])!.candidates, [car]);
      // Only plural, possessive and case endings: a new word is not it.
      expect(entityMentionIn('arabacıya ödedim', [car]), isNull);
      const book = EntityRef(kind: EntityKind.thing, id: 't4', label: 'Kitap');
      expect(entityMentionIn('kitapçıda 40 dolar', [book]), isNull);
      expect(entityMentionIn('arabalarımızdakiler', [car]), isNull);
      expect(entityMentionIn('araba2', [car]), isNull);
      // A short name takes no ending; a person's name none at all.
      expect(entityMentionIn('tvye', [tv]), isNull);
      const ayla = EntityRef(kind: EntityKind.person, id: 'p9', label: 'Ayla');
      expect(entityMentionIn('Aylanın', [ayla]), isNull);
      expect(EntityRef.fromJson(car.toJson()), car);
    });

    test('a name inside a longer one counts once with it', () {
      final m = entityMentionIn('Ali Veli ile', [aliPerson, aliVeli])!;
      expect(m.candidates, [aliVeli]);
    });

    test('two different names: both offered, the first one placed', () {
      final m = entityMentionIn('Işıl ve Ayşe ile', [ayse, isil])!;
      expect(m.candidates, [isil, ayse]);
      expect(m.start, 0);
    });

    test('a later whole-word place of a name is found after a part-word '
        'one', () {
      final m = entityMentionIn('Alican ve Ali', [aliPerson])!;
      expect(m.start, 10);
    });
  });

  group('review answers', () {
    test('a model amount whose currency came from the profile: inferred, '
        'also with its number in the words', () async {
      final items = proposeStory(
        story('dün kahveye 85 verdim'),
        kinds.all,
        now: now,
        modelRows: [
          {
            'type': 'finance_tx',
            'part': 0,
            'date': '2026-03-09',
            'data': {'tx_type': 'expense', 'amount': 85},
          },
        ],
      );
      final amount = items.single.proposal.field('amount')!;
      expect(amount.conversion, SourceConversion.profileCurrency);
      expect(amount.span, isNotNull);
      expect(originOf(items.single), RecordOrigin.inferred);
    });

    test('choose prepares first: a clash is asked even when the surface did '
        'not prepare', () async {
      final raw = proposeStory(
        story('dün Ali ile 120 TL harcadım'),
        kinds.all,
        now: now,
      ).single;
      expect(raw.canChoose, isTrue);
      final r = await commit.choose(raw, ownerRefNow: 'acct:a', now: now);
      expect(r.note, StripNote.rejected);
      expect(r.problems, contains(const FieldProblem('entity', 'choose')));
      expect(port.written, isEmpty);
      // An unprepared single link is linked by the choose itself.
      final one = proposeStory(
        story("dün Ayşe'ye 200 TL verdim"),
        kinds.all,
        now: now,
      ).single;
      final saved = await commit.choose(one, ownerRefNow: 'acct:a', now: now);
      expect(saved.state, StripItemState.saved);
      expect((await origins.of('acct:a', saved.journalId!))!.entity, ayse);
    });

    test('a duplicate answer and a restore never replace the entry of the '
        'first write', () async {
      final item = await one('dün Ali ile 120 TL harcadım');
      final picked = commit.fix(item, 'entity', 'entity:account:a1', now);
      final saved = await commit.choose(picked, ownerRefNow: 'acct:a');
      final jid = saved.journalId!;
      expect((await origins.of('acct:a', jid))!.entity, aliAccount);
      final puts = origins.puts;
      // Rebuilt after a restart without the choice: the entry stays.
      final rebuilt = proposeStory(
        story('dün Ali ile 120 TL harcadım'),
        kinds.all,
        now: now,
      ).single;
      final back = await commit.restore(
        [rebuilt],
        isApplied: (j) async => gate.rows.containsKey(j),
        isUndone: (j) async => gate.undone.contains(j),
      );
      expect(back.single.state, StripItemState.saved);
      expect(origins.puts, puts);
      expect((await origins.of('acct:a', jid))!.entity, aliAccount);
      // The same key answered duplicate: the entry stays too.
      final again = commit.fix(item, 'entity', noEntityOption, now);
      final dup = await commit.choose(again, ownerRefNow: 'acct:a');
      expect(dup.note, StripNote.duplicate);
      expect((await origins.of('acct:a', jid))!.entity, aliAccount);
      expect(port.written, hasLength(1));
    });

    test('the entry names its record; a permanent delete finds it, a restore '
        'never brings it back', () async {
      final item = await one('dün 85 TL harcadım');
      final saved = await commit.choose(item, ownerRefNow: 'acct:a');
      final ref = (await origins.of('acct:a', saved.journalId!))!;
      expect(ref.recordId, port.written.single);
      await origins.forgetRecord('acct:a', ref.recordId!);
      expect(origins.count, 0);
      await commit.restore(
        [item],
        isApplied: (j) async => gate.rows.containsKey(j),
        isUndone: (j) async => gate.undone.contains(j),
      );
      expect(origins.count, 0);
    });

    test('a forget that failed at the undo is done by the next restore; '
        'reopen and choose again keep one entry', () async {
      final item = await one('dün 85 TL harcadım');
      final saved = await commit.choose(item, ownerRefNow: 'acct:a');
      origins.broken = true;
      final u = await commit.undo(saved, ownerRefNow: 'acct:a');
      expect(u.state, StripItemState.undone);
      origins.broken = false;
      expect(origins.count, 1);
      await commit.restore(
        [item],
        isApplied: (j) async => gate.rows.containsKey(j),
        isUndone: (j) async => gate.undone.contains(j),
      );
      expect(origins.count, 0);
      final again = await commit.choose(
        commit.reopen(u),
        ownerRefNow: 'acct:a',
      );
      expect(again.state, StripItemState.saved);
      expect(origins.count, 1);
      expect(port.written, hasLength(2));
    });

    test(
      'a restore for an owner not signed in keeps nothing in that scope',
      () async {
        // Prepared while another account was signed in (a stale note), then
        // chosen by its owner: written.
        final item = await one('dün 85 TL harcadım', owner: 'guest');
        expect(item.note, StripNote.foreignOwner);
        active = 'guest';
        // Both tries of the save fail.
        origins.broken = true;
        final saved = await commit.choose(item, ownerRefNow: 'guest');
        origins.broken = false;
        expect(saved.state, StripItemState.saved);
        expect(origins.count, 0);
        active = 'acct:a';
        await commit.restore(
          [item],
          isApplied: (j) async => gate.rows.containsKey(j),
          isUndone: (j) async => gate.undone.contains(j),
        );
        expect(origins.count, 0);
      },
    );

    test('the kept link is the offered one, with its own label', () async {
      final item = await one('dün Ali ile 120 TL harcadım');
      const stale = EntityRef(
        kind: EntityKind.account,
        id: 'a1',
        label: 'old name',
      );
      final f = commit.fix(item, 'entity', stale, now);
      expect((f.proposal as ExpenseProposal).entityRef!.label, 'Ali');
      final linked = await one("dün Ayşe'ye 200 TL verdim");
      const ayseOld = EntityRef(
        kind: EntityKind.person,
        id: 'p1',
        label: 'Ayse old',
      );
      final k = commit.fix(linked, 'entity', ayseOld, now);
      expect((k.proposal as ExpenseProposal).entityRef!.label, 'Ayşe');
    });

    test('words the person changed drop a chosen link', () async {
      final item = await one('dün Ali ile 120 TL harcadım');
      final picked = commit.fix(item, 'entity', 'entity:person:p2', now);
      final note = commit.fix(picked, 'note', '120 TL market', now);
      final ready = await commit.prepare(note, now);
      expect((ready.proposal as ExpenseProposal).entity, isNull);
    });
  });
}

/// A family that refuses every write.
class _NoPort extends _Port {
  @override
  Future<WriteResult> writeMovement(
    KindWriteContext c, {
    required Money amount,
    required String day,
    required bool income,
    required String note,
  }) async => const WriteResult(status: WriteStatus.rejected, error: 'x');
}

/// A proposal with the given fields only.
class _Plain extends Proposal {
  _Plain(this.fields, [this.span = const SourceSpan(0, 0)]);
  @override
  final List<SourcedField> fields;
  @override
  final SourceSpan span;
  @override
  String get kindId => 'plain';
  @override
  int get partIndex => 0;
  @override
  Proposal withField(String key, Object? value) => this;
  @override
  Map<String, Object?> toJson() => const {};
}

const _empty = SourceVerdict(gaps: [], refused: {}, conversions: {});
