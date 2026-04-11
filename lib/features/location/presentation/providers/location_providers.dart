import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../data/datasources/location_dao.dart';

final locationDaoProvider = Provider<LocationDao>((ref) {
  return LocationDao(ref.watch(databaseProvider));
});

final activeLocationsProvider = FutureProvider.autoDispose<List<UserLocation>>((ref) async {
  final dao = ref.watch(locationDaoProvider);
  return dao.getActiveLocations(1);
});
