import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../data/datasources/shadow_dao.dart';

final shadowDaoProvider = Provider<ShadowDao>((ref) {
  return ShadowDao(ref.watch(databaseProvider));
});

final activeCommitmentsProvider = FutureProvider.autoDispose<List<Commitment>>((ref) async {
  final dao = ref.watch(shadowDaoProvider);
  return dao.getActiveCommitments(1);
});
