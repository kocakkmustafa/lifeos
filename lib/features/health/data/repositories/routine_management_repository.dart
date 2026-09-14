import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/features/health/data/models/routine_model.dart';

const String _key = 'health_routines';

class RoutineManagementRepository {
  final _lifetime = PrivateDataLifetime();
  List<RoutineModel> load() {
    if (!_lifetime.isCurrent) return [];
    try {
      final raw = HiveService.healthV2CacheBox.get(_key);
      if (raw == null || raw['list'] == null) return [];
      final list = raw['list'] as List<dynamic>;
      return list
          .map(
            (e) => RoutineModel.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAll(List<RoutineModel> items) => _lifetime.run(() async {
    await HiveService.healthV2CacheBox.put(_key, {
      'list': items.map((e) => e.toJson()).toList(),
    });
  });
}
