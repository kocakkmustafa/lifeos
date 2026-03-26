import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/health/data/models/routine_model.dart';

const String _key = 'health_routines';

class RoutineManagementRepository {
  List<RoutineModel> load() {
    try {
      final raw = HiveService.healthV2CacheBox.get(_key);
      if (raw == null || raw['list'] == null) return [];
      final list = raw['list'] as List<dynamic>;
      return list
          .map(
              (e) => RoutineModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAll(List<RoutineModel> items) async {
    await HiveService.healthV2CacheBox.put(
      _key,
      {'list': items.map((e) => e.toJson()).toList()},
    );
  }
}
