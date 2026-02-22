import 'package:drift/drift.dart';
import '../app_database.dart';

class CoreDao {
  final AppDatabase db;
  CoreDao(this.db);

  Future<List<UserProfile>> getAllProfiles() => db.select(db.userProfiles).get();
  Future<int> insertProfile(UserProfilesCompanion profile) => db.into(db.userProfiles).insert(profile);

  Future<List<Tracker>> getAllTrackers() => db.select(db.trackers).get();
  Future<int> insertTracker(TrackersCompanion tracker) => db.into(db.trackers).insert(tracker);

  Future<List<Entry>> getEntriesForTracker(String trackerId) => 
      (db.select(db.entries)..where((tbl) => tbl.trackerId.equals(trackerId))).get();
  Future<int> insertEntry(EntriesCompanion entry) => db.into(db.entries).insert(entry);
}
