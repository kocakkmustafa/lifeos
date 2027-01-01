// The 1.6.1 side of the update trial (L2-018, L2-051). Not run by
// `flutter test`: integration_test/android_update_trial.py copies this file
// and its helper into the source of 1.6.1 and builds that app with it.
// It writes through the repositories the screens of 1.6.1 write through.
// Phases: `guest`, `a`, `b` write records as that person; `last` signs the
// first account in again and keeps a copy of the old store for the new app.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';

import 'helpers/app_update.dart';

void main() => updateTrial((trial, phase) async {
  if (phase != 'last') {
    await trial.become(phase);
    await _write(trial, phase);
    return;
  }
  await trial.become('a');
  final old = await trial.dump();
  await trial
      .file('trial_old_store')
      .writeAsString(
        jsonEncode({'rows': old.rows, 'boxes': old.boxes}),
        flush: true,
      );
});

/// One record of each kind, its words naming who wrote it.
Future<void> _write(UpdateTrial trial, String who) async {
  final app = trial.container;
  String words(String kind) => '$marker $who $kind';
  // Three amounts nobody else has.
  final n = {'guest': 1, 'a': 2, 'b': 3}[who]!;
  final today = DateTime.now();
  final day = DateTime(today.year, today.month, today.day);

  final money = app.read(financePlanningRepoProvider);
  await money.upsertBudget(category: words('budget'), monthlyLimit: 100.0 + n);
  await money.upsertGoal(
    name: words('saving goal'),
    targetAmount: 1000.0 + n,
    currentAmount: 10.5 * n,
  );
  await money.upsertSubscription(title: words('payment'), amount: 9.99 + n);
  await money.upsertAsset(
    assetName: words('holding'),
    assetType: 'cash',
    quantity: 1,
    avgPrice: 200.0 + n,
  );
  await app
      .read(financeEntryServiceProvider)
      .record(type: 'expense', amount: 30.25 + n, note: words('expense'));

  final things = app.read(assetsRepositoryProvider);
  final thing = await things.upsertAsset(
    name: words('thing'),
    kind: 'vehicle',
    purchaseCost: 5000.0 + n,
    mileageKm: 12000.0 + n,
  );
  await things.insertRecord(
    assetId: thing,
    type: 'service',
    amount: 80.0 + n,
    date: day,
    note: words('service'),
  );
  await things.upsertReminder(
    assetId: thing,
    title: words('thing reminder'),
    dueDate: '2030-01-0$n',
  );

  final routines = app.read(routineRepositoryProvider);
  final routine = await routines.createCustom(
    name: words('routine'),
    moduleType: 'health',
    frequency: 'daily',
    metadata: {'reminderTime': '0$n:15'},
  );
  await routines.markCompleted(routine, day, note: words('routine note'));

  await app
      .read(lifeWriteRepositoryProvider)
      .insertLongTermGoal(
        LongTermGoal(
          // The goal screen of 1.6.1 gave no id, so a phone kept one such
          // goal, the last; `b` leaves it. The others have an id of their own.
          id: who == 'b' ? '' : const Uuid().v4(),
          horizon: 'long',
          title: words('life goal'),
          description: words('goal reason'),
          // Without a day the screen saved an empty one.
          targetDate: who == 'b' ? '' : DateTime(2031, 1, n).toIso8601String(),
          createdAt: today,
          updatedAt: today,
        ),
      );
  // A run carries no words: each person takes another program.
  final programs = app.read(programsRepositoryProvider);
  await programs.seedDefaultsIfEmpty();
  await programs.enroll((await programs.listAllPrograms())[n - 1].id);

  final course = await app
      .read(coursesRepositoryProvider)
      .upsertCourse(
        name: words('course'),
        type: 'self_study',
        startDate: '2026-10-0$n',
      );
  expect(
    await app
        .read(studyLogServiceProvider)
        .logStudy(minutes: 20 + n, courseId: course),
    isTrue,
  );

  final tracker = await TrackerWriter.createTracker(title: words('tracker'));
  await TrackerEntryWriter.addEntryWithId(
    trackerId: tracker,
    occurredAt: day,
    valueNum: 4.0 + n,
    note: words('tracker entry'),
  );
  expect(
    await app
        .read(journalProvider.notifier)
        .addEntry(
          JournalEntry.create(
            date: today,
            title: words('journal title'),
            content: words('journal'),
          ),
        ),
    isTrue,
  );
  await app.read(memoryFactsServiceProvider).add(content: words('remembered'));
  await app
      .read(healthEntriesProvider(day).notifier)
      .addEntry(
        DailyEntry(
          date: day,
          trackerType: 'hydration_ml',
          value: 250.0 * n,
          unit: 'ml',
          source: 'quick_capture',
          meta: {'note': words('water')},
        ),
      );
  // What the app read out of a diary text goes into the day of the health
  // table. It holds one row a day: each person has a day of their own. The
  // call is a dynamic one because this file is analysed in the tree of today
  // too, where the service asks for more.
  final dynamic diary = app.read(aiEntryApplyServiceProvider);
  final read = AiParseResult(
    confidence: 1,
    actions: [
      AiAction(
        type: 'health_log',
        date: '2026-12-0$n',
        data: {'sleep_hours': 6.0 + n, 'water_ml': 1000 + n},
      ),
    ],
  );
  expect(await diary.apply(read), 1);
}
