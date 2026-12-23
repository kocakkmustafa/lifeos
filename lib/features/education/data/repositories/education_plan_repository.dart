import 'package:lifeos/features/education/domain/entities/education_plan.dart';
import 'package:lifeos/features/education/data/models/education_plan_model.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/owned_view.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

/// CRUD for daily plans (e.g. tomorrow's plan).
/// Uses Hive box education_plans. Key = date string yyyy-mm-dd.
class EducationPlanRepository {
  final _lifetime = PrivateDataLifetime();
  static const String boxName = OwnedRecordStores.educationPlansBox;

  /// The records of the account this repository was made for.
  final _view = OwnedRecordStores.educationPlans.view(
    ScopeService.currentScope(),
  );

  Future<OwnedView<Map>> ensureBoxOpen() => _lifetime.run(_ensureBoxOpen);

  Future<OwnedView<Map>> _ensureBoxOpen() async {
    _lifetime.checkCurrent();
    await _view.open();
    _lifetime.checkCurrent();
    return _view;
  }

  bool get isReady => _lifetime.isCurrent && _view.isOpen;

  OwnedView<Map> get _box {
    _lifetime.checkCurrent();
    return _view;
  }

  String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<EducationPlan> save(EducationPlan plan) => _lifetime.run(() async {
    final box = await _ensureBoxOpen();
    final key = _dateKey(plan.date);
    await box.put(key, planToJson(plan));
    return plan;
  });

  EducationPlan? getByDate(DateTime date) {
    if (!isReady) return null;
    final key = _dateKey(date);
    final raw = _box.get(key);
    if (raw == null) return null;
    try {
      return planFromJson(Map<String, dynamic>.from(raw));
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteByDate(DateTime date) => _lifetime.run(() async {
    final box = await _ensureBoxOpen();
    await box.delete(_dateKey(date));
  });

  List<EducationPlan> listAll() {
    if (!isReady) return [];
    final results = <EducationPlan>[];
    for (final key in _box.keys) {
      final raw = _box.get(key);
      if (raw == null) continue;
      try {
        results.add(planFromJson(Map<String, dynamic>.from(raw)));
      } catch (_) {}
    }
    return results;
  }
}
