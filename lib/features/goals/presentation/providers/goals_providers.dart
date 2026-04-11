import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../data/datasources/goals_dao.dart';

final goalsDaoProvider = Provider<GoalsDao>((ref) => GoalsDao(ref.watch(databaseProvider)));

final activeGoalsProvider = FutureProvider.autoDispose<List<Goal>>((ref) async {
  return ref.watch(goalsDaoProvider).getActiveGoals(1);
});
