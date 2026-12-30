// L2-074 — the study session through the real gate of the main database
// (in-memory SQLite, the education family of L2-042 plus the family "a
// course with its sessions"): one journaled write per choose, the same key
// twice is one record, undo restores exactly, a cut leaves nothing, another
// owner reads and writes nothing; the minutes the education screens sum move
// once. Invented values only.
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/application/story/kinds/study_kind.dart';
import 'package:lifeos/application/story/kinds/study_story_port.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';

final now = DateTime(2026, 3, 10, 21);
const today = '2026-03-10';

void main() {
  late AppDatabase db;
  late DriftJournaledWriter gate;
  late GateStudyStoryPort port;
  late StudyKind kind;
  TxStep? cut;

  String owner() => OwnerAtWrite.now().ownerRef;

  StoryInput story(String text, {String id = 'in-1'}) => StoryInput(
    inputId: id,
    text: text,
    ownerRef: owner(),
    writtenAt: now,
    appLanguage: 'en',
  );

  StoryCommit commit() => StoryCommit(
    kinds: StoryKinds.forTest([kind]),
    activeOwner: owner,
    isUndone: (j) async =>
        (await db.select(db.writeJournals).get()).any((r) => r.undoOf == j),
    gate: () => gate,
  );

  StripItem item(String text, {String id = 'in-1'}) =>
      proposeStory(story(text, id: id), [kind], now: now).single;

  Future<int> minutes() async =>
      ((await readTotals(
                kind.totals,
                TotalQuery(ownerRef: owner(), day: today),
              ))['study.day']?['min'] ??
              0)
          .toInt();

  Future<List<CourseData>> courses() => db.select(db.courses).get();
  Future<List<StudyDailyLogData>> logs() => db.select(db.studyDailyLogs).get();
  Future<List<WriteJournalRow>> journal() => db.select(db.writeJournals).get();

  Future<String> ownCourse(String name) async {
    final id = 'course-$name';
    await db
        .into(db.courses)
        .insert(
          CoursesCompanion.insert(
            id: id,
            name: name,
            type: 'online',
            startDate: '2026-01-01',
            createdAt: now,
            updatedAt: now,
            ownerRef: Value(owner()),
          ),
        );
    return id;
  }

  setUp(() async {
    AccountSwitchBarrier.debugReset();
    ScopeService.setCurrentUserId('synthetic-a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    cut = null;
    gate = DriftJournaledWriter(
      db,
      families: writeFamilies(db),
      cutAt: (s) {
        if (s == cut) throw StateError('cut at ${s.name}');
      },
    );
    port = GateStudyStoryPort(db, clock: () => now);
    kind = StudyKind(port: port);
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  test('no course yet: the course and its first session are one record, '
      'undone together', () async {
    expect(await minutes(), 0);
    final saved = await commit().choose(
      item('studied Python for 45 minutes'),
      ownerRefNow: owner(),
    );
    expect(saved.state, StripItemState.saved);
    expect(await minutes(), 45);
    final c = (await courses()).single;
    expect(c.name, 'Python');
    expect(c.type, 'self_study');
    expect(c.ownerRef, owner());
    final l = (await logs()).single;
    expect(
      (l.courseId, l.minutesStudied, l.date, l.completed),
      (c.id, 45, today, true),
    );
    final j = (await journal()).single;
    expect(
      (j.kind, j.op, j.status, j.ownerRef),
      (kStudyCourseStartKind, 'create', 'applied', owner()),
    );
    expect(j.recordId, c.id);
    expect(saved.journalId, j.journalId);
    // No value of the record in a plain column of the journal.
    for (final v in [j.kind, j.op, j.recordId, j.source, j.journalId]) {
      expect(v.contains('Python'), isFalse);
    }

    // Choose again: the same record, nothing new.
    final again = await kind.writer.write(
      saved.proposal,
      KindWriteContext(
        ownerRef: owner(),
        key: j.journalId.substring(2),
        recordId: 'study:${j.journalId.substring(2)}',
        source: WriteSource.ui,
        occurredAt: now,
        gate: gate,
      ),
    );
    expect(again.status, StoryWriteStatus.duplicate);
    expect(again.journalId, j.journalId);
    expect(await logs(), hasLength(1));
    expect(await courses(), hasLength(1));

    final undone = await commit().undo(saved, ownerRefNow: owner());
    expect(undone.state, StripItemState.undone);
    expect(await courses(), isEmpty);
    expect(await logs(), isEmpty);
    expect(await minutes(), 0);
    final second = await commit().undo(undone, ownerRefNow: owner());
    expect(second.note, StripNote.duplicate);
    expect(
      await gate.undo(j.journalId, ownerRef: owner()),
      isA<UndoResult>().having((u) => u.status, 'status', UndoStatus.duplicate),
    );
  });

  test(
    'a course of that name: the session alone, the course stays on undo',
    () async {
      final id = await ownCourse('python');
      final saved = await commit().choose(
        item('Studied PYTHON for 1 hour'),
        ownerRefNow: owner(),
      );
      expect(saved.state, StripItemState.saved);
      expect(await courses(), hasLength(1));
      final l = (await logs()).single;
      expect((l.courseId, l.minutesStudied), (id, 60));
      final j = (await journal()).single;
      expect((j.kind, j.recordId), (Kinds042.studyLog, l.id));
      expect(await minutes(), 60);
      await commit().undo(saved, ownerRefNow: owner());
      expect(await logs(), isEmpty);
      expect((await courses()).single.id, id);
      expect(await minutes(), 0);
    },
  );

  test('focus time once: a timer session of the same time is the saved '
      'record', () async {
    final id = await ownCourse('Python');
    // The timer screen's own write.
    expect(
      await StudyLogService(db).logStudy(minutes: 45, courseId: id, date: now),
      isTrue,
    );
    expect(await minutes(), 45);
    final p = item('studied Python for 45 minutes').proposal;
    final existing = await kind.existingOn(owner(), today);
    expect(existing, hasLength(1));
    expect(kind.same(p, existing.single), isTrue);
    // Another course or other minutes are another session.
    expect(
      kind.same(
        item('studied Python for 30 minutes').proposal,
        existing.single,
      ),
      isFalse,
    );
  });

  test(
    'replace of a saved session: its minutes, undone to the old ones',
    () async {
      final id = await ownCourse('Python');
      await StudyLogService(db).logStudy(minutes: 45, courseId: id, date: now);
      final old = (await logs()).single;
      final it = item('studied Python for 50 minutes');
      final r = await kind.writer.write(
        it.proposal,
        KindWriteContext(
          ownerRef: owner(),
          key: 'story:in-1:x:1:replace',
          recordId: old.id,
          source: WriteSource.ui,
          occurredAt: now,
          gate: gate,
          op: WriteOp.update,
          replaces: old.id,
        ),
      );
      expect(r.status, StoryWriteStatus.applied);
      expect((await logs()).single.minutesStudied, 50);
      expect(await minutes(), 50);
      await gate.undo(r.journalId!, ownerRef: owner());
      expect((await logs()).single.minutesStudied, 45);
      // A session that is gone: nothing written, the key stays usable.
      final gone = await kind.writer.write(
        it.proposal,
        KindWriteContext(
          ownerRef: owner(),
          key: 'story:in-1:x:2:replace',
          recordId: 'nope',
          source: WriteSource.ui,
          occurredAt: now,
          gate: gate,
          op: WriteOp.update,
          replaces: 'nope',
        ),
      );
      expect(gone.status, StoryWriteStatus.failed);
      expect(gone.keySpent, isFalse);
    },
  );

  for (final step in [
    TxStep.afterRead,
    TxStep.afterApply,
    TxStep.afterJournal,
  ]) {
    test(
      'a cut at ${step.name} leaves nothing; the next try writes once',
      () async {
        cut = step;
        final it = item('studied Python for 45 minutes');
        final first = await commit().choose(it, ownerRefNow: owner());
        expect(first.state, isNot(StripItemState.saved));
        expect(await courses(), isEmpty);
        expect(await logs(), isEmpty);
        expect(await journal(), isEmpty);
        expect(await minutes(), 0);
        cut = null;
        final second = await commit().choose(first, ownerRefNow: owner());
        expect(second.state, StripItemState.saved);
        expect(await logs(), hasLength(1));
        expect(await minutes(), 45);
        expect(
          (await commit().undo(second, ownerRefNow: owner())).state,
          StripItemState.undone,
        );
        expect(await minutes(), 0);
      },
    );
  }

  test('two accounts: B never gets A\'s session, totals or undo', () async {
    final a = owner();
    final saved = await commit().choose(
      item('studied Python for 45 minutes'),
      ownerRefNow: a,
    );
    expect(saved.state, StripItemState.saved);
    ScopeService.setCurrentUserId('synthetic-b');
    final b = owner();
    expect(b, isNot(a));
    expect(await minutes(), 0);
    expect(await port.minutesOn(a, today), isEmpty);
    expect(await port.sessionsOn(a, today), isEmpty);
    // B taps A's undo: refused, A's session stays.
    final refused = await commit().undo(saved, ownerRefNow: b);
    expect(refused.note, StripNote.foreignOwner);
    expect(await logs(), hasLength(1));
    // A write under A's key while B is active: nothing written.
    final r = await kind.writer.write(
      saved.proposal,
      KindWriteContext(
        ownerRef: a,
        key: 'story:in-2:x:1',
        recordId: 'study:story:in-2:x:1',
        source: WriteSource.ui,
        occurredAt: now,
        gate: gate,
      ),
    );
    expect(r.status, StoryWriteStatus.foreignOwner);
    expect(await logs(), hasLength(1));
    // B's own course of the same name is B's: A's is never used.
    final bSaved = await commit().choose(
      proposeStory(
        StoryInput(
          inputId: 'in-b',
          text: 'studied Python for 20 minutes',
          ownerRef: b,
          writtenAt: now,
        ),
        [kind],
        now: now,
      ).single,
      ownerRefNow: b,
    );
    expect(bSaved.state, StripItemState.saved);
    expect(await courses(), hasLength(2));
    expect(await minutes(), 20);
    ScopeService.setCurrentUserId('synthetic-a');
    expect(await minutes(), 45);
  });

  test('a course of that name made meanwhile is never doubled', () async {
    final it = item('studied Python for 45 minutes');
    // The port decided "new course"; a screen adds one before the write runs.
    final r = await port.writeSession(
      KindWriteContext(
        ownerRef: owner(),
        key: 'k-1',
        recordId: 'study:k-1',
        source: WriteSource.ui,
        occurredAt: now,
        gate: _BeforeRun(gate, () => ownCourse('Python')),
      ),
      course: (it.proposal as StudyProposal).courseName!,
      type: StudyType.course,
      minutes: 45,
      day: today,
    );
    expect(r.status, WriteStatus.failed);
    expect(r.error, 'exists');
    expect(await courses(), hasLength(1));
    expect(await logs(), isEmpty);
    expect(await journal(), isEmpty);
  });

  test('a course deleted meanwhile: nothing written', () async {
    final id = await ownCourse('Python');
    final r = await port.writeSession(
      KindWriteContext(
        ownerRef: owner(),
        key: 'k-2',
        recordId: 'study:k-2',
        source: WriteSource.ui,
        occurredAt: now,
        gate: _BeforeRun(
          gate,
          () => (db.update(db.courses)..where((t) => t.id.equals(id))).write(
            CoursesCompanion(deletedAt: Value(now)),
          ),
        ),
      ),
      course: 'Python',
      type: StudyType.course,
      minutes: 45,
      day: today,
    );
    expect(r.status, WriteStatus.failed);
    expect(await logs(), isEmpty);
    expect(await journal(), isEmpty);
  });

  group('review round 1, write path', () {
    Future<dynamic> again(StripItem saved, String journalId) {
      final key = journalId.substring(2);
      return kind.writer.write(
        saved.proposal,
        KindWriteContext(
          ownerRef: owner(),
          key: key,
          recordId: 'study:$key',
          source: WriteSource.ui,
          occurredAt: now,
          gate: gate,
        ),
      );
    }

    Future<void> deleteCourse(String id) =>
        (db.update(db.courses)..where((t) => t.id.equals(id))).write(
          CoursesCompanion(deletedAt: Value(now)),
        );

    Future<dynamic> replace(String logId, {String key = 'story:in-1:x:1:r'}) =>
        kind.writer.write(
          item('studied Python for 50 minutes').proposal,
          KindWriteContext(
            ownerRef: owner(),
            key: key,
            recordId: logId,
            source: WriteSource.ui,
            occurredAt: now,
            gate: gate,
            op: WriteOp.update,
            replaces: logId,
          ),
        );

    test('a retry after a new course: an older course of that name made '
        'since does not turn it into a second session', () async {
      final saved = await commit().choose(
        item('studied Python for 45 minutes'),
        ownerRefNow: owner(),
      );
      final j = (await journal()).single;
      await db
          .into(db.courses)
          .insert(
            CoursesCompanion.insert(
              id: 'course-older',
              name: 'Python',
              type: 'online',
              startDate: '2026-01-01',
              createdAt: DateTime(2026),
              updatedAt: now,
              ownerRef: Value(owner()),
            ),
          );
      final r = await again(saved, j.journalId);
      expect(r.status, StoryWriteStatus.duplicate);
      expect(r.journalId, j.journalId);
      expect(await logs(), hasLength(1));
      expect(await journal(), hasLength(1));
      expect(await minutes(), 45);
    });

    test('a retry after a session on an own course that was deleted since '
        'makes no new course', () async {
      final id = await ownCourse('Python');
      final saved = await commit().choose(
        item('studied Python for 45 minutes'),
        ownerRefNow: owner(),
      );
      final j = (await journal()).single;
      expect(j.kind, Kinds042.studyLog);
      await deleteCourse(id);
      final r = await again(saved, j.journalId);
      expect(r.status, StoryWriteStatus.duplicate);
      expect(r.journalId, j.journalId);
      expect(await courses(), hasLength(1));
      expect(await logs(), hasLength(1));
      expect(await journal(), hasLength(1));
    });

    test(
      'replace of a session whose course was deleted: nothing written',
      () async {
        final id = await ownCourse('Python');
        await StudyLogService(
          db,
        ).logStudy(minutes: 45, courseId: id, date: now);
        final old = (await logs()).single;
        await deleteCourse(id);
        final before = (await journal()).length;
        final r = await replace(old.id);
        expect(r.status, StoryWriteStatus.failed);
        expect((await logs()).single.minutesStudied, 45);
        expect(await journal(), hasLength(before));
      },
    );

    test('replace of a deleted session: nothing written', () async {
      final id = await ownCourse('Python');
      await StudyLogService(db).logStudy(minutes: 45, courseId: id, date: now);
      final old = (await logs()).single;
      await (db.update(db.studyDailyLogs)..where((t) => t.id.equals(old.id)))
          .write(StudyDailyLogsCompanion(deletedAt: Value(now)));
      final before = (await journal()).length;
      final r = await replace(old.id);
      expect(r.status, StoryWriteStatus.failed);
      expect((await logs()).single.minutesStudied, 45);
      expect(await journal(), hasLength(before));
    });

    test('replace of another owner\'s session: nothing written', () async {
      ScopeService.setCurrentUserId('synthetic-b');
      final id = await ownCourse('Python');
      await StudyLogService(db).logStudy(minutes: 45, courseId: id, date: now);
      final theirs = (await logs()).single;
      ScopeService.setCurrentUserId('synthetic-a');
      final before = (await journal()).length;
      final r = await replace(theirs.id);
      expect(r.status, isNot(StoryWriteStatus.applied));
      expect((await logs()).single.minutesStudied, 45);
      expect(await journal(), hasLength(before));
    });

    test('the minutes are read with the owner taken, not the scope of the '
        'moment', () async {
      final aScope = ScopeService.currentScope();
      final a = owner();
      await commit().choose(
        item('studied Python for 45 minutes'),
        ownerRefNow: a,
      );
      ScopeService.setCurrentUserId('synthetic-b');
      final held = GateStudyStoryPort(
        db,
        scope: () => aScope,
        clock: () => now,
      );
      expect(await held.minutesOn(a, today), {'min': 45});
      expect(await port.minutesOn(a, today), isEmpty);
    });
  });

  group('the device guest', () {
    late Directory dir;
    final key = List<int>.generate(32, (i) => i + 3);
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('lifeos_l2_074_');
      EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
      ScopeService.setCurrentUserId(null);
      await HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));
      await HiveService.writeAppMeta({'schemaVersion': 1});
    });
    tearDown(() async {
      EncryptedBoxOpener.debugCipherProvider = null;
      await Hive.close();
      HiveService.debugResetInitializedForTesting();
      await dir.delete(recursive: true);
    });

    test('the guest\'s course and session carry no named owner; its journal '
        'row says guest; undo takes both back', () async {
      final saved = await commit().choose(
        item('studied Python for 45 minutes'),
        ownerRefNow: owner(),
      );
      expect(saved.state, StripItemState.saved);
      expect((await courses()).single.ownerRef, '');
      expect(await minutes(), 45);
      final j = (await journal()).single;
      expect((j.kind, j.ownerRef), (kStudyCourseStartKind, 'guest'));
      final undone = await commit().undo(saved, ownerRefNow: owner());
      expect(undone.state, StripItemState.undone);
      expect(await courses(), isEmpty);
      expect(await logs(), isEmpty);
    });
  });

  test('the last session deleted takes the course a story made along, both '
      'told at one moment; undo brings them back', () async {
    for (final (i, text) in [
      'studied Python for 45 minutes',
      'studied Python for 25 minutes',
    ].indexed) {
      final saved = await commit().choose(
        item(text, id: 'in-$i'),
        ownerRefNow: owner(),
      );
      expect(saved.state, StripItemState.saved);
    }
    final course = (await courses()).single.id;
    expect(await logs(), hasLength(2));

    Future<WriteResult> remove(String id) => port.remove(
      KindWriteContext(
        ownerRef: owner(),
        key: 'delete-$id',
        recordId: id,
        source: WriteSource.ui,
        occurredAt: now,
        gate: gate,
        op: WriteOp.delete,
        replaces: id,
      ),
    );
    Future<List<StudyDailyLogData>> standing() async => [
      for (final l in await logs())
        if (l.deletedAt == null) l,
    ];

    expect((await remove((await standing()).first.id)).ok, isTrue);
    expect((await courses()).single.deletedAt, isNull);
    final last = await remove((await standing()).single.id);
    expect(last.ok, isTrue);
    expect(await standing(), isEmpty);
    expect((await courses()).single.deletedAt, isNotNull);

    expect((await gate.undo(last.journalId!, ownerRef: owner())).ok, isTrue);
    expect((await courses()).single.deletedAt, isNull);
    expect((await standing()).single.courseId, course);
  });

  test('an undo after a later session of the course is refused', () async {
    final saved = await commit().choose(
      item('studied Python for 45 minutes'),
      ownerRefNow: owner(),
    );
    final id = (await courses()).single.id;
    await StudyLogService(db).logStudy(minutes: 25, courseId: id, date: now);
    final r = await commit().undo(saved, ownerRefNow: owner());
    expect(r.state, StripItemState.saved);
    expect(await logs(), hasLength(2));
    expect(await minutes(), 70);
  });

  test('without a port or with an asked field nothing is written', () async {
    final noPort = await StudyWriter().write(
      item('studied Python for 45 minutes').proposal,
      KindWriteContext(
        ownerRef: owner(),
        key: 'k',
        recordId: 'r',
        source: WriteSource.ui,
        occurredAt: now,
        gate: gate,
      ),
    );
    expect(noPort.status, StoryWriteStatus.noGate);
    for (final text in ['studied for 45 minutes', 'studied Python']) {
      final r = await kind.writer.write(
        item(text).proposal,
        KindWriteContext(
          ownerRef: owner(),
          key: 'k',
          recordId: 'r',
          source: WriteSource.ui,
          occurredAt: now,
          gate: gate,
        ),
      );
      expect(r.status, StoryWriteStatus.rejected, reason: text);
    }
    expect(await journal(), isEmpty);
    expect(
      await StudyMinutesTotal().read(TotalQuery(ownerRef: owner(), day: today)),
      isEmpty,
    );
  });

  for (final user in [null, 'synthetic-a']) {
    test('a session goes to the course spelled as said, '
        '${user == null ? 'guest' : 'account'}', () async {
      ScopeService.setCurrentUserId(user);
      for (final (older, newer) in [('Kar', 'Kâr'), ('Sir', 'Sır')]) {
        await ownCourse(older);
        final id = await ownCourse(newer);
        final saved = await commit().choose(
          item('studied $newer for 45 minutes', id: 'in-$newer'),
          ownerRefNow: owner(),
        );
        expect(saved.state, StripItemState.saved, reason: '${saved.note}');
        expect(
          (await logs()).map((l) => l.courseId),
          contains(id),
          reason: newer,
        );
      }
    });
  }
}

/// Runs [before] just before the gate's transaction (a screen or a sync
/// writes between the port's look and its write).
class _BeforeRun implements JournaledWriter {
  _BeforeRun(this._inner, this._before);
  final JournaledWriter _inner;
  final Future<void> Function() _before;

  @override
  Future<WriteResult> run(TxWrite w, Future<void> Function() apply) async {
    await _before();
    return _inner.run(w, apply);
  }

  @override
  Future<UndoResult> undo(String journalId, {required String ownerRef}) =>
      _inner.undo(journalId, ownerRef: ownerRef);
}
