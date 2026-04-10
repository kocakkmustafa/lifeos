import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../data/datasources/decisions_dao.dart';

final decisionsDaoProvider = Provider<DecisionsDao>((ref) {
  return DecisionsDao(ref.watch(databaseProvider));
});

final decisionsProvider = FutureProvider<List<Decision>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return [];
  return ref.watch(decisionsDaoProvider).getDecisions(userId);
});

final pendingReviewsProvider = FutureProvider<List<Decision>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return [];
  return ref.watch(decisionsDaoProvider).getDecisionsForReview(userId, 7);
});
