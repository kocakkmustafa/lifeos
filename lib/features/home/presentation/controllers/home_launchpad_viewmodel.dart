import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/application/services/dashboard_query_service.dart';
import 'package:lifeos/data/repositories/read/cross_module_read_repository_impl.dart';
import 'package:lifeos/data/repositories/read/health_read_repository_impl.dart';
import 'package:lifeos/data/repositories/read/finance_read_repository_impl.dart';
import 'package:lifeos/data/repositories/read/education_read_repository_impl.dart';
import 'package:lifeos/data/repositories/read/life_read_repository_impl.dart';

class HomeLaunchpadState {
  final String financeMicroStatus;
  final String healthMicroStatus;
  final String educationMicroStatus;
  final String lifeMicroStatus;
  final bool isLoading;

  const HomeLaunchpadState({
    this.financeMicroStatus = 'Loading...',
    this.healthMicroStatus = 'Loading...',
    this.educationMicroStatus = 'Loading...',
    this.lifeMicroStatus = 'Loading...',
    this.isLoading = true,
  });

  HomeLaunchpadState copyWith({
    String? financeMicroStatus,
    String? healthMicroStatus,
    String? educationMicroStatus,
    String? lifeMicroStatus,
    bool? isLoading,
  }) {
    return HomeLaunchpadState(
      financeMicroStatus: financeMicroStatus ?? this.financeMicroStatus,
      healthMicroStatus: healthMicroStatus ?? this.healthMicroStatus,
      educationMicroStatus: educationMicroStatus ?? this.educationMicroStatus,
      lifeMicroStatus: lifeMicroStatus ?? this.lifeMicroStatus,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class HomeLaunchpadViewModel extends StateNotifier<HomeLaunchpadState> {
  final DashboardQueryService _queryService;

  HomeLaunchpadViewModel(this._queryService) : super(const HomeLaunchpadState()) {
    _init();
  }

  Future<void> _init() async {
    try {
      // In a real scenario we'd query `watchWeeklySummaries()` or stats from `_queryService`.
      // For this step we are implementing a dummy stat resolution ensuring it comes from the QueryService.
      final stats = await _queryService.getDashboardHeaderStats();
      
      final finance = stats['netWorth'] != null ? 'Weekly summary ready' : 'No data yet — start in Today';
      final life = stats['overallLifeScore'] != null ? 'Alignment: ${stats['overallLifeScore']?.toInt()}' : 'No data yet — start in Today';

      // We simulate fetching streams from other components. (Normally we'd use .listen() on the stream).
      state = state.copyWith(
        financeMicroStatus: finance,
        healthMicroStatus: 'Streak: Active', 
        educationMicroStatus: 'Planned today: Yes',
        lifeMicroStatus: life,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        financeMicroStatus: 'No data yet',
        healthMicroStatus: 'No data yet',
        educationMicroStatus: 'No data yet',
        lifeMicroStatus: 'No data yet',
        isLoading: false,
      );
    }
  }
}

// ── Dependency Providers ──────────────────────────────────────────────────

final dashboardQueryServiceProvider = Provider<DashboardQueryService>((ref) {
  final db = ref.watch(appDatabaseV2Provider);
  return DashboardQueryService(
    CrossModuleReadRepositoryImpl(db),
    HealthReadRepositoryImpl(db),
    FinanceReadRepositoryImpl(db),
    LifeReadRepositoryImpl(db),
    EducationReadRepositoryImpl(db),
  );
});

final homeLaunchpadProvider = StateNotifierProvider<HomeLaunchpadViewModel, HomeLaunchpadState>((ref) {
  final service = ref.watch(dashboardQueryServiceProvider);
  return HomeLaunchpadViewModel(service);
});
