import '../../../../shared/ai/gemma_service.dart';
import '../../../../shared/database/app_database.dart';
import '../../data/datasources/correlation_dao.dart';
import 'correlation_engine.dart';
import 'package:drift/drift.dart' show Value;

/// Runs correlation analysis and generates AI insights.
class GenerateInsights {
  final CorrelationDao _dao;
  final CorrelationEngine _engine;
  final GemmaService _gemma;

  GenerateInsights(this._dao, this._engine, this._gemma);

  Future<List<Insight>> call({
    required int userId,
    required Map<String, List<double>> matrix,
    required int windowDays,
  }) async {
    final pairs = _engine.allPairwise(matrix);
    final createdInsights = <Insight>[];

    for (final (metricA, metricB, coeff) in pairs) {
      // Save correlation
      await _dao.saveCorrelation(
        CorrelationsCompanion.insert(
          userId: userId,
          metricA: metricA,
          metricB: metricB,
          coefficient: coeff,
          windowDays: windowDays,
          calculatedAt: DateTime.now().toUtc(),
          aiInsight: const Value.absent(),
        ),
      );

      // Generate AI insight for strong correlations
      if (coeff.abs() > 0.5) {
        final direction = coeff > 0 ? 'pozitif' : 'negatif';
        final prompt =
            'Son $windowDays günde $metricA ve $metricB arasında '
            '$direction korelasyon (${coeff.toStringAsFixed(2)}) tespit edildi. '
            'Kısa ve pratik bir yorum yap (max 50 kelime, Türkçe).';

        final aiText = await _gemma.generate(prompt);

        final insightId = await _dao.saveInsight(
          InsightsCompanion.insert(
            userId: userId,
            insightType: 'correlation',
            title: '${_metricLabel(metricA)} ↔ ${_metricLabel(metricB)}',
            body: aiText,
            createdAt: DateTime.now().toUtc(),
          ),
        );

        createdInsights.add(Insight(
          id: insightId,
          userId: userId,
          insightType: 'correlation',
          title: '${_metricLabel(metricA)} ↔ ${_metricLabel(metricB)}',
          body: aiText,
          isRead: false,
          createdAt: DateTime.now().toUtc(),
        ));
      }
    }

    // Check for negative spirals in mood
    if (matrix.containsKey('mood')) {
      final spiral = _engine.detectNegativeSpiral(matrix['mood']!);
      if (spiral) {
        final prompt =
            'Kullanıcının ruh hali son günlerde düşüş eğiliminde. '
            'Motive edici ve kısa bir uyarı mesajı yaz (max 50 kelime, Türkçe).';
        final aiText = await _gemma.generate(prompt);

        await _dao.saveInsight(
          InsightsCompanion.insert(
            userId: userId,
            insightType: 'warning',
            title: 'Ruh hali düşüş eğilimi',
            body: aiText,
            createdAt: DateTime.now().toUtc(),
          ),
        );
      }
    }

    return createdInsights;
  }

  String _metricLabel(String key) {
    const labels = {
      'mood': 'Ruh hali',
      'energy': 'Enerji',
      'sleep_quality': 'Uyku kalitesi',
      'sleep_hours': 'Uyku süresi',
      'workout_minutes': 'Egzersiz',
      'spending': 'Harcama',
    };
    return labels[key] ?? key;
  }
}
