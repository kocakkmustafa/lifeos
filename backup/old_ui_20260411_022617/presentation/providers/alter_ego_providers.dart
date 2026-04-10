import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../data/datasources/alter_ego_dao.dart';

final alterEgoDaoProvider = Provider<AlterEgoDao>((ref) {
  return AlterEgoDao(ref.watch(databaseProvider));
});

final activeEgoProvider = FutureProvider<AlterEgo?>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return null;
  return ref.watch(alterEgoDaoProvider).getActiveEgo(userId);
});
