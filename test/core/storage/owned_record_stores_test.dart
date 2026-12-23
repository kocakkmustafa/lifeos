// L2-018: habits, plans, life centre, study, insight and feedback records
// keep their owner.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/education_providers.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/insights/smart_question.dart';
import 'package:lifeos/domain/models/education/daily_task_progress.dart';
import 'package:lifeos/domain/models/education/education_task_item.dart';
import 'package:lifeos/features/brain/data/hidden_insights_store.dart';
import 'package:lifeos/features/brain/presentation/ai_report_sheet.dart';
import 'package:lifeos/features/education/data/repositories/daily_task_progress_repository.dart';
import 'package:lifeos/features/education/domain/entities/education_plan.dart';
import 'package:lifeos/features/education/domain/entities/education_settings.dart';
import 'package:lifeos/features/education/domain/entities/education_task_entity.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/entities/routine_template.dart';
import 'package:lifeos/features/education/domain/providers/education_today_providers.dart';
import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/life/data/repositories/quarterly_plan_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/features/life/providers/quarterly_plan_provider.dart';
import 'package:lifeos/features/lifecenter/data/models/lifecenter_models.dart';
import 'package:lifeos/features/lifecenter/data/repositories/lifecenter_repository.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/models/daily_models.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/weekly/weekly_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';

final _day = DateTime(2026, 12, 5);

/// Numbers stand for a person in records without a text of their own.
int _n(String id) => 10 + id.codeUnitAt(0) - 'a'.codeUnitAt(0);
String _id(int n) => String.fromCharCode(n - 10 + 'a'.codeUnitAt(0));

/// How the app writes and reads one kind of record.
class _Kind {
  const _Kind(this.box, this.write, this.read, {this.remove});
  final String box;
  final Future<void> Function(String id) write;
  final Future<List<String>> Function() read;
  final Future<void> Function(String id)? remove;
}

DailySummary _summary(int minutes) => DailySummary(
  health: const DailyHealthData(
    fitnessProgramName: '',
    fitnessProgress: 0,
    isFitnessCompleted: false,
    caloriesConsumed: TrackedValue(),
    caloriesGoal: 0,
    waterIntakeMl: TrackedValue(),
    nextMeal: '',
    dietProgress: 0,
    sleepDuration: TrackedValue(),
    sleepEfficiency: TrackedValue(),
    sleepTargetMet: false,
    stress: ComputedStress(score: 0, label: '', breakdown: []),
    meds: [],
  ),
  education: DailyEducationData(
    focusedMinutes: minutes.toDouble(),
    goalMinutes: 60,
    activeTasks: const [],
    completedTasks: const [],
  ),
  finance: const DailyFinanceData(
    todayNetChange: 0,
    todayIncome: 0,
    todayExpense: 0,
    todaySavings: 0,
    intradayTrend: [],
  ),
  life: const DailyLifeData(alignmentScore: 0, aiComment: ''),
  date: _day,
);

String _scoped(String id) => '${ScopeService.currentScope()}::$id';

final _kinds = <String, _Kind>{
  'habit': _Kind(
    'life_habits',
    (id) => HabitRepository().addHabit(Habit(id: id, name: 'text-$id')),
    () async => [for (final h in await HabitRepository().getHabits()) h.id],
    remove: (id) => HabitRepository().deleteHabit(id),
  ),
  'habit log': _Kind(
    'life_habit_logs',
    (id) => HabitRepository().toggleHabit(id, _day),
    () async {
      final repo = HabitRepository();
      await repo.ensureBoxOpen();
      return [for (final l in repo.getLogsForDate(_day)) l.habitId];
    },
    remove: (id) => HabitRepository().toggleHabit(id, _day),
  ),
  'quarterly plan': _Kind(
    'quarterly_plans',
    (id) => QuarterlyPlanRepository().savePlan(
      QuarterlyPlan(
        id: id,
        title: 'text-$id',
        startDate: _day,
        endDate: DateTime(2027, 3),
      ),
    ),
    () async => [
      for (final p in await QuarterlyPlanRepository().getAllPlans()) p.id,
    ],
    remove: (id) => QuarterlyPlanRepository().deletePlan(id),
  ),
  'life centre entry': _Kind(
    'lifecenter_entries',
    (id) => LifeCenterRepository().addEntry(
      LifeCenterEntry(id: id, date: _day, text: 'text-$id'),
    ),
    () async {
      final repo = LifeCenterRepository();
      await repo.ensureBoxOpen();
      return [for (final e in repo.listEntriesByDate(_day)) e.id];
    },
    remove: (id) => LifeCenterRepository().deleteEntry(id),
  ),
  'alignment snapshot': _Kind(
    'lifecenter_alignment_snapshots',
    (id) => LifeCenterRepository().saveSnapshot(
      DailyAlignmentSnapshot(date: _day, score: _n(id)),
    ),
    () async {
      final repo = LifeCenterRepository();
      await repo.ensureBoxOpen();
      final score = repo.getSnapshot(_day)?.score;
      return [if (score != null) _id(score.toInt())];
    },
  ),
  'study task': _Kind(
    'education_tasks',
    (id) => EducationTaskRepository(
      const SystemClock(),
    ).addTask(EducationTaskItem(id: id, title: 'text-$id', createdAt: _day)),
    () async {
      final repo = EducationTaskRepository(const SystemClock());
      await repo.ensureBoxOpen();
      return [for (final t in repo.listAllTasks()) t.id];
    },
    remove: (id) => EducationTaskRepository(const SystemClock()).deleteTask(id),
  ),
  'study progress': _Kind(
    'education_daily_progress',
    (id) => DailyTaskProgressRepository().addProgress(
      DailyTaskProgress(
        id: id,
        taskId: 'text-$id',
        date: _day,
        updatedAt: _day,
      ),
    ),
    () async {
      final repo = DailyTaskProgressRepository();
      await repo.ensureBoxOpen();
      return [for (final e in repo.listByDate(_day)) e.id];
    },
    remove: (id) => DailyTaskProgressRepository().deleteProgress(id),
  ),
  'study completion': _Kind(
    'education_daily_completion',
    (id) =>
        DailyTaskProgressRepository().markNotified(DateTime(2026, 12, _n(id))),
    () async {
      final repo = DailyTaskProgressRepository();
      await repo.ensureBoxOpen();
      return [
        for (var d = 1; d < 40; d++)
          if (repo.wasNotifiedToday(DateTime(2026, 12, d))) _id(d),
      ];
    },
  ),
  'study day plan': _Kind(
    'education_plans',
    (id) => EducationPlanRepository().save(EducationPlan(id: id, date: _day)),
    () async {
      final repo = EducationPlanRepository();
      await repo.ensureBoxOpen();
      expect(repo.getByDate(_day)?.id, repo.listAll().firstOrNull?.id);
      return [for (final p in repo.listAll()) p.id];
    },
    remove: (_) => EducationPlanRepository().deleteByDate(_day),
  ),
  'study routine': _Kind(
    'education_routine_templates',
    (id) async {
      await RoutineTemplateRepository().save(
        WeeklyRoutineTemplate(id: id, name: 'text-$id'),
      );
      await RoutineTemplateRepository().setActiveTemplateId(id);
    },
    () async {
      final repo = RoutineTemplateRepository();
      await repo.ensureBoxOpen();
      expect(repo.getActiveTemplate()?.id, repo.listAll().firstOrNull?.id);
      return [for (final t in repo.listAll()) t.id];
    },
    remove: (id) => RoutineTemplateRepository().delete(id),
  ),
  'study settings': _Kind(
    'education_settings',
    (id) => EducationSettingsRepository().save(
      EducationSettings(typicalSessionMinutes: _n(id)),
    ),
    () async {
      final n =
          (await EducationSettingsRepository().get()).typicalSessionMinutes;
      return [if (n != null) _id(n)];
    },
  ),
  'study assignment': _Kind(
    'education_task_entities',
    (id) => EducationTaskEntityRepository().add(
      EducationTaskEntity(id: id, title: 'text-$id', createdAt: _day),
    ),
    () async {
      final repo = EducationTaskEntityRepository();
      await repo.ensureBoxOpen();
      return [for (final t in repo.listAll()) t.id];
    },
    remove: (id) => EducationTaskEntityRepository().delete(id),
  ),
  'study tracker': _Kind(
    'education_trackers',
    (id) => EducationTrackerRepository().add(
      EducationTracker(
        id: id,
        title: 'text-$id',
        type: EducationTrackerType.reading,
        goal: const TrackerGoal(),
        metadata: TrackerMetadata(startDate: _day),
      ),
    ),
    () async {
      final repo = EducationTrackerRepository();
      await repo.ensureBoxOpen();
      return [for (final t in repo.listAll()) t.id];
    },
    remove: (id) => EducationTrackerRepository().delete(id),
  ),
  // The app only reads this box; records come from earlier installs.
  'day summary': _Kind(
    'daily_summaries',
    (id) => HiveService.dailySummariesBox.put(
      _scoped('2026-12-05'),
      _summary(_n(id)),
    ),
    () async => [
      for (final l in EducationLogRepository().listByDateRange(_day, _day))
        _id(l.minutesStudied),
    ],
  ),
  'hidden insight': _Kind(
    'brain_hidden_insights',
    persistHiddenInsightKey,
    () async => (await loadHiddenInsightKeys()).toList(),
  ),
  'asked question': _Kind(
    'brain_hidden_insights',
    (id) => persistSmartQuestionAsked(
      ScopeService.currentScope(),
      AskedQuestion(id, SmartQuestionKind.gap, _day),
    ),
    () async => [
      for (final q in await loadSmartQuestionAsked(ScopeService.currentScope()))
        q.metricKey,
    ],
  ),
  // No screen reads it: the export is where a person sees it.
  'answer report': _Kind(
    'ai_feedback',
    (id) => saveAiFeedback(reason: id),
    () async => [
      for (final k in Hive.box<dynamic>('ai_feedback').keys)
        if ('$k'.startsWith(_scoped('')))
          (Hive.box<dynamic>('ai_feedback').get(k) as Map)['reason'] as String,
    ],
  ),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = List<int>.generate(32, (i) => (i * 7 + 5) % 256);
  late Directory dir;

  setUpAll(() {
    void register<T>(TypeAdapter<T> adapter) {
      if (!Hive.isAdapterRegistered(adapter.typeId)) {
        Hive.registerAdapter<T>(adapter);
      }
    }

    register(DailySummaryAdapter());
    register(DailyHealthDataAdapter());
    register(DailyEducationDataAdapter());
    register(DailyFinanceDataAdapter());
    register(DailyLifeDataAdapter());
    register(TrackedValueAdapter());
    register(ComputedStressAdapter());
  });

  Future<void> boot() =>
      HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_l2_018_b_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    ScopeService.setCurrentUserId(null);
    await boot();
    await HiveService.writeAppMeta({});
    await EncryptedBoxOpener.open<dynamic>('ai_feedback');
    await EncryptedBoxOpener.open<dynamic>('brain_hidden_insights');
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  Box<dynamic> raw(String name) => switch (name) {
    'daily_summaries' => HiveService.dailySummariesBox,
    'ai_feedback' || 'brain_hidden_insights' => Hive.box<dynamic>(name),
    _ => Hive.box<Map>(name),
  };

  /// What the app does on an account change (`LifeOSApp`).
  Future<void> use(String? user) async {
    ScopeService.setCurrentUserId(user);
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
  }

  Future<void> restart(String? user) async {
    await boot();
    await EncryptedBoxOpener.open<dynamic>('ai_feedback');
    await EncryptedBoxOpener.open<dynamic>('brain_hidden_insights');
    await use(user);
  }

  /// Writes [id] with the key layout of earlier installs.
  Future<void> writeBare(_Kind kind, String id) async {
    final scope = ScopeService.currentScope();
    ScopeService.setCurrentUserId('writer');
    await kind.write(id);
    ScopeService.setCurrentUserId(scope == 'guest' ? null : scope);
    final box = raw(kind.box);
    var n = 0;
    for (final k
        in box.keys.where((k) => '$k'.startsWith('writer::')).toList()) {
      final v = box.get(k);
      final bare = '$k'.substring('writer::'.length);
      await box.delete(k);
      await box.put(kind.box == 'ai_feedback' ? n++ : bare, v);
    }
  }

  for (final MapEntry(key: name, value: kind) in _kinds.entries) {
    group(name, () {
      test('each account and the guest see their own records', () async {
        await use('acct-a');
        await kind.write('a');
        await use(null);
        expect(await kind.read(), isEmpty);
        await kind.write('g');
        await use('acct-b');
        expect(await kind.read(), isEmpty);
        await kind.write('b');
        expect(await kind.read(), ['b']);
        await use('acct-a');
        expect(await kind.read(), ['a']);
        await restart(null);
        expect(await kind.read(), ['g']);
      });

      test('bare records move to the first account, once', () async {
        await writeBare(kind, 'x');
        final before = raw(kind.box).length;
        if (name != 'answer report') expect(await kind.read(), ['x']);
        await use('acct-a');
        expect(await kind.read(), ['x']);
        expect(raw(kind.box).length, before);
        expect(
          raw(kind.box).keys.every((k) => '$k'.startsWith('acct-a::')),
          isTrue,
        );
        await restart('acct-b');
        expect(await kind.read(), isEmpty);
        await use(null);
        expect(await kind.read(), isEmpty);
        await restart('acct-a');
        expect(await kind.read(), ['x']);
      });

      test('bare records go to the known owner', () async {
        await use('acct-a');
        await writeBare(kind, 'x');
        ScopeService.setCurrentUserId('acct-b');
        expect(await kind.read(), isEmpty, reason: 'before the move');
        await restart('acct-b');
        expect(await kind.read(), isEmpty);
        await use('acct-a');
        expect(await kind.read(), ['x']);
      });

      test('guest records follow the first account once', () async {
        await kind.write('g');
        await use('acct-a');
        expect(await kind.read(), ['g']);
        await use(null);
        expect(await kind.read(), isEmpty);
        await kind.write('l');
        await restart('acct-a');
        expect(await kind.read(), ['g']);
      });

      test('account deletion takes only its records', () async {
        for (final (user, id) in [
          ('acct-a', 'a'),
          ('acct-b', 'b'),
          (null, 'g'),
        ]) {
          await use(user);
          await kind.write(id);
        }
        expect(await HiveService.clearScopeData('acct-b'), greaterThan(0));
        expect(
          raw(kind.box).keys.where((k) => '$k'.contains('acct-b')),
          isEmpty,
        );
        expect(await kind.read(), ['g']);
        await use('acct-a');
        expect(await kind.read(), ['a']);
        await writeBare(kind, 'x');
        await HiveService.clearScopeData('acct-a');
        expect(
          raw(kind.box).keys.where((k) => !'$k'.startsWith('guest::')),
          isEmpty,
        );
      });

      if (kind.remove != null) {
        test('a removed record stays away, those of others stay', () async {
          await use('acct-a');
          await kind.write('s');
          await use('acct-b');
          await kind.write('s');
          await kind.remove!('s');
          expect(await kind.read(), isEmpty);
          await use('acct-a');
          expect(await kind.read(), ['s']);
        });

        test('a removed bare record stays away', () async {
          await writeBare(kind, 'x');
          await kind.remove!('x');
          expect(await kind.read(), isEmpty);
          await use('acct-a');
          expect(await kind.read(), isEmpty);
        });
      }
    });
  }

  group('export', () {
    Future<Map<String, List<dynamic>>> exported() async {
      final zip = ZipDecoder().decodeBytes(
        await FullExportService(
          databases: const {},
          appVersion: '9.9.9',
        ).buildZip(),
      );
      return {
        for (final box in {for (final k in _kinds.values) k.box})
          box:
              jsonDecode(
                    utf8.decode(
                      zip.findFile('boxes/$box.json')!.content as List<int>,
                    ),
                  )
                  as List,
      };
    }

    test('holds the records of the current account only', () async {
      const users = [('acct-a', 'a'), ('acct-b', 'b'), (null, 'g')];
      for (final (user, id) in users) {
        await use(user);
        for (final kind in _kinds.values) {
          await kind.write(id);
        }
      }
      for (final (user, _) in users) {
        await use(user);
        for (final MapEntry(key: box, value: rows)
            in (await exported()).entries) {
          final keys = [for (final r in rows) '${(r as Map)['key']}'];
          expect(keys, isNotEmpty, reason: box);
          expect(
            keys.where((k) => !k.startsWith('${user ?? 'guest'}::')),
            isEmpty,
            reason: '$box of $user',
          );
        }
      }
    });

    test('holds bare records only for their owner', () async {
      await use('acct-a');
      for (final kind in _kinds.values) {
        await writeBare(kind, 'x');
      }
      for (final rows in (await exported()).values) {
        expect(rows, isNotEmpty);
      }
      ScopeService.setCurrentUserId('acct-b');
      expect((await exported()).values.expand((r) => r), isEmpty);
    });
  });

  group('two versions of one record', () {
    test('the own one is shown, the bare one is kept aside', () async {
      final kind = _kinds['study settings']!;
      await use('acct-a');
      await writeBare(kind, 'x');
      await raw(
        kind.box,
      ).put('acct-a::settings', {'typicalSessionMinutes': _n('o')});
      await restart('acct-a');
      expect(await kind.read(), ['o']);
      expect(raw(kind.box).keys, hasLength(2));
      expect(raw(kind.box).keys, contains('acct-a::settings::aside'));
      await HiveService.clearScopeData('acct-a');
      expect(raw(kind.box).keys, isEmpty);
    });

    test('a stopped move of a day summary goes on without a copy', () async {
      await use('acct-a');
      final box = HiveService.dailySummariesBox;
      await box.put('2026-12-05', _summary(30));
      await box.put('acct-a::2026-12-05', _summary(30));
      await restart('acct-a');
      expect(HiveService.dailySummariesBox.keys, ['acct-a::2026-12-05']);
    });

    test('a stopped guest move of a day summary leaves no copy', () async {
      await HiveService.writeAppMeta({
        'guestDataClaim': {'owner': 'acct-a', 'dailySummaries': 'moving'},
      });
      final box = HiveService.dailySummariesBox;
      await box.put('guest::2026-12-05', _summary(30));
      await box.put('acct-a::2026-12-05', _summary(30));
      await restart('acct-a');
      expect(HiveService.dailySummariesBox.keys, ['acct-a::2026-12-05']);
    });

    test('a record changed during its move keeps the newer version', () async {
      final box = await EncryptedBoxOpener.open<Map>('life_habits');
      await box.put('h', {'name': 'old'});
      final move = ScopeKeyMove.moveKey(box, 'h', 'acct-a::h');
      await box.put('h', {'name': 'new'});
      expect(await move, isFalse);
      expect(box.toMap(), {
        'h': {'name': 'new'},
      });
    });
  });

  test('question marks of earlier installs go to the account they name, '
      'not to the first one', () async {
    await use('acct-a');
    final box = raw('brain_hidden_insights');
    final at = _day.toUtc().toIso8601String();
    await box.put('smartq|acct-a|gap|sleep', at);
    await box.put('smartq|acct-b|gap|mood', at);
    Future<List<String>> asked(String scope) async => [
      for (final q in await loadSmartQuestionAsked(scope)) q.metricKey,
    ];
    expect(await asked('acct-a'), ['sleep'], reason: 'before the move');
    expect(await asked('acct-b'), ['mood'], reason: 'before the move');
    expect(await loadHiddenInsightKeys(), isEmpty);
    await HiveService.clearScopeData('acct-b');
    expect(await asked('acct-b'), isEmpty);
    expect(await asked('acct-a'), ['sleep']);
    await box.put('smartq|acct-b|gap|mood', at);
    await restart('acct-a');
    expect(raw('brain_hidden_insights').keys.toSet(), {
      'acct-a::smartq|gap|sleep',
      'acct-b::smartq|gap|mood',
    });
    expect(await asked('acct-b'), ['mood']);
  });

  test('study days counted for the streak are those of the account', () async {
    final today = DateTime.now().toIso8601String().split('T').first;
    await use('acct-a');
    await raw('education_daily_progress').put('acct-a::1', {'dateKey': today});
    expect(HiveService.readRecentEducationEntries(7), hasLength(1));
    await use('acct-b');
    expect(HiveService.readRecentEducationEntries(7), isEmpty);
  });

  group('screens', () {
    test('habits and plans follow the account', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      c.listen(habitProvider, (_, _) {});
      c.listen(quarterlyPlanProvider, (_, _) {});
      Future<List<String>> shown() async {
        await pumpEventQueue(times: 50);
        return [
          for (final h in c.read(habitProvider).habits) h.id,
          for (final p in c.read(quarterlyPlanProvider).allPlans) p.id,
        ];
      }

      await use('acct-a');
      await _kinds['habit']!.write('a');
      await _kinds['quarterly plan']!.write('a');
      await c.read(habitProvider.notifier).refresh();
      await c.read(quarterlyPlanProvider.notifier).refresh();
      expect(await shown(), ['a', 'a']);
      await use('acct-b');
      expect(await shown(), isEmpty);
      await use('acct-a');
      expect(await shown(), ['a', 'a']);
    });

    test('a change begun before the account changed never reaches the '
        'next one', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await use('acct-a');
      await _kinds['quarterly plan']!.write('s');
      final change = c
          .read(quarterlyPlanProvider.notifier)
          .updateVision('s', 'vision');
      ScopeService.setCurrentUserId('acct-b');
      await expectLater(change, throwsA(isA<BackupOperationCancelled>()));
      expect(await QuarterlyPlanRepository().getAllPlans(), isEmpty);
      ScopeService.setCurrentUserId('acct-a');
      expect(
        (await QuarterlyPlanRepository().getPlanById('s'))?.title,
        'text-s',
      );
    });

    test('the day score is saved for the account of its records', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final snapshots = raw('lifecenter_alignment_snapshots');
      Future<List<String>> saved() async {
        await pumpEventQueue(times: 50);
        return [for (final k in snapshots.keys) '$k'.split('::').first];
      }

      await use('acct-a');
      await DailyEntryRepository().ensureBoxOpen();
      c.listen(alignmentScoreProvider(_day), (_, _) {});
      await c
          .read(healthEntriesProvider(_day).notifier)
          .addEntry(
            DailyEntry(
              date: _day,
              trackerType: TrackerTypes.hydrationMl,
              value: 900,
            ),
          );
      expect(await saved(), ['acct-a']);
      await use('acct-b');
      expect(await saved(), ['acct-a']);
      expect(c.read(alignmentScoreProvider(_day)).score, isNull);
    });

    test('the weekly insights are read again for the next account', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      c.listen(weeklyInsightsSourceProvider, (_, _) {});
      await use('acct-a');
      await HiveService.writeWeeklyInsight({'startDate': '2026-11-30'});
      c.invalidate(weeklyInsightsSourceProvider);
      expect(await c.read(weeklyInsightsSourceProvider.future), hasLength(1));
      await use('acct-b');
      expect(await c.read(weeklyInsightsSourceProvider.future), isEmpty);
    });

    testWidgets('a report belongs to the account its sheet was opened in', (
      tester,
    ) async {
      ScopeService.setCurrentUserId('acct-a');
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showAiReportSheet(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(tester.element(find.byType(TextField)))!;
      await tester.tap(find.text(l10n.aiReportReasonOther));
      await tester.pump();
      ScopeService.setCurrentUserId('acct-b');
      await tester.runAsync(() async {
        await tester.tap(find.text(l10n.aiReportSubmit));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
      expect(
        [for (final k in raw('ai_feedback').keys) '$k'.split('::').first],
        ['acct-a'],
      );
    });

    test('every repository belongs to the account it was made for', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final providers = [
        habitRepositoryProvider,
        quarterlyPlanRepositoryProvider,
        lifeCenterRepoProvider,
        educationTaskRepoProvider,
        dailyTaskProgressRepoProvider,
        educationTrackerRepositoryProvider,
        educationTaskRepositoryProvider,
        educationTaskEntityRepositoryProvider,
        educationPlanRepositoryProvider,
        routineTemplateRepositoryProvider,
        educationSettingsRepositoryProvider,
        educationLogRepositoryProvider,
      ];
      await use('acct-a');
      final before = [for (final p in providers) c.read(p)];
      await use('acct-b');
      for (final (i, p) in providers.indexed) {
        expect(identical(c.read(p), before[i]), isFalse, reason: '$p');
      }
    });
  });
}
