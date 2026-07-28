import 'package:hive_ce/hive.dart';
import 'package:lifeos/features/education/domain/entities/skill_metric.dart';
import 'package:lifeos/features/education/data/models/skill_metric_model.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';

class SkillRepository {
  static const String boxName = 'education_skills';
  Box<SkillMetricModel>? _boxCache;

  Future<Box<SkillMetricModel>> ensureBoxOpen() async {
    if (_boxCache != null && _boxCache!.isOpen) return _boxCache!;
    if (Hive.isBoxOpen(boxName)) {
      _boxCache = Hive.box<SkillMetricModel>(boxName);
    } else {
      _boxCache = await EncryptedBoxOpener.open<SkillMetricModel>(boxName);
    }
    return _boxCache!;
  }

  Future<List<SkillMetric>> getAll() async {
    final box = await ensureBoxOpen();
    return box.values.map((e) => e.toEntity()).toList();
  }

  Future<void> save(SkillMetric skill) async {
    final box = await ensureBoxOpen();
    final model = SkillMetricModel.fromEntity(skill);
    await box.put(skill.skillName, model);
  }

  Future<void> saveBatch(List<SkillMetric> skills) async {
    final box = await ensureBoxOpen();
    final Map<String, SkillMetricModel> map = {};
    for (var s in skills) {
      map[s.skillName] = SkillMetricModel.fromEntity(s);
    }
    await box.putAll(map);
  }
}
