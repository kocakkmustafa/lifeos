import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../data/datasources/dashboard_dao.dart';

final dashboardDaoProvider = Provider<DashboardDao>((ref) {
  return DashboardDao(ref.watch(databaseProvider));
});

final dashboardsProvider = FutureProvider<List<Dashboard>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return [];
  return ref.watch(dashboardDaoProvider).getDashboards(userId);
});

final dashboardWidgetsProvider =
    FutureProvider.family<List<DashboardWidget>, int>(
        (ref, dashboardId) async {
  return ref.watch(dashboardDaoProvider).getWidgets(dashboardId);
});
