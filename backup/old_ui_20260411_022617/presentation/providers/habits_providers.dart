import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../data/datasources/habits_dao.dart';

final habitsDaoProvider = Provider<HabitsDao>((ref) {
  return HabitsDao(ref.watch(databaseProvider));
});

final activeHabitsProvider = FutureProvider<List<Habit>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return [];
  return ref.watch(habitsDaoProvider).getActiveHabits(userId);
});
