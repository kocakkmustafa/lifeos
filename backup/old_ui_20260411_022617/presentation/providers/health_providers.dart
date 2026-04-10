import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../data/datasources/health_dao.dart';

final healthDaoProvider = Provider<HealthDao>((ref) {
  return HealthDao(ref.watch(databaseProvider));
});
