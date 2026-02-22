import 'package:hive/hive.dart';
import '../../domain/entities/growth_profile.dart';
import '../models/growth_profile_model.dart';
import 'package:flutter/foundation.dart';

class GrowthProfileRepository {
  static const String boxName = 'education_growth_profile';
  static const String key = 'profile';
  Box<GrowthProfileModel>? _boxCache;

  Future<Box<GrowthProfileModel>> ensureBoxOpen() async {
    if (_boxCache != null && _boxCache!.isOpen) return _boxCache!;
    if (Hive.isBoxOpen(boxName)) {
      _boxCache = Hive.box<GrowthProfileModel>(boxName);
    } else {
      _boxCache = await Hive.openBox<GrowthProfileModel>(boxName);
    }
    return _boxCache!;
  }

  Future<GrowthProfile?> get() async {
    final box = await ensureBoxOpen();
    final model = box.get(key);
    return model?.toEntity();
  }

  Future<void> save(GrowthProfile profile) async {
    final box = await ensureBoxOpen();
    final model = GrowthProfileModel.fromEntity(profile);
    await box.put(key, model);
  }
}
