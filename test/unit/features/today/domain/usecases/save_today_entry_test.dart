import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/today/domain/entities/today_entry.dart';
import 'package:lifeos/features/today/domain/repositories/today_repository.dart';
import 'package:lifeos/features/today/domain/usecases/save_today_entry.dart';
import 'package:lifeos/features/today/domain/usecases/get_today_entry.dart';
import 'package:lifeos/features/today/domain/usecases/get_today_summary.dart';

/// Simple in-memory mock for TodayRepository.
class MockTodayRepository implements TodayRepository {
  final entries = <TodayEntry>[];
  int _nextId = 1;

  @override
  Future<int> save(TodayEntry entry) async {
    entries.add(TodayEntry(
      id: _nextId,
      userId: entry.userId,
      date: entry.date,
      mood: entry.mood,
      energy: entry.energy,
      intention: entry.intention,
    ));
    return _nextId++;
  }

  @override
  Future<TodayEntry?> getByDate(int userId, DateTime date) async {
    final dayStart = DateTime.utc(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    return entries.cast<TodayEntry?>().firstWhere(
          (e) =>
              e!.userId == userId &&
              e.date.isAfter(dayStart.subtract(const Duration(seconds: 1))) &&
              e.date.isBefore(dayEnd),
          orElse: () => null,
        );
  }

  @override
  Future<List<TodayEntry>> getRange(
      int userId, DateTime start, DateTime end) async {
    return entries
        .where((e) =>
            e.userId == userId &&
            e.date.isAfter(start.subtract(const Duration(seconds: 1))) &&
            e.date.isBefore(end.add(const Duration(seconds: 1))))
        .toList();
  }

  @override
  Future<int> getStreak(int userId) async {
    return entries.where((e) => e.userId == userId).length;
  }
}

void main() {
  late MockTodayRepository repo;

  setUp(() {
    repo = MockTodayRepository();
  });

  group('SaveTodayEntry', () {
    test('saves an entry and returns id', () async {
      final useCase = SaveTodayEntry(repo);
      final entry = TodayEntry(
        userId: 1,
        date: DateTime.utc(2026, 4, 10),
        mood: 7,
        energy: 8,
      );

      final id = await useCase(entry);
      expect(id, 1);
      expect(repo.entries.length, 1);
    });
  });

  group('GetTodayEntry', () {
    test('retrieves entry by date', () async {
      final saveUseCase = SaveTodayEntry(repo);
      final getUseCase = GetTodayEntry(repo);

      final date = DateTime.utc(2026, 4, 10, 8, 0);
      await saveUseCase(TodayEntry(userId: 1, date: date, mood: 5));

      final result = await getUseCase(1, date);
      expect(result, isNotNull);
      expect(result!.mood, 5);
    });

    test('returns null for missing date', () async {
      final getUseCase = GetTodayEntry(repo);
      final result = await getUseCase(1, DateTime.utc(2026, 4, 10));
      expect(result, isNull);
    });
  });

  group('GetTodaySummary', () {
    test('returns entries from the last N days', () async {
      final saveUseCase = SaveTodayEntry(repo);
      final summaryUseCase = GetTodaySummary(repo);

      // Add 10 days of entries
      for (int i = 0; i < 10; i++) {
        await saveUseCase(TodayEntry(
          userId: 1,
          date: DateTime.now().toUtc().subtract(Duration(days: i)),
          mood: 5 + (i % 3),
        ));
      }

      final summary = await summaryUseCase(1, days: 7);
      expect(summary.length, greaterThanOrEqualTo(7));
    });
  });

  group('Streak', () {
    test('returns count of entries', () async {
      final saveUseCase = SaveTodayEntry(repo);

      await saveUseCase(
          TodayEntry(userId: 1, date: DateTime.now().toUtc(), mood: 5));
      await saveUseCase(TodayEntry(
          userId: 1,
          date: DateTime.now().toUtc().subtract(const Duration(days: 1)),
          mood: 6));

      final streak = await repo.getStreak(1);
      expect(streak, 2);
    });
  });
}
