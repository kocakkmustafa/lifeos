// L2-080 — the history of saved story records: shown again after a restart,
// corrected and deleted through the gate, every change undoable, an undo
// never takes away a later value, a deletion only with the person's word,
// and the form and the chat give the same record. Real Drift gate with a day
// entry family in memory.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../support/story/fake_finance_family.dart' show activeOwnerRef;
import '../../support/story/fake_origin_store.dart';

final now = DateTime(2026, 3, 10, 21);
const yesterday = '2026-03-09';

/// Day entries in memory: recordId -> stored entry with its owner.
class EntryFamily implements TxFamily {
  final rows = <String, Map<String, Object?>>{};

  @override
  String get kind => 'health_entry';

  @override
  Future<Map<String, Object?>?> read(String recordId) async =>
      rows[recordId] == null ? null : {...rows[recordId]!};

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    if (state == null) {
      rows.remove(recordId);
    } else {
      rows[recordId] = {...state};
    }
  }
}

/// One journaled write per call: create and update put the entry under
/// the record id, delete removes it; into the active scope only.
class EntryPort implements MeasureEntryPort {
  EntryPort(this.family);
  final EntryFamily family;

  /// Called at each write before the gate (to look at the stores then).
  void Function(KindWriteContext c)? onWrite;

  /// The next write answers rejected without touching the gate.
  bool rejectNext = false;

  @override
  Future<WriteResult> writeEntry(
    KindWriteContext c, {
    required MeasureType type,
    required Quantity value,
    required String day,
  }) {
    onWrite?.call(c);
    if (rejectNext) {
      rejectNext = false;
      return Future.value(
        const WriteResult(status: WriteStatus.rejected, error: 'test'),
      );
    }
    if (activeOwnerRef() != c.ownerRef) {
      return Future.value(
        const WriteResult(status: WriteStatus.rejected, error: 'owner'),
      );
    }
    return c.gate.run(
      TxWrite(
        kind: 'health_entry',
        op: c.op,
        recordId: c.recordId,
        ownerRef: c.ownerRef,
        source: c.source,
        occurredAt: c.occurredAt.millisecondsSinceEpoch,
        idempotencyKey: c.key,
      ),
      () async {
        if (c.op == WriteOp.delete) {
          family.rows.remove(c.recordId);
        } else {
          family.rows[c.recordId] = {
            kTxOwnerField: c.ownerRef,
            'type': type.name,
            'value': value.value,
            'unit': value.unit,
            'day': day,
          };
        }
      },
    );
  }

  @override
  Future<Map<String, num>> total(String o, String d, MeasureType t) async =>
      const {};
}

/// Reads a record back as the proposal it was saved from, with the values
/// the store holds now.
class EntryReader implements StoryRecordReader {
  EntryReader(this.family);
  final EntryFamily family;
  final templates = <String, Proposal>{};

  @override
  Set<WriteOp> ops = {WriteOp.update, WriteOp.delete};

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    final row = family.rows[recordId], t = templates[recordId];
    if (row == null || t == null || row[kTxOwnerField] != ownerRef) {
      return null;
    }
    return t
        .withField(
          'value',
          Quantity((row['value']! as num).toDouble(), row['unit']! as String),
        )
        .withField('day', row['day']);
  }
}

void main() {
  late AppDatabase db;
  late EntryFamily family;
  late EntryReader reader;
  late FakeOriginStore origins;
  late StoryKinds kinds;
  late String ownerA;
  late String ownerB;
  late String active;
  late EntryPort port;

  JournaledWriter gate() =>
      DriftJournaledWriter(db, families: {'health_entry': family});

  Future<List<WriteJournalRow>> journal() => db.select(db.writeJournals).get();

  Future<JournalFact?> fact(String jid) async {
    final rows = await journal();
    final row = rows.where((r) => r.journalId == jid).firstOrNull;
    if (row == null) return null;
    return JournalFact(
      op: WriteOp.values.byName(row.op),
      ts: row.ts,
      undone: rows.any((r) => r.undoOf == jid),
      ownerRef: row.ownerRef,
    );
  }

  /// The history over the stores as a fresh start would build it.
  StoryHistory history({Map<String, StoryRecordReader>? readers}) =>
      StoryHistory(
        kinds: kinds,
        index: _Index(origins),
        journal: fact,
        activeOwner: () => active,
        gate: gate,
        origins: () => origins,
        readers: () => readers ?? {MeasureKind.kindId: reader},
      );

  StoryCommit commit() => StoryCommit(
    kinds: kinds,
    activeOwner: () => active,
    isUndone: (j) async => (await journal()).any((r) => r.undoOf == j),
    gate: gate,
    origins: () => origins,
  );

  void signIn(String user) {
    ScopeService.setCurrentUserId(user);
    active = activeOwnerRef();
  }

  /// Saves the story's first item through the strip; its record id.
  Future<String> save(String text, {String id = 'in1'}) async {
    final input = StoryInput(
      inputId: id,
      text: text,
      ownerRef: active,
      writtenAt: now,
      appLanguage: 'tr',
      profileCurrency: 'TRY',
    );
    final item = proposeStory(input, kinds.all, now: now).first;
    final saved = await commit().choose(item, ownerRefNow: active, now: now);
    expect(saved.state, StripItemState.saved);
    final recordId = 'measure:${storyWriteKey(item)}';
    reader.templates[recordId] = item.proposal;
    return recordId;
  }

  double? valueOf(String recordId) =>
      (family.rows[recordId]?['value'] as num?)?.toDouble();

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
    family = EntryFamily();
    reader = EntryReader(family);
    origins = FakeOriginStore();
    port = EntryPort(family);
    kinds = StoryKinds.forTest([MeasureKind(port: port)]);
    signIn('synthetic-b');
    ownerB = active;
    signIn('synthetic-a');
    ownerA = active;
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  test(
    'a saved record is listed with its words, also after a restart',
    () async {
      final id = await save('dün 2 litre su içtim');
      final first = await history().list(ownerA);
      expect(first, hasLength(1));
      final r = first.single;
      expect(r.recordId, id);
      expect(r.state, HistoryState.saved);
      expect(r.origin.words, contains('2 litre'));
      expect(
        (r.proposal! as MeasureProposal).quantity,
        const Quantity(2000, 'ml'),
      );
      expect(r.canChange, isTrue);

      // A restart: nothing but the stores and the journal.
      final again = await history().list(ownerA);
      expect(again.single.recordId, id);
      expect(again.single.journalId, r.journalId);
      expect(again.single.origin, r.origin);
    },
  );

  test(
    'a correction is one journaled update; its undo restores the value',
    () async {
      final id = await save('dün 2 litre su içtim');
      final h = history();
      final r = (await h.list(ownerA)).single;
      final before = (await journal()).length;

      final c = await h.correct(
        r,
        {'value': const Quantity(3000, 'ml')},
        ownerRefNow: ownerA,
        actionId: 'tap1',
        now: now,
      );
      expect(c.status, HistoryStatus.applied);
      expect(valueOf(id), 3000);
      final rows = await journal();
      expect(rows, hasLength(before + 1));
      final row = rows.firstWhere((x) => x.journalId == c.journalId);
      expect(row.op, 'update');
      expect(row.recordId, id);
      expect(row.ownerRef, ownerA);

      final listed = (await history().list(ownerA)).single;
      expect(listed.state, HistoryState.changed);
      expect(listed.journalId, c.journalId);
      expect((listed.proposal! as MeasureProposal).quantity!.value, 3000);
      expect(listed.origin.words, contains('2 litre'), reason: 'same words');

      // The same tap again writes nothing new.
      final again = await h.correct(
        r,
        {'value': const Quantity(3000, 'ml')},
        ownerRefNow: ownerA,
        actionId: 'tap1',
        now: now,
      );
      expect(again.status, HistoryStatus.duplicate);
      expect(await journal(), hasLength(before + 1));

      final u = await h.undo(listed, c.journalId!, ownerRefNow: ownerA);
      expect(u.status, HistoryStatus.applied);
      expect(valueOf(id), 2000);
      final back = (await history().list(ownerA)).single;
      expect(back.state, HistoryState.saved);
      expect(origins.refs[ownerA]!.containsKey(c.journalId), isFalse);
    },
  );

  test('the chat and the form give the same record', () async {
    final a = await save('dün 2 litre su içtim', id: 'in1');
    final b = await save('dün 2 litre su içtim', id: 'in2');
    final h = history();
    final list = await h.list(ownerA);
    final ra = list.firstWhere((r) => r.recordId == a);
    final rb = list.firstWhere((r) => r.recordId == b);

    final fields = h.fieldsFromWords(
      rb,
      '3 litre su',
      now: now,
      appLanguage: 'tr',
    );
    expect(fields, {'value': const Quantity(3000, 'ml')});

    final form = await h.correct(
      ra,
      {'value': const Quantity(3000, 'ml')},
      ownerRefNow: ownerA,
      actionId: 'f1',
      now: now,
    );
    final chat = await h.correctFromWords(
      rb,
      '3 litre su',
      ownerRefNow: ownerA,
      actionId: 'c1',
      now: now,
      appLanguage: 'tr',
    );
    expect(form.status, HistoryStatus.applied);
    expect(chat.status, HistoryStatus.applied);
    expect(family.rows[a], family.rows[b]);
    expect(valueOf(a), 3000);

    // Words that name nothing of the kind change nothing.
    final none = await h.correctFromWords(
      (await h.list(ownerA)).firstWhere((r) => r.recordId == b),
      'merhaba',
      ownerRefNow: ownerA,
      actionId: 'c2',
      now: now,
    );
    expect(none.status, HistoryStatus.notOffered);
  });

  test(
    'a deletion needs the person\'s word, is journaled and undoable',
    () async {
      final id = await save('dün 2 litre su içtim');
      final h = history();
      final r = (await h.list(ownerA)).single;
      final before = (await journal()).length;

      final ask = await h.delete(
        r,
        confirmed: false,
        ownerRefNow: ownerA,
        actionId: 'd1',
        now: now,
      );
      expect(ask.status, HistoryStatus.needsConfirm);
      expect(await journal(), hasLength(before));
      expect(valueOf(id), 2000);

      final del = await h.delete(
        r,
        confirmed: true,
        ownerRefNow: ownerA,
        actionId: 'd1',
        now: now,
      );
      expect(del.status, HistoryStatus.applied);
      expect(family.rows.containsKey(id), isFalse);
      final row = (await journal()).firstWhere(
        (x) => x.journalId == del.journalId,
      );
      expect(row.op, 'delete');

      // After a restart the deleted record is still shown, without changes.
      final listed = (await history().list(ownerA)).single;
      expect(listed.state, HistoryState.deleted);
      expect(listed.canChange, isFalse);
      expect(listed.proposal, isNull);
      final again = await h.delete(
        listed,
        confirmed: true,
        ownerRefNow: ownerA,
        actionId: 'd2',
        now: now,
      );
      expect(again.status, HistoryStatus.notOffered);

      final u = await h.undo(listed, del.journalId!, ownerRefNow: ownerA);
      expect(u.status, HistoryStatus.applied);
      expect(valueOf(id), 2000);
      expect((await history().list(ownerA)).single.state, HistoryState.saved);
    },
  );

  test('an undo never takes away a later value', () async {
    final id = await save('dün 2 litre su içtim');
    final h = history();
    final r = (await h.list(ownerA)).single;
    final c1 = await h.correct(
      r,
      {'value': const Quantity(3000, 'ml')},
      ownerRefNow: ownerA,
      actionId: 't1',
      now: now,
    );
    final r2 = (await h.list(ownerA)).single;
    final c2 = await h.correct(
      r2,
      {'value': const Quantity(4000, 'ml')},
      ownerRefNow: ownerA,
      actionId: 't2',
      now: now,
    );
    expect(valueOf(id), 4000);
    final rows = (await journal()).length;

    final first = await h.undo(r2, c1.journalId!, ownerRefNow: ownerA);
    expect(first.status, HistoryStatus.interfered);
    expect(valueOf(id), 4000);
    expect(await journal(), hasLength(rows), reason: 'nothing written');

    expect(
      (await h.undo(r2, c2.journalId!, ownerRefNow: ownerA)).status,
      HistoryStatus.applied,
    );
    expect(valueOf(id), 3000);
    expect(
      (await h.undo(r2, c1.journalId!, ownerRefNow: ownerA)).status,
      HistoryStatus.applied,
    );
    expect(valueOf(id), 2000);
  });

  test('a wrong value is never written', () async {
    final id = await save('dün 2 litre su içtim');
    final h = history();
    final r = (await h.list(ownerA)).single;
    final rows = (await journal()).length;
    for (final v in [const Quantity(-1, 'ml'), const Quantity(2, 'h')]) {
      final c = await h.correct(
        r,
        {'value': v},
        ownerRefNow: ownerA,
        actionId: 'x',
        now: now,
      );
      expect(c.status, HistoryStatus.invalid);
      expect(c.problems, isNotEmpty);
    }
    final future = await h.correct(
      r,
      {'day': '2026-03-12'},
      ownerRefNow: ownerA,
      actionId: 'y',
      now: now,
    );
    expect(future.status, HistoryStatus.invalid);
    final same = await h.correct(
      r,
      {'value': const Quantity(2000, 'ml')},
      ownerRefNow: ownerA,
      actionId: 'z',
      now: now,
    );
    expect(same.status, HistoryStatus.notOffered);
    final unknown = await h.correct(
      r,
      {'nope': 1},
      ownerRefNow: ownerA,
      actionId: 'z',
      now: now,
    );
    expect(unknown.status, HistoryStatus.notOffered);
    expect(await journal(), hasLength(rows));
    expect(valueOf(id), 2000);
  });

  test('another owner sees nothing and changes nothing', () async {
    final id = await save('dün 2 litre su içtim');
    final h = history();
    final r = (await h.list(ownerA)).single;
    final rows = (await journal()).length;

    // B taps on A's record while A is signed in.
    final c = await h.correct(
      r,
      {'value': const Quantity(3000, 'ml')},
      ownerRefNow: ownerB,
      actionId: 'b1',
      now: now,
    );
    expect(c.status, HistoryStatus.foreignOwner);
    final d = await h.delete(
      r,
      confirmed: true,
      ownerRefNow: ownerB,
      actionId: 'b2',
      now: now,
    );
    expect(d.status, HistoryStatus.foreignOwner);

    // B signed in: A's history is not read, A's record not written.
    signIn('synthetic-b');
    expect(await h.list(ownerA), isEmpty);
    expect(await h.list(ownerB), isEmpty);
    final c2 = await h.correct(
      r,
      {'value': const Quantity(3000, 'ml')},
      ownerRefNow: ownerA,
      actionId: 'b3',
      now: now,
    );
    expect(c2.status, HistoryStatus.foreignOwner);
    final u = await h.undo(r, r.journalId, ownerRefNow: ownerA);
    expect(u.status, HistoryStatus.foreignOwner);
    expect(await journal(), hasLength(rows));
    expect(valueOf(id), 2000);
  });

  test('an entry naming another owner\'s journal row is not shown', () async {
    signIn('synthetic-b');
    await save('dün 2 litre su içtim');
    final bEntries = {...origins.refs[ownerB]!};
    signIn('synthetic-a');
    origins.refs[ownerA] = bEntries;
    expect(await history().list(ownerA), isEmpty);
  });

  test('without a reader or a gate nothing is changed', () async {
    await save('dün 2 litre su içtim');
    final bare = history(readers: const {});
    final r = (await bare.list(ownerA)).single;
    expect(r.proposal, isNull, reason: 'shown by its words');
    expect(r.canChange, isFalse);
    expect(
      (await bare.correct(
        r,
        {'value': const Quantity(3000, 'ml')},
        ownerRefNow: ownerA,
        actionId: 'n',
        now: now,
      )).status,
      HistoryStatus.notOffered,
    );

    final noGate = StoryHistory(
      kinds: kinds,
      index: _Index(origins),
      journal: fact,
      activeOwner: () => active,
      gate: () => null,
      origins: () => origins,
      readers: () => {MeasureKind.kindId: reader},
    );
    final r2 = (await noGate.list(ownerA)).single;
    expect(
      (await noGate.correct(
        r2,
        {'value': const Quantity(3000, 'ml')},
        ownerRefNow: ownerA,
        actionId: 'n',
        now: now,
      )).status,
      HistoryStatus.noGate,
    );
    expect(
      (await noGate.undo(r2, r2.journalId, ownerRefNow: ownerA)).status,
      HistoryStatus.noGate,
    );
  });

  test('an undone or unwritten entry is not listed', () async {
    final input = StoryInput(
      inputId: 'in1',
      text: 'dün 2 litre su içtim',
      ownerRef: ownerA,
      writtenAt: now,
      appLanguage: 'tr',
    );
    final item = proposeStory(input, kinds.all, now: now).first;
    final saved = await commit().choose(item, ownerRefNow: ownerA, now: now);
    // The undo's forget fails: the entry stays, the journal says undone.
    origins.broken = true;
    await commit().undo(saved, ownerRefNow: ownerA);
    origins.broken = false;
    expect(origins.count, 1);
    // An entry kept before a write that never stood.
    await origins.put(
      ownerA,
      'j-story:none',
      originRefOf(item, recordId: 'measure:none'),
    );
    expect(await history().list(ownerA), isEmpty);
  });

  test(
    'the change\'s entry stands before the write; no entry, no write',
    () async {
      final id = await save('dün 2 litre su içtim');
      final h = history();
      final r = (await h.list(ownerA)).single;
      var seen = false;
      port.onWrite = (c) =>
          seen = origins.refs[ownerA]!.containsKey('j-${c.key}');
      final c = await h.correct(
        r,
        {'value': const Quantity(3000, 'ml')},
        ownerRefNow: ownerA,
        actionId: 'k1',
        now: now,
      );
      expect(c.status, HistoryStatus.applied);
      expect(seen, isTrue, reason: 'a cut after the write still finds it');
      port.onWrite = null;

      // A refused write takes its entry back.
      final count = origins.count;
      port.rejectNext = true;
      final no = await h.correct(
        r,
        {'value': const Quantity(4000, 'ml')},
        ownerRefNow: ownerA,
        actionId: 'k2',
        now: now,
      );
      expect(no.status, HistoryStatus.rejected);
      expect(origins.count, count);

      // The entry cannot be kept: nothing is written.
      final rows = (await journal()).length;
      origins.broken = true;
      final broken = await h.delete(
        r,
        confirmed: true,
        ownerRefNow: ownerA,
        actionId: 'k3',
        now: now,
      );
      origins.broken = false;
      expect(broken.status, HistoryStatus.failed);
      expect(await journal(), hasLength(rows));
      expect(valueOf(id), 3000);
    },
  );

  test('a correction starts from what the record holds now', () async {
    final id = await save('dün 2 litre su içtim');
    final h = history();
    final stale = (await h.list(ownerA)).single;
    await h.correct(
      stale,
      {'value': const Quantity(3000, 'ml')},
      ownerRefNow: ownerA,
      actionId: 's1',
      now: now,
    );
    final c = await h.correct(
      stale,
      {'day': '2026-03-08'},
      ownerRefNow: ownerA,
      actionId: 's2',
      now: now,
    );
    expect(c.status, HistoryStatus.applied);
    expect(valueOf(id), 3000, reason: 'the earlier correction stays');
    expect(family.rows[id]!['day'], '2026-03-08');
  });

  test('only the changes the kind honours are offered', () async {
    await save('dün 2 litre su içtim');
    reader.ops = {WriteOp.update};
    final h = history();
    final r = (await h.list(ownerA)).single;
    expect(r.canCorrect, isTrue);
    expect(r.canDelete, isFalse);
    expect(
      (await h.delete(
        r,
        confirmed: true,
        ownerRefNow: ownerA,
        actionId: 'o1',
        now: now,
      )).status,
      HistoryStatus.notOffered,
    );
    reader.ops = {};
    expect((await h.list(ownerA)).single.canChange, isFalse);
  });

  test('the same tap after its undo is not shown as standing', () async {
    final id = await save('dün 2 litre su içtim');
    final h = history();
    final r = (await h.list(ownerA)).single;
    final c = await h.correct(
      r,
      {'value': const Quantity(3000, 'ml')},
      ownerRefNow: ownerA,
      actionId: 'u1',
      now: now,
    );
    await h.undo(r, c.journalId!, ownerRefNow: ownerA);
    final again = await h.correct(
      r,
      {'value': const Quantity(3000, 'ml')},
      ownerRefNow: ownerA,
      actionId: 'u1',
      now: now,
    );
    expect(again.status, HistoryStatus.undone);
    expect(again.written, isFalse);
    expect(valueOf(id), 2000);
    expect(origins.refs[ownerA]!.containsKey(c.journalId), isFalse);
  });

  test('two values of the kind in the words: nothing is taken', () async {
    await save('dün 2 litre su içtim');
    final h = history();
    final r = (await h.list(ownerA)).single;
    expect(
      h.fieldsFromWords(r, '3 litre su içtim, 4 litre su içtim', now: now),
      isEmpty,
    );
  });

  test(
    'words that turn the amount round or size it: nothing is taken',
    () async {
      await save('dün 2 litre su içtim');
      final h = history();
      final r = (await h.list(ownerA)).single;
      for (final words in [
        '3 litre daha su',
        '3 litre su değil',
        '3 buçuk litre su',
        "1'250 ml su",
        '3 litre 500 su',
        // Thousands or a part: open in both ways.
        '2.500 ml su',
        '7 saat uyudum',
        'yaklaşık -3 litre su',
      ]) {
        expect(
          h.fieldsFromWords(r, words, now: now, appLanguage: 'tr'),
          isEmpty,
          reason: words,
        );
      }
    },
  );

  test(
    'an older change is not undone over a later one with the same value',
    () async {
      final id = await save('dün 2 litre su içtim');
      final h = history();
      Future<HistoryResult> set(double v, String tap) async => h.correct(
        (await h.list(ownerA)).single,
        {'value': Quantity(v, 'ml')},
        ownerRefNow: ownerA,
        actionId: tap,
        now: now,
      );
      final a = await set(3000, 'a');
      await set(2000, 'b');
      await set(3000, 'c');
      final r = (await h.list(ownerA)).single;
      final rows = (await journal()).length;
      final u = await h.undo(r, a.journalId!, ownerRefNow: ownerA);
      expect(u.status, HistoryStatus.interfered);
      expect(valueOf(id), 3000);
      expect(await journal(), hasLength(rows));
    },
  );
}

class _Index implements StoryHistoryIndex {
  _Index(this.store);
  final FakeOriginStore store;
  @override
  Future<Map<String, StoryOriginRef>> entriesOf(String ownerRef) async => {
    ...?store.refs[ownerRef],
  };
}
