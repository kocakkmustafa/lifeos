import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/health/data/models/nutrition_plan_model.dart';

const String _key = 'health_nutrition_plans';

class NutritionManagementRepository {
  List<NutritionPlanModel> load() {
    try {
      final raw = HiveService.healthV2CacheBox.get(_key);
      if (raw == null || raw['list'] == null) return [];
      final list = raw['list'] as List<dynamic>;
      return list
          .map((e) =>
              NutritionPlanModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAll(List<NutritionPlanModel> items) async {
    await HiveService.healthV2CacheBox.put(
      _key,
      {'list': items.map((e) => e.toJson()).toList()},
    );
  }
}
