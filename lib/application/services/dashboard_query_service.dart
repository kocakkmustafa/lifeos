import 'package:lifeos/domain/repositories/read/cross_module_read_repository.dart';
import 'package:lifeos/domain/repositories/read/health_read_repository.dart';
import 'package:lifeos/domain/repositories/read/finance_read_repository.dart';
import 'package:lifeos/domain/repositories/read/education_read_repository.dart';
import 'package:lifeos/domain/repositories/read/life_read_repository.dart';
import 'package:lifeos/domain/models/models.dart';

/// The ONLY service that UI Dashboards should use to query data.
/// STRICTLY READ-ONLY. No write operations allowed.
class DashboardQueryService {
  final CrossModuleReadRepository _crossRepo;

  DashboardQueryService(
    this._crossRepo,
    HealthReadRepository healthRepo,
    FinanceReadRepository financeRepo,
    LifeReadRepository lifeRepo,
    EducationReadRepository eduRepo,
  );

  /// Streams weekly summaries.
  Stream<LegacyWeeklySummary?> watchWeeklySummaries(
      {String? module, required String rangeStart}) {
    // Wrapping the Future in a Stream to satisfy the 'watch' requirement.
    // In a fully reactive Drift setup, the repository would return .watchSingleOrNull()
    return Stream.fromFuture(_crossRepo.getWeeklySummary(rangeStart));
  }

  /// Streams monthly summaries.
  Stream<LegacyMonthlySummary?> watchMonthlySummaries(
      {String? module, required String rangeStart}) {
    return Stream.fromFuture(_crossRepo.getMonthlySummary(rangeStart));
  }

  /// Streams the latest daily snapshot.
  Stream<DailyEntry?> watchLatestSnapshots(String date) {
    return Stream.fromFuture(_crossRepo.getDailyEntry(date));
  }

  /// Streams streaks and momentum aggregated from life/health data.
  ///
  /// TODO: Wire real aggregation from the read repositories (health/life).
  /// Until then this emits honest zero defaults instead of fabricated demo
  /// values — never surface invented streaks/momentum as the user's data.
  Stream<Map<String, dynamic>> watchStreaksAndMomentum() async* {
    yield {
      'healthStreak': 0,
      'lifeMomentum': 0.0,
    };
  }

  /// Gets high-level dashboard header stats.
  ///
  /// TODO: Wire real read-only aggregation across finance/life read repos.
  /// Until then this returns honest zero defaults instead of fabricated demo
  /// values — never surface an invented net worth / life score as real data.
  Future<Map<String, dynamic>> getDashboardHeaderStats() async {
    return {
      'netWorth': 0.0,
      'overallLifeScore': 0.0,
    };
  }
}
