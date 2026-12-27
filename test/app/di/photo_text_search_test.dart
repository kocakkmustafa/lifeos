// L2-094 — the text of a photo and the search, through the app's own path:
// the phone's reader (its channel stood in for), the text the person kept,
// the app's saving of the confirmed answer, the app's index, the delete of
// the opened record. No record is written by the test. The text stands once,
// inside the entry it was sent with, and goes, comes back, changes hands and
// leaves the phone with that entry.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Table, TableInfo;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/found_record_delete.dart';
import 'package:lifeos/app/di/image_text_reader_binding.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/search/search_fold.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/finance/data/finance_export_owner_scope.dart';
import 'package:lifeos/features/image_text/domain/image_text_reader.dart';
import 'package:lifeos/features/image_text/domain/image_text_session.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/ai_answer_sources.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/domain/models/daily_models.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

const _channel = MethodChannel('lifeos.image.text');
const _dayKey = '2026-11-08';
const _word = 'ışıkgöl';

const _water = AiAction(
  type: 'health_log',
  date: _dayKey,
  data: {'water_ml': 500},
);
const _sleepAndWater = AiAction(
  type: 'health_log',
  date: _dayKey,
  data: {'sleep_hours': 7, 'water_ml': 500},
);
const _calories = AiAction(
  type: 'health_log',
  date: _dayKey,
  data: {'calories': 640},
);
const _money = AiAction(
  type: 'finance_tx',
  date: _dayKey,
  data: {'amount': 350, 'tx_type': 'expense', 'category': 'food'},
);
const _study = AiAction(
  type: 'education_log',
  date: _dayKey,
  data: {'minutes_studied': 40, 'course_name': 'Hat'},
);
const _alignment = AiAction(
  type: 'life_alignment',
  date: _dayKey,
  data: {'alignment_score': 70},
);

/// The open box [name] under the type it was opened with.
Box<Object?> _openBox(String name) {
  final open = <Box<Object?> Function()>[
    () => Hive.box<Map>(name),
    () => Hive.box<String>(name),
    () => Hive.box<DailySummary>(name),
    () => Hive.box<dynamic>(name),
  ];
  for (final box in open) {
    try {
      return box();
    } on HiveError {
      continue;
    }
  }
  throw StateError('box $name has a type this test cannot read');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  final day = DateTime(2026, 11, 8);
  late ProviderContainer container;
  late BrainDatabase brain;

  Future<void> start() async {
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(h.db),
        brainStoreProvider.overrideWithValue(BrainStore.bound!),
      ],
    );
    container.read(searchIndexProvider);
    await container.read(memoryCategoryPreferencesProvider.future);
  }

  setUp(() async {
    await h.setUp();
    SharedPreferences.setMockInitialValues({
      for (final c in MemoryCategoryPreferences.categories)
        MemoryCategoryPreferences.key(c): true,
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          _channel,
          (_) async => ['Işıkgöl konseri', '12 Ocak 20:30'],
        );
    brain = BrainDatabase(NativeDatabase.memory());
    BrainStore.bound = BrainStore(
      repository: DriftBrainRepository(brain),
      index: DriftSemanticIndex(brain),
      erase: brain.eraseAll,
      legacyClaimant: (_) => null,
    );
    await start();
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
    container.dispose();
    BrainStore.bound = null;
    await brain.close();
    await h.tearDown();
  });

  String owner() => RecordErasureHook.currentOwnerRef();
  SearchIndex index() => container.read(searchIndexProvider);

  Future<List<String>> find(String text, {int mask = SearchSensitive.all}) =>
      index().search(
        SearchQuery(text: text),
        owner: owner(),
        enabledMask: mask,
      );

  void expectNoWord() {
    for (final body in index().debugBodies()) {
      expect(searchFold(body), isNot(contains(searchFold(_word))));
    }
  }

  /// A photo read by the app's own binding of a reading; the text kept.
  Future<String> readPhoto() async {
    final photo = File('${h.fixture.path}/image_picker_1.jpg')
      ..writeAsBytesSync([1, 2, 3]);
    final session = ImageTextSession(
      photos: ({required gallery}) async => photo.path,
      reader: imageTextReaderFor(on: true, platform: TargetPlatform.iOS),
      owner: owner,
      release: (path) => File(path).delete(),
    );
    expect(await session.pick(gallery: true), ImageTextPick.picked);
    final read = await session.read();
    await session.close();
    expect(photo.existsSync(), isFalse, reason: 'the photo is not kept');
    return keptText((read! as ImageTextRead).lines);
  }

  /// The person approves [actions]: the app's own saving, as the journal
  /// screen calls it. The count saved, and whether the text was kept.
  Future<(int, bool)> send(List<AiAction> actions, {String? text}) async {
    final result = AiParseResult(confidence: 1, actions: actions);
    final now = DateTime(2026, 11, 8, 12);
    final source = AiAnswerSource(text: text ?? '', reference: now, now: now);
    for (final g in source.check(result).gaps) {
      source.confirm(g);
    }
    var kept = text != null;
    final n = await container
        .read(aiEntryApplyServiceProvider)
        .apply(
          result,
          source: source,
          photoText: text,
          onPhotoTextNotKept: () => kept = false,
        );
    return (n, kept);
  }

  /// The record the last [delete] took.
  late SearchHit deleted;

  Future<FoundDeleteResult> delete(String ref) async {
    final hit = await index().open(
      ref,
      owner: owner(),
      enabledMask: SearchSensitive.all,
    );
    expect(hit, isNotNull, reason: ref);
    final deletes = container.read(foundRecordDeleteProvider);
    expect(await deletes.offered(hit!), isTrue, reason: ref);
    deleted = hit;
    return deletes.delete(hit, owner: owner());
  }

  /// Every place of the stores that still holds the word, readable.
  Future<List<String>> places() async {
    final out = <String>[];
    for (final db in [h.db, brain]) {
      for (final t in db.allTables) {
        final rows = await db
            .customSelect('SELECT * FROM "${t.actualTableName}"')
            .get();
        for (final row in rows) {
          for (final MapEntry(:key, :value) in row.data.entries) {
            final s = value is Uint8List
                ? utf8.decode(value, allowMalformed: true)
                : '$value';
            if (s.contains('Işıkgöl')) out.add('${t.actualTableName}.$key');
          }
        }
      }
    }
    void look(
      String name,
      Iterable<Object?> keys,
      Object? Function(Object?) get,
    ) {
      for (final k in keys) {
        if ('${get(k)}'.contains('Işıkgöl')) out.add('$name/$k');
      }
    }

    for (final name in FullExportService.userBoxes) {
      if (!Hive.isBoxOpen(name)) continue;
      final box = _openBox(name);
      look(name, box.keys, (k) => box.get(k));
    }
    return out;
  }

  /// The undo the app offers right after the delete.
  Future<void> undoDelete({bool back = true}) async {
    final deletes = container.read(foundRecordDeleteProvider);
    expect(deletes.undoable(deleted), isTrue);
    expect(await deletes.undo(deleted, owner: owner()), back);
  }

  test('the health entries are among the places looked at', () {
    expect(FullExportService.userBoxes, contains(HealthEntryStore.boxName));
  });

  test('read and not sent: nothing of it is kept anywhere', () async {
    expect(await readPhoto(), contains('Işıkgöl'));
    expect(await find(_word), isEmpty);
    expectNoWord();
    expect(await places(), isEmpty);
  });

  test('typed words are never kept as a text', () async {
    expect(await send([_water, _money, _study]), (3, false));
    expect(await places(), isEmpty);
    final metas = [
      for (final e in container.read(healthEntriesProvider(day))) e.meta,
    ];
    expect(metas, [null]);
  });

  for (final account in ['user-a', null]) {
    group(account ?? 'a guest', () {
      setUp(() => ScopeService.setCurrentUserId(account));

      for (final (name, actions, prefix) in [
        ('water', [_water], 'health:'),
        ('sleep and water: once', [_sleepAndWater], 'health:'),
        ('totals of the day only', [_calories], 'health:'),
        ('money', [_money], 'money:'),
        ('study', [_study], 'table:study_daily_logs:'),
        (
          'several: the health entry, once',
          [_study, _money, _water],
          'health:',
        ),
        ('money before study', [_study, _money], 'money:'),
      ]) {
        test('$name: found by its words in one entry; the entry deleted, no '
            'word is left', () async {
          final text = await readPhoto();
          expect(await send(actions, text: text), (actions.length, true));
          final hits = await find('isikgol');
          expect(hits, hasLength(1));
          expect(hits.single, startsWith(prefix));
          expect(await places(), hasLength(1), reason: 'kept once');
          final others = {...await find('food'), ...await find('hat')}
            ..remove(hits.single);
          if (actions.length == 1) others.clear();

          expect(await delete(hits.single), FoundDeleteResult.deleted);
          expect(await find(_word), isEmpty);
          expectNoWord();
          expect(await places(), isEmpty);
          expect(
            {...await find('food'), ...await find('hat')},
            others,
            reason: 'the other entries stay',
          );
        });
      }
    });
  }

  group('every way to delete an entry takes the words of its photo', () {
    Future<String> only(TableInfo<Table, dynamic> table) async =>
        (await h.db
                .customSelect('SELECT id FROM "${table.actualTableName}"')
                .getSingle())
            .read<String>('id');

    for (final (way, action, run) in [
      (
        'money, in the list of Finance',
        _money,
        () async {
          final id = await only(h.db.financeTransactions);
          final r = await container.read(savedMoneyChangeProvider).delete(id);
          expect(r.change, RecordChange.done);
          return () async => expect(await r.undo!(), RecordChange.done);
        },
      ),
      (
        'money, from the search',
        _money,
        () async {
          await delete((await find(_word)).single);
          return null;
        },
      ),
      (
        'study, from the search',
        _study,
        () async {
          await delete((await find(_word)).single);
          return undoDelete;
        },
      ),
      (
        'study, with its course',
        _study,
        () async {
          await delete('table:courses:${await only(h.db.courses)}');
          return null;
        },
      ),
      (
        'health, from the search',
        _water,
        () async {
          await delete((await find(_word)).single);
          return null;
        },
      ),
    ]) {
      test('$way; an undo, where one is offered, brings them back', () async {
        await send([action], text: await readPhoto());
        expect(await places(), hasLength(1));
        final undo = await run();
        expect(await places(), isEmpty);
        expect(await find(_word), isEmpty);
        if (undo == null) return;
        await undo();
        expect(await places(), hasLength(1));
      });
    }

    // The two tables a photo's words are written into. A new writer that only
    // marks their rows deleted has to empty the words with the same write; a
    // mapper copies a whole record and marks none.
    test('no writer marks such a row deleted and leaves its words', () {
      final literal = RegExp(
        r'(?:FinanceTransactions|StudyDailyLogs)Companion(?:\.\w+)?\(',
      );
      final marks = <String>[], leaving = <String>[];
      for (final f
          in Directory('lib')
              .listSync(recursive: true)
              .whereType<File>()
              .where(
                (f) =>
                    f.path.endsWith('.dart') &&
                    !f.path.endsWith('.g.dart') &&
                    !f.path.contains('/mappers/'),
              )) {
        final text = f.readAsStringSync();
        for (final m in literal.allMatches(text)) {
          var depth = 1, end = m.end;
          while (depth > 0 && end < text.length) {
            depth += switch (text[end++]) {
              '(' => 1,
              ')' => -1,
              _ => 0,
            };
          }
          final row = text.substring(m.end, end);
          if (!row.contains('deletedAt:')) continue;
          final file = f.path.split('/').last;
          marks.add(file);
          if (!row.contains('note: const Value(')) leaving.add(file);
        }
      }
      expect(
        marks,
        containsAll([
          'finance_saved_movement_store.dart',
          'finance_story_expense_store.dart',
          'finance_write_repository_impl.dart',
          'study_story_writes.dart',
        ]),
      );
      expect(leaving, isEmpty);
    });
  });

  test('an alignment only: no entry of its own, so nothing is kept', () async {
    expect(await send([_alignment], text: await readPhoto()), (1, false));
    expect(await places(), isEmpty);
    expect(await find(_word), isEmpty);
  });

  test('a text without a number changes no sum of the day', () async {
    await send([_calories], text: await readPhoto());
    final entry = container.read(healthEntriesProvider(day)).single;
    expect(entry.value, 0);
    expect(entry.trackerType, isNot(TrackerTypes.dietKcal));
    // The day's own total stands and stays when the text goes.
    await delete('health:${entry.id}');
    expect(
      (await h.db.select(h.db.healthDailyLogs).get()).single.caloriesConsumed,
      640,
    );
  });

  test('one area off: its text is never found', () async {
    await send([_study], text: await readPhoto());
    expect(await find(_word), hasLength(1));
    await container
        .read(memoryCategoryPreferencesProvider.notifier)
        .setEnabled('health', false);
    final mask = SearchSensitive.all & ~SearchSensitive.health;
    expect(await find(_word, mask: mask), isEmpty);
    expectNoWord();
  });

  group('the course', () {
    Future<String> sessionRef() async =>
        'table:study_daily_logs:'
        '${(await h.db.select(h.db.studyDailyLogs).get()).first.id}';
    Future<bool> courseStands() async => (await h.db.select(h.db.courses).get())
        .any((c) => c.name == 'Hat' && c.deletedAt == null);

    test('made by the entry goes with it; undo brings both and the text '
        'back', () async {
      await send([_study], text: await readPhoto());
      expect(await courseStands(), isTrue);
      expect(await delete(await sessionRef()), FoundDeleteResult.deleted);
      expect(await courseStands(), isFalse);
      expect(await find('hat'), isEmpty);
      await undoDelete();
      expect(await courseStands(), isTrue);
      expect(await find(_word), [await sessionRef()]);
    });

    test('of the same name the person made stays', () async {
      await container
          .read(coursesRepositoryProvider)
          .upsertCourse(name: 'Hat', type: 'course', startDate: _dayKey);
      await send([_study], text: await readPhoto());
      expect(await delete(await sessionRef()), FoundDeleteResult.deleted);
      expect(await courseStands(), isTrue);
      await undoDelete();
      expect(await find(_word), hasLength(1));
    });

    test('stays while another session stands on it', () async {
      await send([_study], text: await readPhoto());
      final first = await sessionRef();
      expect(
        await container
            .read(studyLogServiceProvider)
            .logStudy(minutes: 10, courseName: 'Hat', date: day),
        isTrue,
      );
      expect(await delete(first), FoundDeleteResult.deleted);
      expect(await courseStands(), isTrue);
    });

    Future<String> second() async {
      final first = await sessionRef();
      expect(
        await container
            .read(studyLogServiceProvider)
            .logStudy(minutes: 10, courseName: 'Hat', date: day),
        isTrue,
      );
      expect(await delete(first), FoundDeleteResult.deleted);
      expect(await courseStands(), isTrue);
      final last = (await h.db.select(h.db.studyDailyLogs).get()).singleWhere(
        (l) => l.deletedAt == null,
      );
      return 'table:study_daily_logs:${last.id}';
    }

    test('goes with its last session, also when the one it was made with was '
        'deleted before; undo brings both back', () async {
      await send([_study], text: await readPhoto());
      expect(await delete(await second()), FoundDeleteResult.deleted);
      expect(await courseStands(), isFalse);
      await undoDelete();
      expect(await courseStands(), isTrue);
      expect(await places(), isEmpty, reason: 'the first one stays deleted');
    });

    test('the person made or changed stays without a session', () async {
      final courses = container.read(coursesRepositoryProvider);
      await courses.upsertCourse(
        name: 'Hat',
        type: 'course',
        startDate: _dayKey,
      );
      await send([_study], text: await readPhoto());
      expect(await delete(await second()), FoundDeleteResult.deleted);
      expect(await courseStands(), isTrue);
    });

    test('changed by the person after its first session went: stays', () async {
      await send([_study], text: await readPhoto());
      final last = await second();
      final course = (await h.db.select(h.db.courses).get()).single;
      await container
          .read(coursesRepositoryProvider)
          .upsertCourse(
            id: course.id,
            name: 'Hat',
            type: 'course',
            startDate: _dayKey,
          );
      // Times are kept to the second; the person is slower than this test.
      await h.db.customStatement(
        'UPDATE courses SET updated_at = updated_at + 5',
      );
      expect(await delete(last), FoundDeleteResult.deleted);
      expect(await courseStands(), isTrue);
    });

    test('a week plan holds it; one set back to nothing does not', () async {
      for (final (minutes, stays) in [(60, true), (0, false)]) {
        await send([_study], text: await readPhoto());
        final log = (await h.db.select(h.db.studyDailyLogs).get()).singleWhere(
          (l) => l.deletedAt == null,
        );
        final plans = StudyPlanService(h.db);
        await plans.saveWeeklyPlan({log.courseId: 60});
        await plans.saveWeeklyPlan({log.courseId: minutes});
        expect(
          await delete('table:study_daily_logs:${log.id}'),
          FoundDeleteResult.deleted,
        );
        expect(await courseStands(), stays);
        if (stays) {
          await delete('table:courses:${log.courseId}');
          expect(await courseStands(), isFalse);
        }
      }
    });

    test('deleted by the person: the words of its sessions go too', () async {
      await send([_study], text: await readPhoto());
      expect(await places(), hasLength(1));
      final course = (await h.db.select(h.db.courses).get()).single;
      expect(
        await delete('table:courses:${course.id}'),
        FoundDeleteResult.deleted,
      );
      expect(await places(), isEmpty);
      expect(
        (await h.db.select(h.db.studyDailyLogs).get()).single.minutesStudied,
        40,
      );
    });

    test('the undo is another account\'s no more', () async {
      await send([_study], text: await readPhoto());
      expect(await delete(await sessionRef()), FoundDeleteResult.deleted);
      final deletes = container.read(foundRecordDeleteProvider);
      expect(deletes.undoable(deleted), isTrue);
      final a = owner();
      ScopeService.setCurrentUserId('user-b');
      expect(await deletes.undo(deleted, owner: a), isFalse);
      expect(await deletes.undo(deleted, owner: owner()), isFalse);
      expect(await courseStands(), isFalse);
    });

    test('deleted after its session: the session does not come back '
        'under it', () async {
      await container
          .read(coursesRepositoryProvider)
          .upsertCourse(name: 'Hat', type: 'course', startDate: _dayKey);
      await send([_study], text: await readPhoto());
      expect(await delete(await sessionRef()), FoundDeleteResult.deleted);
      final session = deleted;
      final course = (await h.db.select(h.db.courses).get()).single;
      expect(
        await delete('table:courses:${course.id}'),
        FoundDeleteResult.deleted,
      );
      deleted = session;
      await undoDelete(back: false);
      expect(await places(), isEmpty);
      expect(await find(_word), isEmpty);
    });

    test('stays after the person changed it', () async {
      await send([_study], text: await readPhoto());
      final course = (await h.db.select(h.db.courses).get()).single;
      // The database keeps whole seconds.
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      await container
          .read(coursesRepositoryProvider)
          .upsertCourse(
            id: course.id,
            name: 'Hat',
            type: 'online',
            startDate: _dayKey,
          );
      expect(await delete(await sessionRef()), FoundDeleteResult.deleted);
      expect(await courseStands(), isTrue);
    });
  });

  test('another account on the phone never finds it; its owner still '
      'does', () async {
    for (final a in [_water, _money, _study]) {
      await send([a], text: await readPhoto());
    }
    expect(await find(_word), hasLength(3));
    ScopeService.setCurrentUserId('user-b');
    expect(await find(_word), isEmpty);
    expectNoWord();
    ScopeService.setCurrentUserId('user-a');
    expect(await find(_word), hasLength(3));
  });

  test('it is in the person\'s own export, not in another\'s', () async {
    for (final a in [_water, _money, _study]) {
      await send([a], text: await readPhoto());
    }
    Future<Set<String>> filesWithIt() async {
      final zip = ZipDecoder().decodeBytes(
        await FullExportService(
          databases: {'app_database': h.db},
          appVersion: 'test',
          financeScope: FinanceExportOwnerScope.capture,
        ).buildZip(),
      );
      return {
        for (final f in zip.files)
          if (f.isFile &&
              utf8
                  .decode(f.content as List<int>, allowMalformed: true)
                  .contains('Işıkgöl'))
            f.name,
      };
    }

    expect(
      await filesWithIt(),
      containsAll([
        'db/finance_transactions.json',
        'db/study_daily_logs.json',
        contains('health_daily_entries'),
      ]),
    );
    ScopeService.setCurrentUserId('user-b');
    expect(await filesWithIt(), isEmpty);
  });

  test('the account\'s own data cleared: no word is left in the health '
      'entries', () async {
    await send([_water], text: await readPhoto());
    expect(await places(), hasLength(1));
    await HiveService.clearScopeData('user-a');
    expect(await places(), isEmpty);
    expect(await find(_word), isEmpty);
  });

  test('the account deleted: its words, and what an undo would bring back, '
      'are gone; another account keeps its own', () async {
    for (final user in ['user-a', 'user-b']) {
      ScopeService.setCurrentUserId(user);
      for (final a in [_water, _money, _study]) {
        await send([a], text: await readPhoto());
      }
    }
    expect(await places(), hasLength(6));
    // The two steps of the account deletion that take the records.
    await HiveService.clearScopeData('user-a');
    final service = Provider(AccountDeletionService.new);
    await container.read(service).purgeOwnerRecordsForTest('acct:user-a');
    expect(await places(), hasLength(3));
    final owners = {
      for (final r in await h.db.select(h.db.writeJournals).get()) r.ownerRef,
    };
    expect(owners, isNot(contains('acct:user-a')));
    expect(owners, contains('acct:user-b'));
    expect(await find(_word), hasLength(3), reason: 'user-b');
  });

  test('another database file restored: the index says what that file '
      'holds, both ways', () async {
    // One backup before the text, one with it.
    await h.db.customStatement("VACUUM INTO '${h.fixture.path}/before.db'");
    await send([_study], text: await readPhoto());
    await h.db.customStatement("VACUUM INTO '${h.fixture.path}/with.db'");
    expect(await find(_word), hasLength(1));

    Future<void> restore(String name) async {
      await PrivateDataResources.closeAll();
      container.dispose();
      await h.db.close();
      h.db = AppDatabase.forTesting(
        NativeDatabase(File('${h.fixture.path}/$name')),
      );
      await start();
      PrivateDataResources.invalidateAll();
      await PrivateDataResources.reopenAll();
    }

    await restore('before.db');
    expect(await find(_word), isEmpty);
    expectNoWord();
    await restore('with.db');
    expect(await find(_word), hasLength(1));
  });

  test('the reading of a photo imports no store: whoever wants to keep the '
      'photo or its text there answers for its deletion in the search', () {
    final stores = RegExp(
      r'''^import '(?:package:(?:hive|drift|sqlite3|shared_preferences|path_provider|supabase)|package:lifeos/(?:data/|core/database|core/search|core/sync|core/storage/(?!app_temp_files|backup_lifecycle)))|writeAs|\.copy\(|\.rename\(''',
      multiLine: true,
    );
    for (final f in Directory(
      'lib/features/image_text',
    ).listSync(recursive: true).whereType<File>()) {
      expect(
        stores.firstMatch(f.readAsStringSync())?.group(0),
        isNull,
        reason: f.path,
      );
    }
  });
}
