// L2-083 — a person told in a story becomes a card of the people screen only
// through the real start of the write gate (its binding and its executor in
// the gate's chain): the item asks before anything is stored and is never
// saved without asking; a retry is no second card; undo takes it away; a
// name the owner already has is asked (which one, or a new person), never
// joined by itself; another owner is refused and reads nothing; with
// relationships not answered or learning off nothing is offered. Invented
// names and words only.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/person_kind.dart';
import 'package:lifeos/application/story/kinds/person_story_port.dart';
import 'package:lifeos/application/story/no_confirm.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/repositories/write/person_card_writes.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/features/brain/domain/person_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;
  const people = PeopleStore();

  Future<void> start(Map<String, Object> prefs) async {
    SharedPreferences.setMockInitialValues(prefs);
    await h.setUp();
    // The binding reads the answers of memory once they are loaded.
    await SharedPreferences.getInstance();
    await Future<void>.delayed(Duration.zero);
    // The kind without its own port: it uses the bound one.
    kinds = StoryKinds.forTest([PersonKind()]);
  }

  tearDown(h.tearDown);

  Future<StripItem> item(String text, {String id = 'in-1'}) =>
      h.commit(kinds).prepare(h.items(kinds, text, id: id).single, h.now);

  List<String> names([String scope = 'user-a']) => [
    for (final c in people.list(scope: scope)) c.name,
  ];

  Future<void> putCard(String id, String name, String said) =>
      Hive.box<dynamic>('lifeos').put(PeopleStore.keyOf('user-a'), [
        ...?(Hive.box<dynamic>('lifeos').get(PeopleStore.keyOf('user-a'))
            as List?),
        {
          'id': id,
          'name': name,
          'isRole': false,
          'createdAt': '2026-10-01T00:00:00.000Z',
          'mentions': [
            {'date': '2026-10-01', 'snippet': said},
          ],
        },
      ]);

  group('relationships on', () {
    setUp(() => start({'memory.sensitive.relationships': true}));

    test('start binds the person port; a reset clears it', () {
      expect(PersonStoryPorts.current, isA<GatePersonStoryPort>());
      WriteGateRuntime.resetForTest();
      expect(PersonStoryPorts.current, isNull);
    });

    test('a new person is one card only on the choose; a retry is no '
        'second card; undo takes it away', () async {
      final it = await item("Ayşe'yle kahve içtim");
      expect(it.proposal.kindId, PersonKind.kindId);
      expect(it.canChoose, isTrue, reason: '${it.problems}');
      expect((it.proposal as PersonProposal).cardValue, const NoEntity());
      // Asked first: shown, nothing stored, never saved without asking.
      expect(names(), isEmpty);
      expect(
        autoSaveStops(
          it,
          kind: kinds.byId(PersonKind.kindId),
          reading: StoryReading.words,
          itemsOfInput: 1,
        ),
        contains(AutoSaveStop.unknownKind),
      );

      final c = h.commit(kinds);
      final saved = await c.choose(it, ownerRefNow: a, now: h.now);
      expect(saved.state, StripItemState.saved, reason: '${saved.note}');
      expect(names(), ['Ayşe']);
      final card = people.list(scope: 'user-a').single;
      expect(card.mentions.single.snippet, "Ayşe'yle kahve içtim");
      expect(card.mentions.single.date, '2026-12-24');
      expect((await h.db.select(h.db.writeJournals).get()).map((r) => r.kind), [
        kPersonCardKind,
      ]);

      final again = await c.choose(it, ownerRefNow: a, now: h.now);
      expect(again.note, StripNote.duplicate);
      expect(names(), ['Ayşe']);

      final undone = await c.undo(saved, ownerRefNow: a);
      expect(undone.state, StripItemState.undone);
      expect(names(), isEmpty);
    });

    test('the people screen is told: a card made through the gate shows, '
        'its undo takes it away', () async {
      final box = ProviderContainer();
      addTearDown(box.dispose);
      final seen = <List<String>>[];
      box.listen<List<PersonCard>>(
        personCardsProvider,
        (_, next) => seen.add([for (final c in next) c.name]),
        fireImmediately: true,
      );
      expect(seen.last, isEmpty);
      final c = h.commit(kinds);
      final saved = await c.choose(
        await item("Ayşe'yle kahve içtim"),
        ownerRefNow: a,
        now: h.now,
      );
      expect(saved.state, StripItemState.saved, reason: '${saved.note}');
      await Future<void>.delayed(Duration.zero);
      box.read(personCardsProvider);
      expect(seen.last, ['Ayşe']);
      await c.undo(saved, ownerRefNow: a);
      await Future<void>.delayed(Duration.zero);
      box.read(personCardsProvider);
      expect(seen.last, isEmpty);
    });

    test('the same words told again in another input: the card of the first '
        'is asked, no second card made without asking', () async {
      final c = h.commit(kinds);
      final first = await item("Ayşe'yle kahve içtim");
      final saved = await c.choose(first, ownerRefNow: a, now: h.now);
      expect(saved.state, StripItemState.saved, reason: '${saved.note}');
      final made = people.list(scope: 'user-a').single;

      final second = await item("Ayşe'yle kahve içtim", id: 'in-2');
      final p = second.proposal as PersonProposal;
      expect(p.cardValue, isNull, reason: 'asked, not "a new person"');
      expect(second.canChoose, isFalse);
      final spec = p.card!.spec as EntitySpec;
      expect(spec.candidates.map((e) => e.id), [made.id]);
      final refused = await c.choose(second, ownerRefNow: a, now: h.now);
      expect(refused.state, isNot(StripItemState.saved));
      expect(names(), ['Ayşe']);
    });

    test('a name the owner has is asked, never joined by itself; the picked '
        'card gets the mention, undo puts it back as it was', () async {
      await putCard('c1', 'Ayşe', 'okuldan Ayşe');
      final it = await item("Ayşe'yle yürüdük");
      final p = it.proposal as PersonProposal;
      expect(p.cardValue, isNull);
      expect(it.canChoose, isFalse);
      final spec = p.card!.spec as EntitySpec;
      expect(spec.candidates.map((e) => e.id), ['c1']);
      expect(spec.candidates.single.label, contains('okuldan Ayşe'));

      // Chosen without an answer: nothing is written.
      final c = h.commit(kinds);
      final refused = await c.choose(it, ownerRefNow: a, now: h.now);
      expect(refused.state, isNot(StripItemState.saved));
      expect(people.list(scope: 'user-a').single.mentions, hasLength(1));

      final picked = c.fix(
        it,
        'card',
        entityOptionOf(spec.candidates.single),
        h.now,
      );
      final saved = await c.choose(picked, ownerRefNow: a, now: h.now);
      expect(saved.state, StripItemState.saved, reason: '${saved.note}');
      final card = people.list(scope: 'user-a').single;
      expect(card.id, 'c1');
      expect(card.mentions.map((m) => m.snippet), [
        'okuldan Ayşe',
        "Ayşe'yle yürüdük",
      ]);

      await c.undo(saved, ownerRefNow: a);
      expect(
        people.list(scope: 'user-a').single.mentions.map((m) => m.snippet),
        ['okuldan Ayşe'],
      );
    });

    test(
      'the strip chooses the item as proposed: a name the owner has comes '
      'back as the question, nothing written; a new name is one card',
      () async {
        await putCard('c1', 'Ayşe', 'okuldan Ayşe');
        final c = h.commit(kinds);
        // As the strip holds it: not prepared, choosable.
        final raw = h.items(kinds, "Ayşe'yle yürüdük").single;
        expect(raw.canChoose, isTrue);
        final back = await c.choose(raw, ownerRefNow: a, now: h.now);
        expect(back.state, StripItemState.open);
        expect(back.note, StripNote.rejected);
        final spec = (back.proposal as PersonProposal).card!.spec as EntitySpec;
        expect(spec.candidates.map((e) => e.id), ['c1']);
        expect(people.list(scope: 'user-a').single.mentions, hasLength(1));
        expect(await h.db.select(h.db.writeJournals).get(), isEmpty);

        final fresh = h.items(kinds, 'met Anna', id: 'in-2').single;
        final saved = await c.choose(fresh, ownerRefNow: a, now: h.now);
        expect(saved.state, StripItemState.saved, reason: '${saved.note}');
        expect(names(), ['Ayşe', 'Anna']);
      },
    );

    test(
      'two items of one story both showing a new Ayşe: after the first '
      'is saved the second asks, it never makes a second Ayşe by itself',
      () async {
        final c = h.commit(kinds);
        final both = h.items(
          kinds,
          "Ayşe'yle kahve içtim. Akşam Ayşe'yle "
          'yürüdük',
        );
        expect(both, hasLength(2));
        final first = await c.prepare(both[0], h.now);
        final second = await c.prepare(both[1], h.now);
        expect((second.proposal as PersonProposal).cardValue, const NoEntity());
        expect(
          (await c.choose(first, ownerRefNow: a, now: h.now)).state,
          StripItemState.saved,
        );
        final back = await c.choose(second, ownerRefNow: a, now: h.now);
        expect(back.state, StripItemState.open);
        expect((back.proposal as PersonProposal).cardValue, isNull);
        expect(names(), ['Ayşe']);
        // The person says it is a new one: then it is.
        final saved = await c.choose(
          c.fix(back, 'card', noEntityOption, h.now),
          ownerRefNow: a,
          now: h.now,
        );
        expect(saved.state, StripItemState.saved, reason: '${saved.note}');
        expect(names(), ['Ayşe', 'Ayşe']);
      },
    );

    test('two cards of one name: both offered; "a new person" makes a third, '
        'neither of the two changes', () async {
      await putCard('c1', 'Ayşe', 'okuldan Ayşe');
      await putCard('c2', 'Ayşe', 'işten Ayşe');
      final it = await item("Ayşe'yle buluştum");
      final spec = (it.proposal as PersonProposal).card!.spec as EntitySpec;
      expect(spec.candidates.map((e) => e.id), ['c1', 'c2']);
      expect(spec.candidates[0].label, isNot(spec.candidates[1].label));

      final c = h.commit(kinds);
      final saved = await c.choose(
        c.fix(it, 'card', noEntityOption, h.now),
        ownerRefNow: a,
        now: h.now,
      );
      expect(saved.state, StripItemState.saved, reason: '${saved.note}');
      final cards = people.list(scope: 'user-a');
      expect(cards.map((x) => x.name), ['Ayşe', 'Ayşe', 'Ayşe']);
      expect(cards.map((x) => x.id).toSet(), hasLength(3));
      expect(cards[0].mentions, hasLength(1));
      expect(cards[1].mentions, hasLength(1));
    });

    test('a changed name finds the cards again: a pick for the old name is '
        'never written to another person', () async {
      await putCard('c1', 'Ayşe', 'okuldan Ayşe');
      final c = h.commit(kinds);
      var it = await item("Ayşe'yle yürüdük");
      final spec = (it.proposal as PersonProposal).card!.spec as EntitySpec;
      it = c.fix(it, 'card', entityOptionOf(spec.candidates.single), h.now);
      it = await c.prepare(c.fix(it, 'name', 'Zeynep', h.now), h.now);
      expect((it.proposal as PersonProposal).cardValue, const NoEntity());
      final saved = await c.choose(it, ownerRefNow: a, now: h.now);
      expect(saved.state, StripItemState.saved, reason: '${saved.note}');
      expect(names(), ['Ayşe', 'Zeynep']);
      expect(people.list(scope: 'user-a').first.mentions, hasLength(1));
    });

    test('another signed-in owner: refused, reads nothing of A, cannot undo '
        'A', () async {
      await putCard('c1', 'Ayşe', 'okuldan Ayşe');
      final it = await item('met Anna today');
      final saved = await h
          .commit(kinds)
          .choose(it, ownerRefNow: a, now: h.now);
      expect(saved.state, StripItemState.saved, reason: '${saved.note}');

      ScopeService.setCurrentUserId('user-b');
      final port = PersonStoryPorts.current!;
      expect(await port.cardsNamed(a, 'Ayşe'), isEmpty);
      expect(await port.cardsNamed('acct:user-b', 'Ayşe'), isEmpty);
      final other = await h
          .commit(kinds)
          .choose(await item('met Anna', id: 'in-2'), ownerRefNow: a);
      expect(other.state, isNot(StripItemState.saved));
      expect(names('user-b'), isEmpty);
      expect(
        (await JournaledWriters.current!.undo(
          saved.journalId!,
          ownerRef: 'acct:user-b',
        )).status,
        UndoStatus.foreignOwner,
      );
      ScopeService.setCurrentUserId('user-a');
      expect(names(), ['Ayşe', 'Anna']);
    });

    test('the card spelled as said is the one found', () async {
      await putCard('c1', 'Hala', 'ziyaret');
      await putCard('c2', 'Hâlâ', 'kurs');
      final port = PersonStoryPorts.current!;
      expect((await port.cardsNamed(a, 'Hâlâ')).map((c) => c.id), ['c2']);
      expect((await port.cardsNamed(a, 'Hala')).map((c) => c.id), ['c1']);
    });

    test('a card name is found with and without the circumflex', () async {
      await putCard('c1', 'Lâle', 'okuldan Lâle');
      final port = PersonStoryPorts.current!;
      for (final said in ['Lale', 'La\u0302le', 'lâle']) {
        expect(await port.cardsNamed(a, said), hasLength(1), reason: said);
      }
    });

    KindWriteContext ctx(String key) => KindWriteContext(
      ownerRef: a,
      key: key,
      recordId: 'person:$key',
      source: WriteSource.chat,
      occurredAt: h.now,
      gate: JournaledWriters.current!,
    );

    test('a card removed on the people screen is not brought back by an '
        'undo of an earlier pick, and its undo data is gone', () async {
      await putCard('c1', 'Ayşe', 'okuldan Ayşe');
      final it = await item("Ayşe'yle yürüdük");
      final spec = (it.proposal as PersonProposal).card!.spec as EntitySpec;
      final c = h.commit(kinds);
      final saved = await c.choose(
        c.fix(it, 'card', entityOptionOf(spec.candidates.single), h.now),
        ownerRefNow: a,
        now: h.now,
      );
      expect(saved.state, StripItemState.saved, reason: '${saved.note}');

      await people.remove('c1');
      expect(names(), isEmpty);
      // The journal keeps no copy of the removed card.
      for (final r in await h.db.select(h.db.writeJournals).get()) {
        expect(
          r.recordId == 'c1' && r.inverseEnc.isNotEmpty,
          isFalse,
          reason: r.journalId,
        );
      }

      await c.undo(saved, ownerRefNow: a);
      expect(names(), isEmpty, reason: 'a removed person came back');
    });

    for (final off in [
      ('memory.sensitive.relationships', 'relationships turned off'),
      ('memory.learning', 'learning turned off'),
    ]) {
      test('${off.$2} after the offer: the choose writes nothing', () async {
        final it = await item("Ayşe'yle kahve içtim");
        expect(it.canChoose, isTrue, reason: '${it.problems}');
        await (await SharedPreferences.getInstance()).setBool(off.$1, false);
        final r = await h.commit(kinds).choose(it, ownerRefNow: a, now: h.now);
        expect(r.state, isNot(StripItemState.saved), reason: '${r.note}');
        expect(names(), isEmpty);
        expect(await h.db.select(h.db.writeJournals).get(), isEmpty);
      });
    }

    group('an unreadable entry among the cards', () {
      Box<dynamic> box() => Hive.box<dynamic>('lifeos');
      Future<List<Object?>> withJunk() async {
        await putCard('c1', 'Ayşe', 'okuldan Ayşe');
        final raw = [
          ...(box().get(PeopleStore.keyOf('user-a')) as List),
          'not a card',
          {'name': 'no id'},
          {'id': 'c9', 'name': 'Ayşe', 'createdAt': 'broken'},
        ];
        await box().put(PeopleStore.keyOf('user-a'), raw);
        return raw;
      }

      test('a gate write is refused and nothing stored is lost', () async {
        final raw = await withJunk();
        final it = await item("Mehmet'le kahve içtim");
        final r = await h.commit(kinds).choose(it, ownerRefNow: a, now: h.now);
        expect(r.state, isNot(StripItemState.saved), reason: '${r.note}');
        expect(box().get(PeopleStore.keyOf('user-a')), raw);
      });

      test('the people screen cannot remove and lose it', () async {
        final raw = await withJunk();
        await expectLater(people.remove('c1'), throwsStateError);
        expect(box().get(PeopleStore.keyOf('user-a')), raw);
      });

      test(
        'the offer skips it and still asks among the readable cards',
        () async {
          await withJunk();
          final it = await item("Ayşe'yle yürüdük");
          final spec = (it.proposal as PersonProposal).card!.spec as EntitySpec;
          expect(spec.candidates.map((e) => e.id), ['c1']);
        },
      );
    });

    for (final said in [
      'annemi aradım',
      'annemle kahve içtim',
      'Annemin doğum günü',
    ]) {
      test('a role with a suffix is offered: "$said"', () async {
        final it = await item(said);
        final p = it.proposal as PersonProposal;
        expect(p.nameValue!.toLowerCase(), 'annem');
        expect(p.isRole, isTrue);
        expect(said.substring(p.span.start, p.span.end).toLowerCase(), 'annem');
      });
    }

    test('a card of 1.6.1 under the bare key: offered to its owner, a pick '
        'takes it over once, undo keeps it, nothing doubled or lost', () async {
      // A device of one account: the old memory is that account's.
      await HiveService.writeAppMeta(<String, dynamic>{});
      // The form 1.6.1 wrote: one bare key of the device, a plain list.
      await Hive.box<dynamic>('lifeos').put(PeopleStore.legacyKey, [
        {
          'id': 'b1',
          'name': 'Ayşe',
          'isRole': false,
          'createdAt': '2025-05-01T00:00:00.000Z',
          'mentions': [
            {'date': '2025-05-01', 'snippet': 'eski Ayşe'},
          ],
        },
      ]);
      expect(names(), ['Ayşe'], reason: 'the old owner sees its card');
      final it = await item("Ayşe'yle yürüdük");
      final spec = (it.proposal as PersonProposal).card!.spec as EntitySpec;
      expect(spec.candidates.map((e) => e.id), ['b1']);
      final c = h.commit(kinds);
      final saved = await c.choose(
        c.fix(it, 'card', entityOptionOf(spec.candidates.single), h.now),
        ownerRefNow: a,
        now: h.now,
      );
      expect(saved.state, StripItemState.saved, reason: '${saved.note}');
      final card = people.list(scope: 'user-a').single;
      expect(card.id, 'b1');
      expect(card.mentions.map((m) => m.snippet), [
        'eski Ayşe',
        "Ayşe'yle yürüdük",
      ]);
      // Taken over into the owner's key, once.
      final own = Hive.box<dynamic>('lifeos').get(PeopleStore.keyOf('user-a'));
      expect([for (final m in own as List) (m as Map)['id']], ['b1']);

      await c.undo(saved, ownerRefNow: a);
      final back = people.list(scope: 'user-a');
      expect(back.map((c) => c.id), ['b1']);
      expect(back.single.mentions.map((m) => m.snippet), ['eski Ayşe']);
      // Another account never sees it.
      expect(names('user-b'), isEmpty);
    });

    test('two quick picks of one card both keep their mention', () async {
      await putCard('c1', 'Ayşe', 'okuldan Ayşe');
      final port = PersonStoryPorts.current!;
      Future<WriteResult> pick(String key, String said) => port.write(
        ctx(key),
        name: 'Ayşe',
        isRole: false,
        cardId: 'c1',
        isNew: false,
        day: '2026-12-24',
        snippet: said,
      );
      final r = await Future.wait([
        pick('k1', 'Ayşe ile yürüdük'),
        pick('k2', 'Ayşe ile koştuk'),
      ]);
      expect(r.map((x) => x.status), everyElement(WriteStatus.applied));
      expect(
        people.list(scope: 'user-a').single.mentions.map((m) => m.snippet),
        containsAll(['okuldan Ayşe', 'Ayşe ile yürüdük', 'Ayşe ile koştuk']),
      );
    });

    test('a card changed or removed after it was read is not written again '
        'or overwritten', () async {
      await putCard('c1', 'Ayşe', 'okuldan Ayşe');
      final writes = PersonCardWrites();
      final read = (await writes.read(a, 'c1'))!;
      final card = {
        ...read,
        'mentions': [
          ...(read['mentions']! as List),
          {'date': '2026-12-24', 'snippet': 'yeni'},
        ],
      };
      // Changed on the people screen after the read: refused.
      await Hive.box<dynamic>('lifeos').put(PeopleStore.keyOf('user-a'), [
        {...read, 'name': 'Ayşe K.'},
      ]);
      final changed = await writes.write(
        PersonCardWrite(
          ownerRef: a,
          idempotencyKey: 'k-changed',
          op: WriteOp.update,
          cardId: 'c1',
          source: WriteSource.chat,
          occurredAt: h.now,
          card: card,
          prior: read,
        ),
      );
      expect(changed.error, kPersonCardChanged);
      expect(names(), ['Ayşe K.']);

      // Removed between the check and the step (inside the card lock): the
      // step fails, the card does not come back.
      final ex = TrackerEntryGateWriter.executor!;
      final target = PersonCardHiveExecutor.target('user-a', 'c1');
      final now = (await ex.read(StoreKind.hive, target))!;
      PersonCardHiveExecutor.expect(target, now);
      addTearDown(() => PersonCardHiveExecutor.release(target));
      await people.remove('c1');
      await expectLater(
        ex.write(StoreKind.hive, target, {...now, 'name': 'X'}),
        throwsA(isA<PersonCardRefused>()),
      );
      expect(names(), isEmpty);
    });

    test('a card removed between the check and the step: the gate answers '
        '(no throw), closes its row, nothing comes back', () async {
      await putCard('c1', 'Ayşe', 'okuldan Ayşe');
      final real = TrackerEntryGateWriter.executor!;
      final writes = PersonCardWrites(
        executor: () => _RemoveBeforeStep(real, () async {
          await Hive.box<dynamic>(
            'lifeos',
          ).put(PeopleStore.keyOf('user-a'), const <Object?>[]);
        }),
      );
      final read = (await writes.read(a, 'c1'))!;
      final r = await writes.write(
        PersonCardWrite(
          ownerRef: a,
          idempotencyKey: 'k-removed',
          op: WriteOp.update,
          cardId: 'c1',
          source: WriteSource.chat,
          occurredAt: h.now,
          card: {...read, 'name': 'X'},
          prior: read,
        ),
      );
      // Answered, not thrown: the card was taken away under the write, so
      // the gate leaves it as found (no undo over the removal) and closes
      // the row; the strip lets the item go.
      expect(
        r.status,
        anyOf(WriteStatus.rolledBack, WriteStatus.failed),
        reason: '${r.error}',
      );
      expect(names(), isEmpty);
      final row = await real.getJournal(r.journalId!);
      expect(
        row!.status,
        anyOf(JournalStatus.rolledBack, JournalStatus.failed),
      );
    });
  });

  test('relationships not answered: nobody is offered', () async {
    await start(const {});
    expect(h.items(kinds, "Ayşe'yle kahve içtim"), isEmpty);
  });

  test('learning off: nobody is offered', () async {
    await start(const {
      'memory.sensitive.relationships': true,
      'memory.learning': false,
    });
    expect(h.items(kinds, "Ayşe'yle kahve içtim"), isEmpty);
  });
}

/// The real executor; [before] runs right before the step of a card is
/// written (the card changes between the check and the step).
class _RemoveBeforeStep implements StoreExecutor {
  _RemoveBeforeStep(this._real, this._before);
  final StoreExecutor _real;
  final Future<void> Function() _before;

  @override
  Future<Map<String, Object?>?> read(StoreKind store, String target) =>
      _real.read(store, target);
  @override
  Future<void> write(
    StoreKind store,
    String target,
    Map<String, Object?> payload,
  ) async {
    if (PersonCardHiveExecutor.route(store, target) != null) await _before();
    return _real.write(store, target, payload);
  }

  @override
  Future<void> delete(StoreKind store, String target) =>
      _real.delete(store, target);
  @override
  Future<void> putJournal(JournalEntry entry) => _real.putJournal(entry);
  @override
  Future<JournalEntry?> getJournal(String journalId) =>
      _real.getJournal(journalId);
  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus status) =>
      _real.journalByStatus(status);
  @override
  Future<bool> isStepDone(String idempotencyKey, int stepNo) =>
      _real.isStepDone(idempotencyKey, stepNo);
  @override
  Future<void> markStepDone(String idempotencyKey, int stepNo) =>
      _real.markStepDone(idempotencyKey, stepNo);
}
