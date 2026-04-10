import '../../../today/data/datasources/today_dao.dart';
import '../../../health/data/datasources/health_dao.dart';
import '../../../finance/data/datasources/finance_dao.dart';

/// Builds a context string from the user's last 30 days of data
/// to feed into the AI coach chat.
class BuildChatContext {
  final TodayDao _todayDao;
  final HealthDao _healthDao;
  final FinanceDao _financeDao;

  BuildChatContext(this._todayDao, this._healthDao, this._financeDao);

  Future<String> call(int userId) async {
    final now = DateTime.now().toUtc();
    final start = now.subtract(const Duration(days: 30));

    final entries = await _todayDao.getRange(userId, start, now);
    final sleepLogs = await _healthDao.getSleepLogs(userId, start, now);
    final workouts = await _healthDao.getWorkoutLogs(userId, start, now);
    final expenses = await _financeDao.getEntries(userId, start, now);

    final buf = StringBuffer();
    buf.writeln('=== Kullanıcı Profili (Son 30 Gün) ===');

    // Mood summary
    final moods = entries.where((e) => e.mood != null).map((e) => e.mood!);
    if (moods.isNotEmpty) {
      final avgMood = moods.reduce((a, b) => a + b) / moods.length;
      buf.writeln('Ortalama ruh hali: ${avgMood.toStringAsFixed(1)}/10');
    }

    // Energy summary
    final energies =
        entries.where((e) => e.energy != null).map((e) => e.energy!);
    if (energies.isNotEmpty) {
      final avgEnergy = energies.reduce((a, b) => a + b) / energies.length;
      buf.writeln('Ortalama enerji: ${avgEnergy.toStringAsFixed(1)}/10');
    }

    // Sleep summary
    if (sleepLogs.isNotEmpty) {
      final avgQuality =
          sleepLogs.map((s) => s.quality).reduce((a, b) => a + b) /
              sleepLogs.length;
      buf.writeln(
          'Ortalama uyku kalitesi: ${avgQuality.toStringAsFixed(1)}/5 (${ sleepLogs.length} kayıt)');
    }

    // Workout summary
    if (workouts.isNotEmpty) {
      final totalMin =
          workouts.map((w) => w.durationMinutes).reduce((a, b) => a + b);
      buf.writeln(
          'Toplam egzersiz: $totalMin dk (${workouts.length} antrenman)');
    }

    // Finance summary
    if (expenses.isNotEmpty) {
      final totalSpent = expenses
          .where((e) => !e.isIncome)
          .map((e) => e.amount)
          .fold(0.0, (a, b) => a + b);
      buf.writeln('Toplam harcama: ₺${totalSpent.toStringAsFixed(0)}');
    }

    buf.writeln('=== Bağlam Sonu ===');
    return buf.toString();
  }
}
