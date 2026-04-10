import 'package:drift/drift.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables.dart';

part 'location_dao.g.dart';

@DriftAccessor(tables: [UserLocations, LocationEvents])
class LocationDao extends DatabaseAccessor<AppDatabase>
    with _$LocationDaoMixin {
  LocationDao(super.db);

  Future<List<UserLocation>> getActiveLocations(int userId) {
    return (select(userLocations)
          ..where((t) => t.userId.equals(userId) & t.isActive.equals(true)))
        .get();
  }

  Future<int> insertLocation(UserLocationsCompanion entry) {
    return into(userLocations).insert(entry);
  }

  Future<void> deleteLocation(int id) {
    return (delete(userLocations)..where((t) => t.id.equals(id))).go();
  }

  Future<int> logEvent(LocationEventsCompanion entry) {
    return into(locationEvents).insert(entry);
  }

  Future<List<LocationEvent>> getRecentEvents(
      int userId, DateTime since) {
    return (select(locationEvents)
          ..where(
              (t) => t.userId.equals(userId) & t.eventAt.isBiggerThanValue(since))
          ..orderBy([(t) => OrderingTerm.desc(t.eventAt)]))
        .get();
  }
}
