import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';

/// Bir günün beyin özeti — arka-plan işlemenin çıktısı.
class DailyDigest {
  final DateTime date;

  /// O gün yakalanan hücre sayısı.
  final int cellsToday;

  /// Alanlar-arası dürüst içgörüler (en güçlü önce).
  final List<CrossMetricInsight> insights;

  /// AI doğal-dil özeti. Model yoksa boş → UI deterministik özet gösterir.
  final String narrative;
  final bool aiGrounded;

  const DailyDigest({
    required this.date,
    required this.cellsToday,
    required this.insights,
    required this.narrative,
    required this.aiGrounded,
  });

  bool get hasInsights => insights.isNotEmpty;
}

/// Arka-plan işleyici: gün kapanışında / gece (WorkManager/BGTask ile tetiklenir)
/// beynin çıkarımlarını üretir — alanlar-arası içgörü taraması + AI günlük özeti.
/// Saf orkestrasyon (mevcut bileşenler üstüne); LLM yalnız özeti yazar.
class BrainDigestService {
  BrainDigestService(this._repo, this._brain);

  final BrainRepository _repo;
  final BrainService _brain;

  /// [day] için özet üretir. [trackedMetrics] korelasyon taranacak ölçüm
  /// türleridir (ör. 'sleep','mood','steps','water').
  Future<DailyDigest> buildDigest({
    required DateTime day,
    required List<String> trackedMetrics,
    int minN = 5,
  }) async {
    final dayStart = DateTime(day.year, day.month, day.day);
    final dayEnd = dayStart.add(const Duration(days: 1));

    final todayCells = await _repo.queryCells(since: dayStart, until: dayEnd);
    final insights =
        await BrainInsightService(_repo).scan(trackedMetrics, minN: minN);
    final answer = await _brain.answer(
      'Bugünü ve son eğilimleri, kullanıcının verisine dayanarak kısaca özetle.',
    );

    return DailyDigest(
      date: dayStart,
      cellsToday: todayCells.length,
      insights: insights,
      narrative: answer.text,
      aiGrounded: answer.grounded,
    );
  }
}

final brainDigestServiceProvider = Provider<BrainDigestService>((ref) {
  return BrainDigestService(
    ref.watch(brainRepositoryProvider),
    ref.watch(brainServiceProvider),
  );
});
