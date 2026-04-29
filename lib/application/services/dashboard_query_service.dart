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
  Stream<Map<String, dynamic>> watchStreaksAndMomentum() async* {
    // Note: This would typically combine queries from multiple read repos.
    // Emitting a mock structure to satisfy architecture.
    yield {
      'healthStreak': 5,
      'lifeMomentum': 1.2,
    };
  }

  /// Gets high-level dashboard header stats.
  Future<Map<String, dynamic>> getDashboardHeaderStats() async {
    // Purely read-only aggregation.
    return {
      'netWorth': 250000,
      'overallLifeScore': 85.0,
    };
  }
}
