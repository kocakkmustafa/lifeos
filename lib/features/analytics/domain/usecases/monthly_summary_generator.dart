import '../../../../shared/ai/gemma_service.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/data/datasources/today_dao.dart';

/// Generates monthly AI summary from aggregated data.
class MonthlySummaryGenerator {
  final TodayDao _todayDao;
  final AppDatabase _db;
  final GemmaService _gemma;

  MonthlySummaryGenerator(this._todayDao, this._db, this._gemma);

  Future<void> generate(int userId, int year, int month) async {
    final start = DateTime.utc(year, month, 1);
    final end = DateTime.utc(year, month + 1, 0, 23, 59, 59);

    final entries = await _todayDao.getRange(userId, start, end);

    final moods = entries.where((e) => e.mood != null).map((e) => e.mood!).toList();
    final energies = entries.where((e) => e.energy != null).map((e) => e.energy!).toList();

    final buf = StringBuffer();
    buf.writeln('Aylık özet: $year-$month, ${entries.length} gün kayıt');
    if (moods.isNotEmpty) {
      buf.writeln('Ort. ruh hali: ${(moods.reduce((a, b) => a + b) / moods.length).toStringAsFixed(1)}');
    }
    if (energies.isNotEmpty) {
      buf.writeln('Ort. enerji: ${(energies.reduce((a, b) => a + b) / energies.length).toStringAsFixed(1)}');
    }

    final prompt =
        'Bu ay verileri:\n${buf.toString()}\n'
        'Türkçe aylık değerlendirme yap. Geçen aya göre ne değişti? Max 200 kelime.';
    final narrative = await _gemma.generate(prompt);

    // Save as a journal-style monthly entry
    await _db.into(_db.journalEntries).insert(
      JournalEntriesCompanion.insert(
        userId: userId,
        year: year,
        month: month,
        narrative: narrative,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }
}
