import 'package:hive_ce/hive.dart';
import 'package:lifeos/features/education/domain/entities/growth_recommendation.dart';
import 'package:lifeos/features/education/data/models/growth_recommendation_model.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';

class GrowthRecommendationRepository {
  static const String boxName = 'education_growth_feed';
  Box<GrowthRecommendationModel>? _boxCache;

  Future<Box<GrowthRecommendationModel>> ensureBoxOpen() async {
    if (_boxCache != null && _boxCache!.isOpen) return _boxCache!;
    if (Hive.isBoxOpen(boxName)) {
      _boxCache = Hive.box<GrowthRecommendationModel>(boxName);
    } else {
      _boxCache = await EncryptedBoxOpener.open<GrowthRecommendationModel>(boxName);
    }
    return _boxCache!;
  }

  Future<List<GrowthRecommendation>> getActiveFeed() async {
    final box = await ensureBoxOpen();
    // Return all items, sort by date desc
    final items = box.values.map((e) => e.toEntity()).toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Future<void> addBatch(List<GrowthRecommendation> items) async {
    final box = await ensureBoxOpen();
    final Map<String, GrowthRecommendationModel> map = {};
    for (var i in items) {
      map[i.id] = GrowthRecommendationModel.fromEntity(i);
    }
    await box.putAll(map);
  }

  Future<void> update(GrowthRecommendation item) async {
    final box = await ensureBoxOpen();
    await box.put(item.id, GrowthRecommendationModel.fromEntity(item));
  }
}
