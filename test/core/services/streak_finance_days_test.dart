// L2-088: days with a finance record are record days. The real finance
// writer (FinanceRepository.addEntry, DailyFinanceEntry.toJson) stores the day
// as `date`, not as `dateKey`; the reader used to filter on `dateKey`, so no
// finance day ever counted for the general streak or the start screen.
// Synthetic data only.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';

import '../../helpers/test_box_cipher.dart';

String _k(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;
  late FinanceRepository repo;

  final now = DateTime.now();
  DateTime ago(int n) => DateTime(now.year, now.month, now.day - n, 15, 30);

  Future<void> add(int daysAgo) => repo.addEntry(
    DailyFinanceEntry(
      date: ago(daysAgo),
      type: FinanceEntryType.expense,
      amount: 12,
      category: 'sample-food',
    ),
  );

  setUp(() async {
    ScopeService.setCurrentUserId('synthetic-a');
    tempDir = await Directory.systemTemp.createTemp('lifeos_streak_fin_');
    Hive.init(tempDir.path);
    useTestBoxCipher();
    repo = FinanceRepository();
    await repo.ensureBoxOpen();
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    clearTestBoxCipher();
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('rows of the real finance writer are read with their day', () async {
    await add(0);
    await add(1);
    await add(1);
    await add(2);

    final raw = Hive.box<Map>(FinanceRepository.entriesBoxName).values;
    expect(raw, hasLength(4));
    expect(
      raw.every((r) => r['dateKey'] == null && r['date'] is String),
      isTrue,
      reason: 'the writer stores `date`, never `dateKey`',
    );

    final rows = HiveService.readRecentFinanceEntries(30);
    expect(rows, hasLength(4));
    expect(rows.map((r) => r['dateKey']).toSet(), {
      _k(ago(0)),
      _k(ago(1)),
      _k(ago(2)),
    });
    expect(
      Hive.box<Map>(
        FinanceRepository.entriesBoxName,
      ).values.every((r) => r['dateKey'] == null),
      isTrue,
      reason: 'reading writes nothing back',
    );

    expect(StreakService.recordDayKeysByModule()['finance'], {
      _k(ago(0)),
      _k(ago(1)),
      _k(ago(2)),
    });
  });

  test('finance days count for the general streak', () async {
    await add(0);
    await add(1);
    await add(2);
    final result = StreakService.computeOverallStreak(now: now);
    expect(result.currentStreak, 3);
    expect(result.isActiveToday, isTrue);
  });

  test('days older than the window are left out', () async {
    await add(3);
    await add(40);
    expect(HiveService.readRecentFinanceEntries(30).map((r) => r['dateKey']), [
      _k(ago(3)),
    ]);
  });

  test('another owner sees none of the rows', () async {
    await add(0);
    ScopeService.setCurrentUserId('synthetic-b');
    expect(HiveService.readRecentFinanceEntries(30), isEmpty);
    expect(StreakService.recordDayKeysByModule()['finance'], isEmpty);
  });

  test('a paused day with a finance record stays paused', () async {
    await add(0);
    await add(1);
    await add(2);
    final pausedKey = _k(ago(1));
    final result = StreakService.computeOverallStreak(
      now: now,
      pausedRanges: [StreakPauseRange(start: pausedKey, end: pausedKey)],
    );
    final paused = result.recentDays.firstWhere((d) => _k(d.date) == pausedKey);
    expect(paused.type, StreakDayType.paused);
    expect(paused.countsForStreak, isFalse);
    expect(result.currentStreak, 2, reason: 'the paused day neither counts');
  });

  test('a rest day keeps counting; a finance day never shortens it', () {
    final restKey = _k(ago(1));
    StreakResult run(Iterable<String> days) => StreakService.calculateStreak(
      activities: [
        for (final k in days) DayActivity(dateKey: k, hasActivity: true),
      ],
      dayStatuses: {restKey: UserStatus.resting},
      currentStatus: UserStatus.active,
      now: now,
    );
    final without = run([_k(ago(0)), _k(ago(2))]);
    final withFinance = run([_k(ago(0)), restKey, _k(ago(2))]);
    final restDay = without.recentDays.firstWhere((d) => _k(d.date) == restKey);
    expect(restDay.type, StreakDayType.plannedRest);
    expect(restDay.countsForStreak, isTrue);
    expect(withFinance.currentStreak, without.currentStreak);
  });

  group('financeEntryDayKey', () {
    test('takes the day from `date`', () {
      expect(
        HiveService.financeEntryDayKey({'date': '2026-12-24T00:00:00.000'}),
        '2026-12-24',
      );
    });
    test('falls back to `dateKey`', () {
      expect(
        HiveService.financeEntryDayKey({'dateKey': '2026-12-23'}),
        '2026-12-23',
      );
      expect(
        HiveService.financeEntryDayKey({
          'date': 'not a day',
          'dateKey': '2026-12-22',
        }),
        '2026-12-22',
      );
    });
    test('is null without a day', () {
      expect(HiveService.financeEntryDayKey({}), isNull);
      expect(HiveService.financeEntryDayKey({'date': 42}), isNull);
      expect(HiveService.financeEntryDayKey({'dateKey': 'soon'}), isNull);
    });
  });
}
