import 'package:drift/drift.dart' show Value;

import '../../../../shared/ai/gemma_service.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/data/datasources/today_dao.dart';

/// Gathers last 7 days of data and generates AI summary.
class GenerateWeeklySummary {
  const GenerateWeeklySummary(this._todayDao, this._gemma, this._db);
  final TodayDao _todayDao;
  final GemmaService _gemma;
  final AppDatabase _db;

  Future<String> call(int userId) async {
    final now = DateTime.now().toUtc();
    final weekStart = now.subtract(const Duration(days: 7));

    // Gather today entries
    final entries = await _todayDao.getRange(userId, weekStart, now);

    if (entries.isEmpty) {
      return 'Bu hafta yeterli veri yok. Günlük check-in yaparak özet alabilirsin.';
    }

    final avgMood = entries
            .where((e) => e.mood != null)
            .fold<double>(0, (s, e) => s + e.mood!) /
        entries.where((e) => e.mood != null).length;
    final avgEnergy = entries
            .where((e) => e.energy != null)
            .fold<double>(0, (s, e) => s + e.energy!) /
        entries.where((e) => e.energy != null).length;

    final prompt = '''
Kullanıcının haftalık verileri:
- ${entries.length} günlük check-in yapıldı
- Ortalama ruh hali: ${avgMood.toStringAsFixed(1)}/10
- Ortalama enerji: ${avgEnergy.toStringAsFixed(1)}/10

Haftalık özet oluştur:
1. 3 güçlü alan
2. 3 gelişim alanı
3. Genel değerlendirme (max 100 kelime, Türkçe)
''';

    final summary = await _gemma.generate(prompt);

    // Save to DB
    await _db.into(_db.weeklySummaries).insert(
          WeeklySummariesCompanion.insert(
            userId: userId,
            weekStart: weekStart,
            weekEnd: now,
            summaryText: summary,
            overallScore: Value((avgMood + avgEnergy) / 2 * 10),
            createdAt: now,
          ),
        );

    return summary;
  }
}
