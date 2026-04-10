import 'package:drift/drift.dart' show Value;

import '../../../../shared/ai/gemma_service.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/data/datasources/today_dao.dart';
import '../../../health/data/datasources/health_dao.dart';

/// Generates weekly AI summary from aggregated data.
class WeeklySummaryGenerator {
  final TodayDao _todayDao;
  final HealthDao _healthDao;
  final AppDatabase _db;
  final GemmaService _gemma;

  WeeklySummaryGenerator(this._todayDao, this._healthDao, this._db, this._gemma);

  Future<int> generate(int userId, DateTime weekStart, DateTime weekEnd) async {
    final entries = await _todayDao.getRange(userId, weekStart, weekEnd);
    final sleepLogs = await _healthDao.getSleepLogs(userId, weekStart, weekEnd);
    final workouts = await _healthDao.getWorkoutLogs(userId, weekStart, weekEnd);

    final avgMood = entries.where((e) => e.mood != null).map((e) => e.mood!);
    final avgEnergy = entries.where((e) => e.energy != null).map((e) => e.energy!);

    final buf = StringBuffer();
    buf.writeln('Haftalık veri: ${entries.length} gün kayıt');
    if (avgMood.isNotEmpty) {
      buf.writeln('Ort. ruh hali: ${(avgMood.reduce((a, b) => a + b) / avgMood.length).toStringAsFixed(1)}');
    }
    if (avgEnergy.isNotEmpty) {
      buf.writeln('Ort. enerji: ${(avgEnergy.reduce((a, b) => a + b) / avgEnergy.length).toStringAsFixed(1)}');
    }
    buf.writeln('Uyku kaydı: ${sleepLogs.length}, Egzersiz: ${workouts.length}');

    final prompt =
        'Bu hafta verileri:\n${buf.toString()}\n'
        'Türkçe, 3 güçlü alan ve 3 gelişim alanı belirle. Max 200 kelime.';
    final summaryText = await _gemma.generate(prompt);

    return await _db.into(_db.weeklySummaries).insert(
      WeeklySummariesCompanion.insert(
        userId: userId,
        weekStart: weekStart,
        weekEnd: weekEnd,
        summaryText: summaryText,
        createdAt: DateTime.now().toUtc(),
        overallScore: Value(avgMood.isEmpty ? null : avgMood.reduce((a, b) => a + b) / avgMood.length * 10),
      ),
    );
  }
}
