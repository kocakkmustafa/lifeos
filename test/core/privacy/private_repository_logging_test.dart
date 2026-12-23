import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/models/education/education_task_item.dart';
import 'package:lifeos/features/education/data/repositories/education_task_repository.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/lifecenter/data/models/lifecenter_models.dart';
import 'package:lifeos/features/lifecenter/data/repositories/lifecenter_repository.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late DebugPrintCallback previousPrint;
  final messages = <String>[];
  final date = DateTime(2031, 2, 3);

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_private_log_');
    Hive.init(fixture.path);
    final cipher = HiveAesCipher(List.generate(32, (i) => (i * 13 + 7) % 256));
    for (final name in [
      DailyEntryRepository.boxName,
      LifeCenterRepository.entriesBoxName,
      LifeCenterRepository.snapshotsBoxName,
      HabitRepository.habitsBoxName,
      HabitRepository.logsBoxName,
      EducationTaskRepository.boxName,
      FinanceRepository.entriesBoxName,
      FinanceRepository.assetsBoxName,
      FinanceRepository.snapshotsBoxName,
    ]) {
      await Hive.openBox<Map>(name, encryptionCipher: cipher);
    }
    messages.clear();
    previousPrint = debugPrint;
    debugPrint = (message, {wrapWidth}) {
      if (message != null) messages.add(message);
    };
  });

  tearDown(() async {
    debugPrint = previousPrint;
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  void expectPrivateFree(String diagnosticPrefix) {
    expect(
      messages.any((message) => message.startsWith(diagnosticPrefix)),
      isTrue,
    );
    final text = messages.join('\n');
    for (final private in [
      'seeded-',
      '73491',
      '511.23',
      '74002.48',
      '2031-02-03',
    ]) {
      expect(
        text,
        isNot(contains(private)),
        reason: 'private data in diagnostics',
      );
    }
  }

  test(
    'health CRUD persists exact values without logging them or row identity',
    () async {
      final repo = DailyEntryRepository();
      await repo.addEntry(
        DailyEntry(
          id: 'seeded-health-id',
          date: date,
          trackerType: 'seeded-health-type',
          value: 73491.25,
          source: 'seeded-source',
        ),
      );
      expect(repo.listEntriesByDate(date).single.value, 73491.25);
      await repo.updateEntry('seeded-health-id', value: 511.23);
      expect(repo.listEntriesByDate(date).single.value, 511.23);
      await repo.deleteEntry('seeded-health-id');
      expect(repo.listEntriesByDate(date), isEmpty);
      expectPrivateFree('DailyEntryRepo:');
    },
  );

  test(
    'journal text stays intact in storage but never in diagnostics',
    () async {
      final repo = LifeCenterRepository();
      const text = 'seeded-private diary about a sensitive personal event';
      await repo.addEntry(
        LifeCenterEntry(id: 'seeded-diary-id', date: date, text: text),
      );
      expect(repo.listEntriesByDate(date).single.text, text);
      expectPrivateFree('LifeCenterRepo:');
    },
  );

  test(
    'habit CRUD and toggle do not log names, dates or row identity',
    () async {
      final repo = HabitRepository();
      await repo.addHabit(
        Habit(id: 'seeded-habit-id', name: 'seeded-private habit'),
      );
      expect((await repo.getHabits()).single.name, 'seeded-private habit');
      await repo.toggleHabit('seeded-habit-id', date);
      expect(repo.isHabitDone('seeded-habit-id', date), isTrue);
      await repo.toggleHabit('seeded-habit-id', date);
      expect(repo.isHabitDone('seeded-habit-id', date), isFalse);
      await repo.deleteHabit('seeded-habit-id');
      expect(await repo.getHabits(), isEmpty);
      expectPrivateFree('HabitRepo:');
    },
  );

  test('education CRUD does not log titles or row identity', () async {
    final repo = EducationTaskRepository(FixedClock(date));
    final task = EducationTaskItem(
      id: 'seeded-task-id',
      title: 'seeded-private task',
      createdAt: date,
    );
    await repo.addTask(task);
    expect(repo.getTask(task.id)!.title, task.title);
    await repo.updateTask(task.copyWith(title: 'seeded-private updated task'));
    expect(repo.getTask(task.id)!.title, 'seeded-private updated task');
    await repo.deleteTask(task.id);
    expect(repo.getTask(task.id), isNull);
    expectPrivateFree('EducationTaskRepo:');
  });

  test(
    'finance amounts and asset names remain correct but are not logged',
    () async {
      final repo = FinanceRepository();
      await repo.addEntry(
        DailyFinanceEntry(
          date: date,
          type: 'seeded-private type',
          amount: 73491.25,
        ),
      );
      expect(repo.listEntriesByDate(date).single.amount, 73491.25);
      await repo.saveAsset(
        PortfolioAsset(
          id: 'seeded-asset-id',
          name: 'seeded-private asset',
          type: AssetType.cash,
          currentValue: 73491.25,
        ),
      );
      await repo.increaseAssetValue('seeded-asset-id', 511.23);
      expect(repo.listAssets().single.currentValue, closeTo(74002.48, 0.00001));
      await repo.ensureYesterdaySnapshot();
      expect(
        repo
            .getSnapshot(DateTime.now().subtract(const Duration(days: 1)))!
            .totalValue,
        closeTo(74002.48, 0.00001),
      );
      expectPrivateFree('FinanceRepo:');
    },
  );

  test(
    'corrupt-record diagnostics do not echo keys or raw parse exceptions',
    () async {
      final daily = DailyEntryRepository();
      final center = LifeCenterRepository();
      final habits = HabitRepository();
      final education = EducationTaskRepository(FixedClock(date));
      final finance = FinanceRepository();
      await daily.ensureBoxOpen();
      await center.ensureBoxOpen();
      await habits.ensureBoxOpen();
      await education.ensureBoxOpen();
      await finance.ensureBoxOpen();
      for (final name in [
        DailyEntryRepository.boxName,
        LifeCenterRepository.entriesBoxName,
        HabitRepository.habitsBoxName,
        EducationTaskRepository.boxName,
        FinanceRepository.entriesBoxName,
        FinanceRepository.assetsBoxName,
      ]) {
        // LIFE-246: sağlık günlüğü kayıtları `<scope>::<id>` anahtarlıdır;
        // kapsamsız anahtar artık okunmaz, bozuk kayıt geçerli kapsamda tohumlanır.
        // L2-018: finance rows carry their owner themselves, without a prefix.
        final seedKey = name.startsWith('finance_')
            ? 'seeded-private-key'
            : 'guest::seeded-private-key';
        await Hive.box<Map>(name).put(seedKey, {
          'id': 'seeded-private-id',
          'date': 'seeded-invalid-date',
          'createdAt': 'seeded-invalid-date',
          'lastUpdated': 'seeded-invalid-date',
          'trackerType': 'health_type',
          'value': 73491.25,
          // Owned, so the finance repository actually parses the row.
          FinanceOwnerEnvelope.key: FinanceOwnerRefs.guest,
        });
      }
      expect(daily.listEntriesByDate(date), isEmpty);
      expect(daily.listEntriesByDateAndType(date, 'health_type'), isEmpty);
      expect(daily.listEntriesByDateRange(date, date, 'health_type'), isEmpty);
      expect(center.listEntriesByDate(date), isEmpty);
      expect(await habits.getHabits(), isEmpty);
      await Hive.box<Map>(HabitRepository.logsBoxName).put(
        'guest::seeded-private-habit_2031-02-03',
        {'habitId': 'seeded-private-habit', 'date': 'seeded-invalid-date'},
      );
      expect(habits.getLogsForHabit('seeded-private-habit'), isEmpty);
      expect(habits.getLogsForDate(date), isEmpty);
      expect(education.listAllTasks(), isEmpty);
      expect(finance.listEntriesByDate(date), isEmpty);
      expect(finance.listAssets(), isEmpty);
      for (final prefix in [
        'DailyEntryRepo:',
        'LifeCenterRepo:',
        'HabitRepo:',
        'EducationTaskRepo:',
        'FinanceRepo:',
      ]) {
        expectPrivateFree(prefix);
      }
    },
  );
}
