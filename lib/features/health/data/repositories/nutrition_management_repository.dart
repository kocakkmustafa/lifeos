import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/features/health/data/models/nutrition_plan_model.dart';

const String _key = 'health_nutrition_plans';

class NutritionManagementRepository {
  /// Reads and writes the records of this scope only.
  final String _scope = ScopeService.currentScope();
  final _lifetime = PrivateDataLifetime();
  List<NutritionPlanModel> load() {
    if (!_lifetime.isCurrent) return [];
    try {
      final raw = HealthRecordsStore.store.get(_scope, _key);
      if (raw == null || raw['list'] == null) return [];
      final list = raw['list'] as List<dynamic>;
      return list
          .map(
            (e) => NutritionPlanModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAll(List<NutritionPlanModel> items) async {
    final value = {'list': items.map((e) => e.toJson()).toList()};
    await HealthRecordsStore.consentTo(_scope, _key, value);
    await _lifetime.run(
      () => HealthRecordsStore.store.put(_scope, _key, value),
    );
  }
}
