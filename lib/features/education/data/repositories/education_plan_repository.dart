import 'package:hive_ce/hive.dart';
import 'package:lifeos/features/education/domain/entities/education_plan.dart';
import 'package:lifeos/features/education/data/models/education_plan_model.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

/// CRUD for daily plans (e.g. tomorrow's plan).
/// Uses Hive box education_plans. Key = date string yyyy-mm-dd.
class EducationPlanRepository {
  final _lifetime = PrivateDataLifetime();
  static const String boxName = 'education_plans';
  Box<Map>? _boxCache;

  Future<Box<Map>> ensureBoxOpen() => _lifetime.run(_ensureBoxOpen);

  Future<Box<Map>> _ensureBoxOpen() async {
    _lifetime.checkCurrent();
    if (_boxCache != null && _boxCache!.isOpen) return _boxCache!;
    if (Hive.isBoxOpen(boxName)) {
      _boxCache = Hive.box<Map>(boxName);
    } else {
      _boxCache = await EncryptedBoxOpener.open<Map>(boxName);
      _lifetime.checkCurrent();
    }
    return _boxCache!;
  }

  bool get isReady =>
      _lifetime.isCurrent &&
      ((_boxCache != null && _boxCache!.isOpen) || Hive.isBoxOpen(boxName));

  Box<Map> get _box {
    _lifetime.checkCurrent();
    if (_boxCache != null && _boxCache!.isOpen) return _boxCache!;
    if (Hive.isBoxOpen(boxName)) return Hive.box<Map>(boxName);
    throw HiveError('Box $boxName not open. Call ensureBoxOpen() first.');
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
