/// The person's own food target for a day: calories and, if they like, the
/// three macros. Each number is there only when the person typed it; the app
/// never proposes one. Kept in the personal meta of the active owner
/// (encrypted box `app_meta_personal`, key [nutritionTargetsKey]).
library;

import 'package:lifeos/core/storage/personal_meta_box.dart';

/// Personal meta key. Value: `{'kcal': int?, 'protein': int?, 'carbs': int?,
/// 'fat': int?}`; a target that is not set is not in the map.
const String nutritionTargetsKey = 'nutrition_targets';

/// The largest number taken: above it is a slip of the finger.
const int kMaxTargetKcal = 20000;
const int kMaxTargetGrams = 2000;

class NutritionTargets {
  const NutritionTargets({this.kcal, this.proteinG, this.carbsG, this.fatG});

  /// What is stored, read back; a value that is no whole number in range
  /// reads as "not set".
  factory NutritionTargets.fromStored(Object? raw) {
    if (raw is! Map) return const NutritionTargets();
    int? n(String key, int max) {
      final v = raw[key];
      return v is int && v > 0 && v <= max ? v : null;
    }

    return NutritionTargets(
      kcal: n('kcal', kMaxTargetKcal),
      proteinG: n('protein', kMaxTargetGrams),
      carbsG: n('carbs', kMaxTargetGrams),
      fatG: n('fat', kMaxTargetGrams),
    );
  }

  final int? kcal;
  final int? proteinG;
  final int? carbsG;
  final int? fatG;

  bool get isEmpty =>
      kcal == null && proteinG == null && carbsG == null && fatG == null;

  Map<String, int> toStored() => {
    'kcal': ?kcal,
    'protein': ?proteinG,
    'carbs': ?carbsG,
    'fat': ?fatG,
  };

  @override
  bool operator ==(Object other) =>
      other is NutritionTargets &&
      other.kcal == kcal &&
      other.proteinG == proteinG &&
      other.carbsG == carbsG &&
      other.fatG == fatG;

  @override
  int get hashCode => Object.hash(kcal, proteinG, carbsG, fatG);
}

abstract final class NutritionTargetsStore {
  static NutritionTargets read({String? scope}) => NutritionTargets.fromStored(
    PersonalMetaBox.read(scope: scope)[nutritionTargetsKey],
  );

  /// Writes the whole target of [scope] (default: the active owner). Throws
  /// and writes nothing while the encrypted box cannot be written.
  static Future<void> write(NutritionTargets targets, {String? scope}) =>
      PersonalMetaBox.write({
        nutritionTargetsKey: targets.toStored(),
      }, scope: scope);
}
