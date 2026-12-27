import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/storage/owned_records_provider.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/features/today/domain/providers/ai_sleep_provider.dart';
import 'package:lifeos/features/today/domain/saved_day_figure_change.dart';

/// L2-080: the food numbers the AI journal saved, newest day first (the last
/// 40 days with a health row). Empty when there are none or they can not be
/// read.
final journalFoodProvider = FutureProvider.autoDispose<List<DayFigure>>((
  ref,
) async {
  // Another person's rows are old then.
  ref.watch(ownedRecordsProvider);
  // Read again when a sentence to the AI was saved: its writers renew this.
  ref.watch(aiSleepMinutesProvider);
  final owner = OwnerAtWrite.now().ownerRef;
  try {
    final logs = await ref
        .watch(healthReadRepositoryProvider)
        .getHealthDailyLogsPaginated(limit: 40);
    return [
      for (final l in logs)
        for (final (figure, value) in [
          (HealthDayFigure.calories, l.caloriesConsumed),
          (HealthDayFigure.protein, l.protein),
          (HealthDayFigure.carbs, l.carbs),
          (HealthDayFigure.fat, l.fats),
        ])
          if (value > 0) DayFigure(owner, l.date, figure, value),
    ];
  } on Object {
    return const [];
  }
});

/// L2-080: corrects or deletes one of them. The container is told, not the
/// screen: the undo may come after it was left.
final savedDayFigureChangeProvider = Provider<SavedDayFigureChange>(
  (ref) => SavedDayFigureChange(
    ref.watch(appDatabaseProvider),
    changed: () => ref.invalidate(journalFoodProvider),
  ),
);
