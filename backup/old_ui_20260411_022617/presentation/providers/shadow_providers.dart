import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../data/datasources/shadow_dao.dart';

final shadowDaoProvider = Provider<ShadowDao>((ref) {
  return ShadowDao(ref.watch(databaseProvider));
});

final activeCommitmentsProvider =
    FutureProvider<List<Commitment>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return [];
  return ref.watch(shadowDaoProvider).getActiveCommitments(userId);
});
