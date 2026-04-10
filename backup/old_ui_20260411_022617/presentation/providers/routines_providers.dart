import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../data/datasources/routines_dao.dart';

/// DAO provider for routines and today checklist.
final routinesDaoProvider = Provider<RoutinesDao>((ref) {
  return RoutinesDao(ref.watch(databaseProvider));
});

/// All active routines for the current user.
final activeRoutinesProvider =
    FutureProvider<List<Routine>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return [];
  return ref.watch(routinesDaoProvider).getActiveRoutines(userId);
});

/// Today's checklist items.
final todayChecklistProvider =
    FutureProvider<List<TodayChecklistData>>((ref) async {
  final now = DateTime.now().toUtc();
  return ref.watch(routinesDaoProvider).getTodayChecklist(now);
});
