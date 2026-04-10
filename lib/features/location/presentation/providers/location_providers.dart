import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../data/datasources/location_dao.dart';
import '../../../today/presentation/providers/today_providers.dart';

final locationDaoProvider = Provider<LocationDao>((ref) {
  return LocationDao(ref.watch(databaseProvider));
});

final activeLocationsProvider = FutureProvider<List>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  return ref.watch(locationDaoProvider).getActiveLocations(userId);
});
