import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/application/services/dashboard_query_service.dart';
import 'package:lifeos/app/di/repository_providers.dart';

/// DashboardQueryService wired from composition root. Presentation uses this.
final dashboardQueryServiceProvider = Provider<DashboardQueryService>((ref) {
  return DashboardQueryService(
    ref.watch(crossModuleReadRepositoryProvider),
    ref.watch(healthReadRepositoryProvider),
    ref.watch(financeReadRepositoryProvider),
    ref.watch(lifeReadRepositoryProvider),
    ref.watch(educationReadRepositoryProvider),
  );
});
