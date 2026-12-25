// L2-080 — the history corrects and deletes water and sleep records too,
// over the REAL start of the write gate and its REAL bindings (measure port,
// history readers): listed again after a restart, a correction and a
// deletion are one journaled write each, a retry writes nothing twice, undo
// brings the old value back, another owner is refused, and the Today tiles
// read what stands. Invented values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/story/measure_record_reader.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([MeasureKind()]);
  });
  tearDown(h.tearDown);

  String owner() => ownerRefForScope(ScopeService.currentScope());

  StoryHistory history() => StoryHistory(
    kinds: kinds,
    index: StoryHistoryIndexes.current!,
    journal: StoryJournalLookups.current!,
    activeOwner: owner,
  );

  Future<int> journalRows() async =>
      (await h.db.select(h.db.writeJournals).get()).length;

  // What the Today tiles show for the day.
  Future<Map<String, num>> tile(MeasureType t, String d) =>
      MeasureEntryPorts.current!.total(a, d, t);

  Future<HistoryRecord> saveOne(String text) async {
    final item = h.items(kinds, text).single;
    final saved = await h
        .commit(kinds)
        .choose(item, ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    return (await history().list(a)).single;
  }

  Quantity? valueOf(HistoryRecord r) =>
      (r.proposal! as MeasureProposal).quantity;

  test('start binds the measure reader; reset clears it', () {
    expect(
      StoryRecordReaders.current[MeasureKind.kindId],
      isA<MeasureRecordReader>(),
    );
    WriteGateRuntime.resetForTest();
    expect(StoryRecordReaders.current, isEmpty);
  });

  for (final c in [
    (
      t: MeasureType.water,
      text: 'dün 2 litre su içtim',
      day: '2026-12-23',
      other: '2026-12-22',
      was: const Quantity(2000, 'ml'),
      to: const Quantity(1500, 'ml'),
      tileWas: {'ml': 2000},
      tileTo: {'ml': 1500},
      words: 'dün 1.5 litre su içtim',
    ),
    (
      t: MeasureType.sleep,
      text: 'dün gece 7 saat uyudum',
      // A night's sleep belongs to the day of waking up.
      day: '2026-12-24',
      other: '2026-12-23',
      was: const Quantity(7, 'h'),
      to: const Quantity(6, 'h'),
      tileWas: {'h': 7},
      tileTo: {'h': 6},
      words: 'dün gece 6 saat uyudum',
    ),
  ]) {
    group(c.t.name, () {
      test('listed with its values, both changes offered, also after a '
          'restart', () async {
        final r = await saveOne(c.text);
        expect(r.state, HistoryState.saved);
        expect(r.origin.story, c.text);
        expect(valueOf(r), c.was);
        expect(r.proposal!.field('day')!.value, c.day);
        expect(r.canCorrect, isTrue);
        expect(r.canDelete, isTrue);
        WriteGateRuntime.resetForTest();
        await startWriteGateRuntime(h.db, diag: (_) {});
        final after = (await history().list(a)).single;
        expect(after.recordId, r.recordId);
        expect(valueOf(after), c.was);
      });

      test('a correction is one write, a retry none, undo brings the old '
          'value', () async {
        final r = await saveOne(c.text);
        expect(await tile(c.t, c.day), c.tileWas);
        final fix = await history().correct(
          r,
          {'value': c.to},
          ownerRefNow: a,
          actionId: 'act-1',
          now: h.now,
        );
        expect(fix.status, HistoryStatus.applied, reason: '$fix');
        expect(await tile(c.t, c.day), c.tileTo);
        final journals = await journalRows();
        final again = await history().correct(
          (await history().list(a)).single,
          {'value': c.to},
          ownerRefNow: a,
          actionId: 'act-1',
          now: h.now,
        );
        expect(again.status, HistoryStatus.duplicate);
        expect(await journalRows(), journals);

        final changed = (await history().list(a)).single;
        expect(changed.state, HistoryState.changed);
        expect(valueOf(changed), c.to);
        final u = await history().undo(changed, fix.journalId!, ownerRefNow: a);
        expect(u.status, HistoryStatus.applied, reason: '$u');
        expect(await tile(c.t, c.day), c.tileWas);
        expect(valueOf((await history().list(a)).single), c.was);
      });

      test('the words of the chat give the same record as the form', () async {
        final r = await saveOne(c.text);
        final fix = await history().correctFromWords(
          r,
          c.words,
          ownerRefNow: a,
          actionId: 'act-w',
          now: h.now,
          appLanguage: 'tr',
        );
        expect(fix.status, HistoryStatus.applied, reason: '$fix');
        expect(await tile(c.t, c.day), c.tileTo);
      });

      test('a day change moves the entry to that day', () async {
        final r = await saveOne(c.text);
        final fix = await history().correct(
          r,
          {'day': c.other},
          ownerRefNow: a,
          actionId: 'act-d',
          now: h.now,
        );
        expect(fix.status, HistoryStatus.applied, reason: '$fix');
        expect(await tile(c.t, c.day), isEmpty);
        expect(await tile(c.t, c.other), c.tileWas);
      });

      test('a deletion needs the yes, is one write and comes back by '
          'undo', () async {
        final r = await saveOne(c.text);
        final no = await history().delete(
          r,
          confirmed: false,
          ownerRefNow: a,
          actionId: 'del-1',
          now: h.now,
        );
        expect(no.status, HistoryStatus.needsConfirm);
        expect(await tile(c.t, c.day), c.tileWas);

        final d = await history().delete(
          r,
          confirmed: true,
          ownerRefNow: a,
          actionId: 'del-1',
          now: h.now,
        );
        expect(d.status, HistoryStatus.applied, reason: '$d');
        expect(await tile(c.t, c.day), isEmpty);
        final journals = await journalRows();
        final retry = await history().delete(
          r,
          confirmed: true,
          ownerRefNow: a,
          actionId: 'del-1',
          now: h.now,
        );
        expect(retry.written, isFalse);
        expect(await journalRows(), journals);

        final gone = (await history().list(a)).single;
        expect(gone.state, HistoryState.deleted);
        final u = await history().undo(gone, d.journalId!, ownerRefNow: a);
        expect(u.status, HistoryStatus.applied, reason: '$u');
        expect(await tile(c.t, c.day), c.tileWas);
        expect((await history().list(a)).single.state, HistoryState.saved);
      });

      test('another owner sees nothing and changes nothing', () async {
        final r = await saveOne(c.text);
        final journals = await journalRows();
        ScopeService.setCurrentUserId('user-b');
        expect(await history().list(owner()), isEmpty);
        final fix = await history().correct(
          r,
          {'value': c.to},
          ownerRefNow: owner(),
          actionId: 'act-b',
          now: h.now,
        );
        expect(fix.status, HistoryStatus.foreignOwner);
        final d = await history().delete(
          r,
          confirmed: true,
          ownerRefNow: a,
          actionId: 'del-b',
          now: h.now,
        );
        expect(d.written, isFalse);
        expect(
          await StoryRecordReaders.current[MeasureKind.kindId]!.current(
            owner(),
            r.recordId,
          ),
          isNull,
        );
        ScopeService.setCurrentUserId('user-a');
        expect(await journalRows(), journals);
        expect(await tile(c.t, c.day), c.tileWas);
      });
    });
  }
}
