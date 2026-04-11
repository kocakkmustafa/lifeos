import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../data/datasources/habits_dao.dart';

final habitsDaoProvider = Provider<HabitsDao>((ref) => HabitsDao(ref.watch(databaseProvider)));

final activeHabitsProvider = FutureProvider.autoDispose<List<Habit>>((ref) async {
  return ref.watch(habitsDaoProvider).getActiveHabits(1);
});
