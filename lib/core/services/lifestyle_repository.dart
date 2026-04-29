import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/domain/lifestyle_activity.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/services/app_refresh.dart';

/// Reactive read-only provider for lifestyle activities.
final lifestyleActivitiesProvider = Provider<List<LifestyleActivity>>((ref) {
  ref.watch(appRefreshProvider);
  final raw = HiveService.readLifestyleActivities();
  final items = raw.map(LifestyleActivity.fromMap).toList();
  items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return items;
});

/// Writer class for lifestyle CRUD – mirrors TrackerWriter / CategoryWriter.
class LifestyleWriter {
  static Future<void> addActivity(LifestyleActivity activity) async {
    await HiveService.writeLifestyleActivity(activity.id, activity.toMap());
  }

  static Future<void> updateActivity(LifestyleActivity activity) async {
    await HiveService.writeLifestyleActivity(activity.id, activity.toMap());
  }

  static Future<void> deleteActivity(String id) async {
    await HiveService.deleteLifestyleActivity(id);
  }
}
