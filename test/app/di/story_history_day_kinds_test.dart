// L2-080 — the kinds of the day in the history: the shared walk (read,
// correct, delete, undo, guest, another owner) for task, routine, habit
// check, study, journal entry and person, and what is special to each: a row
// the story did not make, a name or a day another record has, values a screen
// set, the reminder of a routine. Invented values only.
import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/app/di/routine_reminder_follow.dart';
import 'package:lifeos/application/sources/source_strip.dart'
    show kSourceVerdict;
import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/application/story/kinds/journal_entry_kind.dart';
import 'package:lifeos/application/story/kinds/person_kind.dart';
import 'package:lifeos/application/story/kinds/routine_kind.dart';
import 'package:lifeos/application/story/kinds/routine_story_port.dart';
import 'package:lifeos/application/story/kinds/study_kind.dart';
import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journal_gate_writer.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/task_story_writes.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';
import 'story_history_kind_cases.dart';

const _today = '2026-12-24';
const _before = '2026-12-23';

String? _text(Iterable<String> rows) => rows.isEmpty ? null : rows.join(';');

/// Saves a record of a source through the strip's own commit.
Future<void> _saveSource(
  StoryBindingHarness h,
  StoryKinds kinds,
  String owner,
  Proposal p,
) async {
  final ref = p.source!;
  final saved = await h
      .commit(kinds)
      .chooseSource(
        StripItem(
          itemId: 'src:${ref.sourceId}:${ref.externalId}',
          alternatives: [
            StripAlternative(
              p,
              StoryInput(
                inputId: 'src',
                text: '',
                ownerRef: owner,
                writtenAt: h.now,
              ),
            ),
          ],
          verdict: kSourceVerdict,
          source: ref,
        ),
        ownerRef: owner,
        ownerRefNow: owner,
        now: h.now,
      );
  expect(saved.state, StripItemState.saved, reason: '${saved.note}');
}

SourceRecordRef _ref(StoryBindingHarness h) =>
    SourceRecordRef(sourceId: 'file', externalId: 'row-1', readAt: h.now);

Future<void> _routine(StoryBindingHarness h, String id, String name) => h.db
    .into(h.db.routines)
    .insert(
      RoutinesCompanion.insert(
        id: id,
        moduleType: 'life',
        name: name,
        frequency: 'daily',
        createdAt: h.now,
        updatedAt: h.now,
        ownerRef: Value(OwnerAtWrite.now().rowOwner),
      ),
    );

Future<void> _course(StoryBindingHarness h, String id, String name) => h.db
    .into(h.db.courses)
    .insert(
      CoursesCompanion.insert(
        id: id,
        name: name,
        type: 'online',
        startDate: '2026-11-01',
        createdAt: DateTime.utc(2026, 11),
        updatedAt: DateTime.utc(2026, 11),
        ownerRef: Value(OwnerAtWrite.now().rowOwner),
      ),
    );

Future<String?> _tasks(StoryBindingHarness h, String owner) async => _text([
  for (final r in await h.db.select(h.db.records).get())
    if (r.kind == kTaskKind && !r.deleted)
      '${r.payload} ${r.localDay} ${r.recordedAt}',
]);

/// The day logs as the routine screens read them.
Future<String?> _logs(StoryBindingHarness h, String owner) async => _text([
  for (final r in await RoutineRepository(h.db).listActive())
    for (final l in await RoutineRepository(
      h.db,
    ).logsForRoutine(r.id, days: 100000))
      '${r.name} ${l.date} ${l.completed} ${l.skipped} ${l.value} ${l.note}',
]);

Future<String?> _routines(StoryBindingHarness h, String owner) async => _text([
  for (final r in await RoutineRepository(h.db).listActive())
    '${r.name} ${r.frequency} ${r.metadataJson}',
]);

Future<String?> _sessions(StoryBindingHarness h, String owner) async => _text([
  for (final l in await h.db.select(h.db.studyDailyLogs).get())
    if (l.deletedAt == null) '${l.courseId} ${l.date} ${l.minutesStudied}',
]);

Future<String?> _courses(StoryBindingHarness h, String owner) async {
  final all = [
    for (final c in await h.db.select(h.db.courses).get())
      if (c.deletedAt == null) '${c.name} ${c.type} ${c.startDate}',
  ];
  return _text([...all, ?await _sessions(h, owner)]);
}

Future<String?> _journal(StoryBindingHarness h, String owner) async => _text([
  for (final e
      in readJournalListInScope(ScopeService.currentScope()) ?? const [])
    jsonEncode(e),
]);

Future<String?> _people(StoryBindingHarness h, String owner) async => _text([
  for (final c in const PeopleStore().list(scope: ScopeService.currentScope()))
    jsonEncode(c.toJson()),
]);

/// Two kept cards of one name, each with words of its own.
Future<void> _twoCards(StoryBindingHarness h, String owner) async {
  await _answers(h, owner);
  await Hive.box<dynamic>('lifeos').put(
    PeopleStore.keyOf(ScopeService.currentScope()),
    [
      for (final id in const ['c1', 'c2'])
        {
          'id': id,
          'name': 'Anna',
          'isRole': false,
          'createdAt': '2026-10-01T00:00:00.000Z',
          'mentions': [
            {'date': '2026-10-01', 'snippet': 'words of $id'},
          ],
        },
    ],
  );
}

/// Saves 'met Anna today' on the kept card [id].
Future<void> _saveOn(
  StoryBindingHarness h,
  StoryKinds k,
  String o, {
  String id = 'c1',
  String input = 'in-1',
  String text = 'met Anna today',
}) async {
  final c = h.commit(k);
  final asked = await c.prepare(
    h.items(k, text, id: input, ownerRef: o).single,
    h.now,
  );
  final saved = await c.choose(
    c.fix(asked, 'card', id, h.now),
    ownerRefNow: o,
    now: h.now,
  );
  expect(saved.state, StripItemState.saved, reason: '${saved.note}');
}

/// Every card as kept while one holds the told words; null = none does.
Future<String?> _toldCards(StoryBindingHarness h, String owner) async {
  final all = await _people(h, owner);
  return all != null && all.contains('met Anna today') ? all : null;
}

/// The words on each card, by card id.
Map<String, List<String>> _saidOn() => {
  for (final c in const PeopleStore().list(scope: ScopeService.currentScope()))
    c.id: [for (final m in c.mentions) m.snippet],
};

/// The binding reads the answers of memory once they are loaded.
Future<void> _answers(StoryBindingHarness h, String owner) async {
  await SharedPreferences.getInstance();
  await Future<void>.delayed(Duration.zero);
}

Future<void> _saveEntry(StoryBindingHarness h, StoryKinds k, String o) =>
    _saveSource(
      h,
      k,
      o,
      JournalEntryProposal(
        ref: _ref(h),
        day: _before,
        text: 'A quiet evening.',
        time: '20:15',
      ),
    );

Future<void> _saveCheck(StoryBindingHarness h, StoryKinds k, String o) =>
    _saveSource(
      h,
      k,
      o,
      HabitCheckProposal(
        ref: _ref(h),
        routineId: 'r-read',
        habit: 'Read',
        day: _before,
        skipped: false,
      ),
    );

/// Records what was asked of the reminders.
class _Reminders extends NoOpRoutineNotificationService {
  _Reminders(super.db);
  final said = <String>[];
  @override
  Future<bool> schedule(Routine routine) async {
    said.add('set ${routine.name}');
    return true;
  }

  @override
  Future<bool> cancel(String routineId) async {
    said.add('cancel');
    return true;
  }
}

void main() {
  setUp(
    () => SharedPreferences.setMockInitialValues({
      'memory.sensitive.relationships': true,
    }),
  );

  historyKindTests([
    HistoryKindCase(
      name: 'open task',
      said: const {
        "raporu yaz'ın adını raporu gönder olarak değiştir": {
          'title': 'raporu gönder',
        },
      },
      kinds: () => [TaskKind()],
      save: (h, k, o) => saveText(h, k, o, 'bugün raporu yaz'),
      fields: const {
        'title': 'raporu yaz',
        'state': 'storyTaskStateOpen',
        'day': _today,
      },
      fix: const {'title': 'raporu gönder', 'day': '2026-12-26'},
      store: _tasks,
    ),
    HistoryKindCase(
      name: 'task told open, then done',
      said: const {},
      kinds: () => [TaskKind()],
      save: (h, k, o) => saveText(h, k, o, 'bugün raporu yaz'),
      fix: const {'state': 'storyTaskStateDone'},
      store: _tasks,
    ),
    HistoryKindCase(
      name: 'routine log',
      said: const {},
      kinds: () => [RoutineKind()],
      prepare: (h, o) => _routine(h, 'r-yoga', 'Yoga'),
      save: (h, k, o) => saveText(h, k, o, 'bugün yogamı yaptım'),
      fields: const {
        'routine': 'Yoga',
        'state': 'storyRoutineStateDone',
        'day': _today,
      },
      fix: const {'state': 'storyRoutineStateSkipped', 'day': _before},
      store: _logs,
    ),
    HistoryKindCase(
      name: 'routine',
      said: const {
        'change meditate to 15 minutes': {'minutes': Quantity(15, 'min')},
        'change the name of meditate to breathe': {'name': 'breathe'},
      },
      kinds: () => [RoutineKind()],
      save: (h, k, o) =>
          saveText(h, k, o, 'I will meditate every morning for 10 minutes'),
      fields: const {
        'name': 'meditate',
        'frequency': 'storyRoutineFreqDaily',
        'minutes': Quantity(10, 'min'),
      },
      fix: const {
        'name': 'breathe',
        'frequency': 'storyRoutineFreqWeekdays',
        'minutes': Quantity(15, 'min'),
      },
      store: _routines,
    ),
    HistoryKindCase(
      name: 'habit check',
      said: const {},
      kinds: () => [HabitCheckKind()],
      prepare: (h, o) => _routine(h, 'r-read', 'Read'),
      save: _saveCheck,
      fields: const {'state': 'storyRoutineStateDone', 'day': _before},
      fix: const {'state': 'storyRoutineStateSkipped', 'day': '2026-12-22'},
      store: _logs,
    ),
    HistoryKindCase(
      name: 'study session',
      said: const {
        'change Python to 60 minutes': {'minutes': Quantity(60, 'min')},
        'make my Python session 60 minutes': {'minutes': Quantity(60, 'min')},
      },
      kinds: () => [StudyKind()],
      prepare: (h, o) => _course(h, 'c-py', 'Python'),
      save: (h, k, o) => saveText(h, k, o, 'studied Python for 45 minutes'),
      fields: const {'course': 'Python', 'minutes': Quantity(45, 'min')},
      fix: const {'minutes': Quantity(60, 'min'), 'day': _before},
      store: _sessions,
    ),
    HistoryKindCase(
      name: 'study, new course',
      said: const {
        'ändere das Python auf 60 Minuten': {'minutes': Quantity(60, 'min')},
      },
      kinds: () => [StudyKind()],
      save: (h, k, o) => saveText(h, k, o, 'studied Python for 45 minutes'),
      fields: const {
        'course': 'Python',
        'type': 'storyStudyTypeCourse',
        'minutes': Quantity(45, 'min'),
        'day': _today,
      },
      fix: const {
        'course': 'Java',
        'type': 'storyStudyTypeBook',
        'minutes': Quantity(60, 'min'),
        'day': _before,
      },
      store: _courses,
    ),
    HistoryKindCase(
      name: 'journal entry',
      said: const {},
      kinds: () => [JournalEntryKind()],
      save: _saveEntry,
      fields: const {'text': 'A quiet evening.', 'day': _before},
      fix: const {'text': 'A long walk.', 'day': '2026-12-22'},
      store: _journal,
    ),
    HistoryKindCase(
      name: 'person',
      said: const {
        'change the name of Anna to Hanna': {'name': 'Hanna'},
      },
      kinds: () => [PersonKind()],
      prepare: _answers,
      save: (h, k, o) => saveText(h, k, o, 'met Anna today'),
      fields: const {'name': 'Anna'},
      fix: const {'name': 'Hanna'},
      store: _people,
    ),
    HistoryKindCase(
      name: 'person on a kept card',
      said: const {},
      kinds: () => [PersonKind()],
      prepare: _twoCards,
      save: _saveOn,
      fields: const {'name': 'Anna', 'card': 'c1'},
      fix: const {'card': 'c2'},
      store: _toldCards,
    ),
  ]);

  group('special to the day:', () {
    final h = StoryBindingHarness();
    setUp(h.setUp);
    tearDown(h.tearDown);
    const a = storyBindingOwnerA;

    StoryHistory history(StoryKinds kinds) => StoryHistory(
      kinds: kinds,
      index: StoryHistoryIndexes.current!,
      journal: StoryJournalLookups.current!,
      activeOwner: () => a,
    );

    Future<HistoryRecord> only(StoryKinds k) async =>
        (await history(k).list(a)).single;

    var taps = 0;
    Future<HistoryResult> fix(
      StoryKinds k,
      HistoryRecord r,
      Map<String, Object?> to, {
      DateTime? now,
    }) => history(
      k,
    ).correct(r, to, ownerRefNow: a, actionId: 'x${taps++}', now: now ?? h.now);
    Future<HistoryResult> remove(StoryKinds k, HistoryRecord r) =>
        history(k).delete(
          r,
          confirmed: true,
          ownerRefNow: a,
          actionId: 'x${taps++}',
          now: h.now,
        );

    test('a task the story only closed: the change is corrected or undone, '
        'the task is never deleted from it', () async {
      final k = StoryKinds.forTest([TaskKind()]);
      await saveText(h, k, a, 'bugün raporu yaz');
      final made = await only(k);
      // The task was kept elsewhere: no story of the history made it.
      await StoryOriginStores.current!.forget(a, made.journalId);
      final open = await _tasks(h, a);
      final c = h.commit(k);
      final done = await c.choose(
        await c.prepare(
          h.items(k, 'raporu bitirdim', id: 'in-2').single,
          h.now,
        ),
        ownerRefNow: a,
        now: h.now,
      );
      expect(done.state, StripItemState.saved);
      final closed = await _tasks(h, a);
      final r = await only(k);
      expect(r.recordId, made.recordId);
      expect([r.made, r.canCorrect, r.canDelete], [false, true, false]);
      expect((await remove(k, r)).status, HistoryStatus.notOffered);
      expect(await _tasks(h, a), closed);
      final undo = await history(k).undo(r, r.journalId, ownerRefNow: a);
      expect(undo.status, HistoryStatus.applied);
      expect(await _tasks(h, a), open);
    });

    for (final firstLast in [false, true]) {
      test('two sessions of a course the story made, both deleted '
          '(${firstLast ? 'the first last' : 'in turn'}): each deletion and '
          'its undo sit on their own record', () async {
        final k = StoryKinds.forTest([StudyKind()]);
        final c = h.commit(k);
        for (final (i, text) in [
          'studied Python for 45 minutes',
          'studied Python for 25 minutes',
        ].indexed) {
          final saved = await c.choose(
            await c.prepare(h.items(k, text, id: 'in-$i').single, h.now),
            ownerRefNow: a,
            now: h.now,
          );
          expect(saved.state, StripItemState.saved);
          if (i > 0) continue;
          // The second is told a minute later (the store keeps seconds).
          final at = h.now.subtract(const Duration(minutes: 1));
          await h.db
              .update(h.db.courses)
              .write(
                CoursesCompanion(createdAt: Value(at), updatedAt: Value(at)),
              );
          await h.db
              .update(h.db.studyDailyLogs)
              .write(
                StudyDailyLogsCompanion(
                  createdAt: Value(at),
                  updatedAt: Value(at),
                ),
              );
        }
        Future<Map<String, HistoryRecord>> told() async => {
          for (final r in await history(k).list(a)) r.origin.words: r,
        };
        Future<List<Object?>> stored() async => [
          for (final r in await h.db.select(h.db.courses).get()) r.deletedAt,
          for (final r in await h.db.select(h.db.studyDailyLogs).get())
            (r.minutesStudied, r.deletedAt == null),
        ];
        final saved = await told();
        final before = await stored();
        expect(saved, hasLength(2));
        final order = firstLast
            ? saved.keys.toList().reversed.toList()
            : saved.keys.toList();
        final ids = {for (final e in saved.entries) e.key: e.value.recordId};

        final gone = <String>[];
        for (final words in order) {
          final r = await remove(k, (await told())[words]!);
          expect(r.status, HistoryStatus.applied);
          gone.add(r.journalId!);
          final now = await told();
          expect({for (final e in now.entries) e.key: e.value.recordId}, ids);
          expect(now[words]!.state, HistoryState.deleted, reason: words);
          expect(now[words]!.journalId, r.journalId);
        }
        for (final r in (await told()).values) {
          expect(r.state, HistoryState.deleted);
        }
        final all = await h.db.select(h.db.courses).get();
        expect(all.single.deletedAt, isNotNull);

        // Not under a course that is still gone: it would be in no list.
        final early = (await told())[order[0]]!;
        final no = await history(k).undo(early, gone[0], ownerRefNow: a);
        // The first session stands for the course, and that was deleted since;
        // the other session itself was changed by nobody.
        expect(
          no.status,
          firstLast ? HistoryStatus.interfered : HistoryStatus.rejected,
        );
        expect((await told())[order[0]]!.state, HistoryState.deleted);

        // The last deletion is taken back first, each on its own record.
        for (final i in [1, 0]) {
          final r = (await told())[order[i]]!;
          expect(r.journalId, gone[i]);
          final undo = await history(k).undo(r, gone[i], ownerRefNow: a);
          expect(undo.status, HistoryStatus.applied);
          final now = await told();
          expect(now[order[i]]!.state, HistoryState.saved);
          expect(now[order[i]]!.canDelete, isTrue);
          expect(
            now[order[1 - i]]!.state,
            [HistoryState.saved, HistoryState.deleted][i],
          );
        }
        expect(await stored(), before);
      });
    }

    test('an open task of an earlier day: its words are corrected, its day '
        'stays', () async {
      final k = StoryKinds.forTest([TaskKind()]);
      await saveText(h, k, a, 'bugün raporu yaz');
      final r = await fix(k, await only(k), const {
        'title': 'raporu gönder',
      }, now: DateTime(2026, 12, 28, 9));
      expect(r.status, HistoryStatus.applied, reason: '${r.problems}');
      expect((await only(k)).proposal!.field('day')?.value, _today);
    });

    test('a title another open task has is refused, both stay', () async {
      final k = StoryKinds.forTest([TaskKind()]);
      await saveText(h, k, a, 'bugün raporu yaz');
      final first = await only(k);
      final c = h.commit(k);
      final second = await c.choose(
        await c.prepare(
          h.items(k, 'bugün faturayı öde', id: 'in-2').single,
          h.now,
        ),
        ownerRefNow: a,
        now: h.now,
      );
      expect(second.state, StripItemState.saved);
      final before = await _tasks(h, a);
      final r = await fix(k, first, const {'title': 'faturayı öde'});
      expect(r.status, HistoryStatus.rejected);
      expect(await _tasks(h, a), before);
    });

    test('a log keeps its note and its fraction of a minute when its day '
        'changes; a day logged already is refused', () async {
      final k = StoryKinds.forTest([RoutineKind()]);
      await _routine(h, 'r-yoga', 'Yoga');
      await saveText(h, k, a, 'bugün yogamı yaptım');
      await h.db
          .update(h.db.routineLogs)
          .write(
            const RoutineLogsCompanion(note: Value('own'), value: Value(12.5)),
          );
      final r = await only(k);
      expect(
        (await fix(k, r, const {'day': _before})).status,
        HistoryStatus.applied,
      );
      expect(await _logs(h, a), 'Yoga $_before true false 12.5 own');

      await h.db
          .into(h.db.routineLogs)
          .insert(
            RoutineLogsCompanion.insert(
              id: 'other',
              routineId: 'r-yoga',
              date: '2026-12-22',
              completed: true,
              createdAt: h.now,
              updatedAt: h.now,
            ),
          );
      final all = await _logs(h, a);
      final taken = await fix(k, await only(k), const {'day': '2026-12-22'});
      expect(taken.status, HistoryStatus.rejected);
      expect(await _logs(h, a), all);
    });

    test('a routine keeps what its screen set; a name another routine has '
        'is refused', () async {
      final k = StoryKinds.forTest([RoutineKind()]);
      await saveText(h, k, a, 'I will meditate every morning for 10 minutes');
      final id = (await only(k)).recordId;
      Future<Map<String, dynamic>> meta() async =>
          jsonDecode(
                (await (h.db.select(
                  h.db.routines,
                )..where((t) => t.id.equals(id))).getSingle()).metadataJson,
              )
              as Map<String, dynamic>;
      await (h.db.update(h.db.routines)..where((t) => t.id.equals(id))).write(
        RoutinesCompanion(
          metadataJson: Value(jsonEncode({...await meta(), 'screen': 7})),
        ),
      );
      expect(
        (await fix(k, await only(k), const {'name': 'breathe'})).status,
        HistoryStatus.applied,
      );
      expect((await meta())['screen'], 7);

      await _routine(h, 'r-yoga', 'Yoga');
      final all = await _routines(h, a);
      final r = await fix(k, await only(k), const {'name': 'yoga'});
      expect(r.status, HistoryStatus.rejected);
      expect(await _routines(h, a), all);
    });

    test('the reminder of a routine follows a correction, a deletion and '
        'its undo', () async {
      final reminders = _Reminders(h.db);
      RoutineStoryPorts.current = GateRoutineStoryPort(
        h.db,
        follow: RoutineReminderFollow(h.db, reminders).follow,
      );
      final k = StoryKinds.forTest([RoutineKind()]);
      await saveText(h, k, a, 'every weekday walk at 7:30');
      expect(reminders.said, isEmpty);
      expect(
        (await fix(k, await only(k), const {'name': 'stroll'})).status,
        HistoryStatus.applied,
      );
      expect(reminders.said.toSet(), {'set stroll'});
      final gone = await remove(k, await only(k));
      expect(gone.status, HistoryStatus.applied);
      await pumpEventQueue();
      expect(reminders.said.last, 'cancel');
      await history(k).undo(await only(k), gone.journalId!, ownerRefNow: a);
      await pumpEventQueue();
      expect(reminders.said.last, 'set stroll');
    });

    test('a course the person used since stays when its first session is '
        'deleted; a name another course has is refused', () async {
      final k = StoryKinds.forTest([StudyKind()]);
      await saveText(h, k, a, 'studied Python for 45 minutes');
      await _course(h, 'c-java', 'Java');
      final r = await only(k);
      final taken = await fix(k, r, const {'course': 'java'});
      expect(taken.status, HistoryStatus.rejected);

      await h.db
          .into(h.db.studyDailyLogs)
          .insert(
            StudyDailyLogsCompanion.insert(
              id: 'other',
              date: _today,
              courseId: r.recordId,
              minutesStudied: 20,
              completed: true,
              createdAt: DateTime.utc(2027),
              updatedAt: DateTime.utc(2027),
            ),
          );
      final gone = await remove(k, r);
      expect(gone.status, HistoryStatus.applied);
      expect(await _sessions(h, a), '${r.recordId} $_today 20');
      expect(await _courses(h, a), contains('Python'));
      await history(k).undo(await only(k), gone.journalId!, ownerRefNow: a);
      expect(await _sessions(h, a), contains(' 45'));
    });

    test('a change of an entry leaves every other entry as it is, also '
        'through the undo, and keeps its title and time', () async {
      final k = StoryKinds.forTest([JournalEntryKind()]);
      await _saveEntry(h, k, a);
      final scope = ScopeService.currentScope();
      List<Map<String, dynamic>> list() => readJournalListInScope(scope)!;
      Future<void> own(String id) => JournalGateWriter.save(
        scope,
        (now) => [
          ...now,
          {
            'id': id,
            'date': '2026-12-20T09:00:00.000',
            'title': '',
            'content': 'words of $id',
            'sentiment': 'neutral',
          },
        ],
      );
      await own('own-1');
      final r = await only(k);
      final was = list().firstWhere((e) => e['id'] == r.recordId);
      final done = await fix(k, r, const {'day': '2026-12-22'});
      expect(done.status, HistoryStatus.applied);
      final now = list().firstWhere((e) => e['id'] == r.recordId);
      expect(
        '${now['date']}'.substring(10),
        '${was['date']}'.substring(10, '${now['date']}'.length),
      );
      expect(now['title'], was['title']);
      expect(now['content'], was['content']);
      await own('own-2');
      final gone = await remove(k, await only(k));
      expect(gone.status, HistoryStatus.applied);
      expect({for (final e in list()) e['id']}, {'own-1', 'own-2'});
      await own('own-3');
      final undo = await history(
        k,
      ).undo(await only(k), gone.journalId!, ownerRefNow: a);
      expect(undo.status, HistoryStatus.applied);
      expect(
        {for (final e in list()) e['id']},
        {'own-1', 'own-2', 'own-3', r.recordId},
      );
    });

    test(
      'a card with other words on it is neither renamed nor deleted, a '
      'deletion takes the story\'s own words alone; a name another card has is refused',
      () async {
        await _answers(h, a);
        final k = StoryKinds.forTest([PersonKind()]);
        await saveText(h, k, a, 'met Anna today');
        final r = await only(k);
        final box = Hive.box<dynamic>('lifeos');
        final key = PeopleStore.keyOf('user-a');
        List<Map<String, dynamic>> cards() => [
          for (final c in box.get(key) as List)
            Map<String, dynamic>.from(c as Map),
        ];
        final alone = cards();
        await box.put(key, [
          ...alone,
          {...alone.single, 'id': 'c-2', 'name': 'Bella'},
        ]);
        final taken = await fix(k, r, const {'name': 'bella'});
        expect(taken.status, HistoryStatus.rejected);

        final used = [
          {
            ...alone.single,
            'mentions': [
              ...alone.single['mentions'] as List,
              {'date': _before, 'snippet': 'told elsewhere'},
            ],
          },
        ];
        await box.put(key, used);
        expect((await only(k)).canCorrect, isFalse);
        expect((await fix(k, r, const {'name': 'Hanna'})).written, isFalse);
        expect(jsonEncode(cards()), jsonEncode(used));
        final gone = await remove(k, r);
        expect(gone.status, HistoryStatus.applied);
        expect(_saidOn(), {
          alone.single['id']: ['told elsewhere'],
        });
        await history(k).undo(await only(k), gone.journalId!, ownerRefNow: a);
        expect(jsonEncode(cards()), jsonEncode(used));
      },
    );

    test('a move takes only the words of that story: other words, both '
        'names and the number of cards stay; the undo puts both cards back '
        'exactly', () async {
      await _twoCards(h, a);
      final k = StoryKinds.forTest([PersonKind()]);
      await _saveOn(h, k, a);
      await _saveOn(h, k, a, input: 'in-2', text: 'called Anna');
      final before = await _people(h, a);
      final list = await history(k).list(a);
      expect(list, hasLength(2), reason: 'each story is a record of its own');
      final r = list.firstWhere((x) => x.origin.story == 'met Anna today');
      expect(r.editable, {'card'});
      final spec = r.proposal!.field('card')!.spec as ChoiceSpec;
      expect(spec.options, ['c1', 'c2']);
      expect(spec.names['c1'], startsWith('Anna'));
      expect(spec.names['c2'], contains('words of c2'));
      expect(spec.names['c1'], isNot(spec.names['c2']));

      final moved = await fix(k, r, const {'card': 'c2'});
      expect(moved.status, HistoryStatus.applied);
      expect(_saidOn(), {
        'c1': ['words of c1', 'called Anna'],
        'c2': ['words of c2', 'met Anna today'],
      });
      expect(
        {for (final c in const PeopleStore().list(scope: 'user-a')) c.name},
        {'Anna'},
      );
      final now = (await history(
        k,
      ).list(a)).firstWhere((x) => x.recordId == r.recordId);
      final undo = await history(k).undo(now, moved.journalId!, ownerRefNow: a);
      expect(undo.status, HistoryStatus.applied);
      expect(await _people(h, a), before);
    });

    test('a card of another owner, of another name or of no one is refused; '
        'nothing changes', () async {
      await _twoCards(h, a);
      final box = Hive.box<dynamic>('lifeos');
      final mine = PeopleStore.keyOf('user-a');
      Map<String, Object?> card(String id, String name) => {
        'id': id,
        'name': name,
        'isRole': false,
        'createdAt': '2026-10-01T00:00:00.000Z',
        'mentions': <Object?>[],
      };
      await box.put(mine, [...box.get(mine) as List, card('c3', 'Bella')]);
      await box.put(PeopleStore.keyOf('user-b'), [card('b1', 'Anna')]);
      final k = StoryKinds.forTest([PersonKind()]);
      await _saveOn(h, k, a);
      final before = await _people(h, a);
      final r = await only(k);
      for (final id in const ['b1', 'c3', 'none', 'entity:none', '']) {
        final to = await fix(k, r, {'card': id});
        expect(to.written, isFalse, reason: id);
      }
      expect(await _people(h, a), before);
      expect(
        jsonEncode(box.get(PeopleStore.keyOf('user-b'))),
        jsonEncode([card('b1', 'Anna')]),
      );
    });

    test('the only card of the name: no other card is offered; a deletion '
        'takes the told words alone, the undo puts the card back', () async {
      await _twoCards(h, a);
      final box = Hive.box<dynamic>('lifeos');
      final key = PeopleStore.keyOf('user-a');
      await box.put(key, [(box.get(key) as List).first]);
      final kept = await _people(h, a);
      final k = StoryKinds.forTest([PersonKind()]);
      await _saveOn(h, k, a);
      final told = await _people(h, a);
      final r = await only(k);
      expect(r.editable, isEmpty);
      expect(r.canCorrect, isFalse);
      final gone = await remove(k, r);
      expect(gone.status, HistoryStatus.applied);
      expect(await _people(h, a), kept);
      await history(k).undo(await only(k), gone.journalId!, ownerRefNow: a);
      expect(await _people(h, a), told);
    });

    test('a card changed after the move: its undo writes nothing', () async {
      await _twoCards(h, a);
      final k = StoryKinds.forTest([PersonKind()]);
      await _saveOn(h, k, a);
      final moved = await fix(k, await only(k), const {'card': 'c2'});
      expect(moved.status, HistoryStatus.applied);
      await _saveOn(h, k, a, id: 'c2', input: 'in-2', text: 'called Anna');
      final before = await _people(h, a);
      final r = (await history(
        k,
      ).list(a)).firstWhere((x) => x.origin.story == 'met Anna today');
      final undo = await history(k).undo(r, moved.journalId!, ownerRefNow: a);
      expect(undo.status, HistoryStatus.interfered);
      expect(await _people(h, a), before);
    });

    for (final gone in const ['c1', 'c2']) {
      for (final undone in const [false, true]) {
        test('$gone removed on the people screen after a move'
            '${undone ? ' and its undo' : ''}: no journal row keeps the two '
            'cards, an undo writes nothing', () async {
          await _twoCards(h, a);
          final k = StoryKinds.forTest([PersonKind()]);
          await _saveOn(h, k, a);
          final r = await only(k);
          final moved = await fix(k, r, const {'card': 'c2'});
          expect(moved.status, HistoryStatus.applied);
          if (undone) {
            await history(
              k,
            ).undo(await only(k), moved.journalId!, ownerRefNow: a);
          }
          await const PeopleStore().remove(gone);
          final before = await _people(h, a);
          expect(_saidOn().keys, [gone == 'c1' ? 'c2' : 'c1']);

          final rows = await h.db.select(h.db.writeJournals).get();
          final of = [
            for (final j in rows)
              if (j.journalId == moved.journalId || j.undoOf == moved.journalId)
                j,
          ];
          expect(of, hasLength(undone ? 2 : 1));
          for (final j in of) {
            expect(j.inverseEnc, isEmpty);
            expect(j.recordId, isEmpty);
          }
          final undo = await JournaledWriters.current!.undo(
            moved.journalId!,
            ownerRef: a,
          );
          expect(undo.status, isNot(UndoStatus.undone));
          expect(await _people(h, a), before);
        });
      }

      test('a move and its undo wait while $gone is being erased', () async {
        await _twoCards(h, a);
        final k = StoryKinds.forTest([PersonKind()]);
        await _saveOn(h, k, a);
        final r = await only(k);

        Future<T> held<T>(Future<T> Function() act) async {
          final inside = Completer<void>(), free = Completer<void>();
          final erasing = RecordErasureHook.guard<void>([gone], () async {
            inside.complete();
            await free.future;
          });
          await inside.future;
          final before = await _people(h, a);
          final acting = act();
          await Future<void>.delayed(const Duration(milliseconds: 50));
          final during = await _people(h, a);
          free.complete();
          await erasing;
          final result = await acting;
          expect(during, before);
          expect(await _people(h, a), isNot(before));
          return result;
        }

        final moved = await held(() => fix(k, r, const {'card': 'c2'}));
        expect(moved.status, HistoryStatus.applied);
        final undo = await held(
          () => JournaledWriters.current!.undo(moved.journalId!, ownerRef: a),
        );
        expect(undo.status, UndoStatus.undone);
      });
    }
  });
}
