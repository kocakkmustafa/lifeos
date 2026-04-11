import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../data/datasources/decisions_dao.dart';

final decisionsDaoProvider = Provider<DecisionsDao>((ref) {
  return DecisionsDao(ref.watch(databaseProvider));
});

final decisionsProvider = FutureProvider.autoDispose<List<Decision>>((ref) async {
  final dao = ref.watch(decisionsDaoProvider);
  return dao.getDecisions(1);
});
