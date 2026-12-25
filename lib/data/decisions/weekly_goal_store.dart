/// L2-224d — what the owner chose to watch week by week, stored per owner
/// in the personal meta of the owner's scope (encrypted box
/// `app_meta_personal`). Only names of the app's closed list are kept;
/// absent, unreadable or a closed box all mean nothing chosen.
library;

import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/decisions/weekly_support.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';

/// Personal meta key. Value: a list of goal names of [kWeeklyGoals].
const String weeklyGoalsKey = 'weekly_goals';

class WeeklyGoalStore {
  const WeeklyGoalStore({
    this.read = PersonalMetaBox.read,
    this.write = PersonalMetaBox.write,
    this.isOpen = _boxOpen,
  });

  /// [PersonalMetaBox.read]; tests give their own.
  final Map<String, dynamic> Function({String? scope}) read;

  /// [PersonalMetaBox.write]; tests give their own.
  final Future<void> Function(Map<String, dynamic> data, {String? scope}) write;

  /// Whether the box is open; closed = nothing chosen.
  final bool Function() isOpen;

  static bool _boxOpen() => Hive.isBoxOpen(PersonalMetaBox.boxName);

  /// The goals the owner of [scope] chose, in the order of [kWeeklyGoals].
  /// Never throws.
  List<String> chosen({required String scope}) {
    try {
      if (!isOpen()) return const [];
      final raw = read(scope: scope)[weeklyGoalsKey];
      if (raw is! List) return const [];
      return [
        for (final g in kWeeklyGoals)
          if (raw.contains(g)) g,
      ];
    } catch (_) {
      return const [];
    }
  }

  /// Keeps [goals] (only names of the closed list) for the owner of [scope].
  /// [PersonalMetaBox.write] opens the encrypted box itself and throws
  /// (nothing kept) without its key.
  Future<void> choose(List<String> goals, {required String scope}) async {
    await write({
      weeklyGoalsKey: [
        for (final g in kWeeklyGoals)
          if (goals.contains(g)) g,
      ],
    }, scope: scope);
  }
}
