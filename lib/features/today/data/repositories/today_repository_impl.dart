import 'package:drift/drift.dart' show Value;

import '../../../../shared/database/app_database.dart';
import '../../domain/entities/today_entry.dart' as entity;
import '../../domain/repositories/today_repository.dart';
import '../datasources/today_dao.dart';

class TodayRepositoryImpl implements TodayRepository {
  const TodayRepositoryImpl(this._dao);
  final TodayDao _dao;

  @override
  Future<int> save(entity.TodayEntry entry) {
    return _dao.insertEntry(
      TodayEntriesCompanion.insert(
        userId: entry.userId,
        date: entry.date,
        mood: Value(entry.mood),
        energy: Value(entry.energy),
        intention: Value(entry.intention),
        dayRating: Value(entry.dayRating),
        notes: Value(entry.notes),
        achievements: Value(entry.achievements),
        tomorrowIntention: Value(entry.tomorrowIntention),
        aiResponse: Value(entry.aiResponse),
        streakDays: Value(entry.streakDays),
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  @override
  Future<entity.TodayEntry?> getByDate(int userId, DateTime date) async {
    final row = await _dao.getByDate(userId, date);
    if (row == null) return null;
    return _toEntity(row);
  }

  @override
  Future<List<entity.TodayEntry>> getRange(
      int userId, DateTime start, DateTime end) async {
    final rows = await _dao.getRange(userId, start, end);
    return rows.map(_toEntity).toList();
  }

  @override
  Future<int> getStreak(int userId) => _dao.getStreak(userId);

  entity.TodayEntry _toEntity(TodayEntry row) => entity.TodayEntry(
        id: row.id,
        userId: row.userId,
        date: row.date,
        mood: row.mood,
        energy: row.energy,
        intention: row.intention,
        dayRating: row.dayRating,
        notes: row.notes,
        achievements: row.achievements,
        tomorrowIntention: row.tomorrowIntention,
        aiResponse: row.aiResponse,
        streakDays: row.streakDays,
      );
}
