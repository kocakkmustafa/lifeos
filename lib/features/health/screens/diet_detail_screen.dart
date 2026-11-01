import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/domain/services/nutrition_analytics_service.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/widgets/health_log_sheets.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/diet` — günün beslenme özeti.
///
/// v2 L-043: ekran `nutrition` Hive anahtarını okuyordu; o anahtara YAZAN
/// kod yoktu (`healthV2CacheBox.put` çağrılarının tamamı tarandı) → kalıcı
/// boş. Kanonik depo `HealthRepositoryV2.getNutritionRecords` ve toplayıcı
/// `NutritionAnalyticsService.aggregateDay`.
///
/// Hedefler (kalori/makro) kullanıcı ayarından gelir; UYDURULMAZ — hedef
/// yoksa oran çubuğu çizilmez.
class DietDetailScreen extends ConsumerWidget {
  const DietDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final aggregateAsync = ref.watch(dailyNutritionAggregateProvider);
    final recordsAsync = ref.watch(nutritionRecordsProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.healthNutritionTopBarLabel,
        sync: SyncStatus.synced,
        trailing: [
          Tooltip(
            message: l10n.healthLogMealTitle,
            child: InkWell(
              onTap: () => showMealLogSheet(context, ref),
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Icon(
                  Icons.add,
                  size: 20,
                  color: LifePalette.of(context).inkSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
      child: aggregateAsync.when(
        data: (aggregate) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(
              l10n.healthDailyNutritionHeader,
              style: LifeType.sectionLabel(context),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.healthTodaysBalanceTitle,
              style: LifeType.h1(context).copyWith(fontSize: 24),
            ),
            const SizedBox(height: 16),
            if (aggregate.mealCount == 0)
              EmptyState(
                icon: Icons.restaurant_outlined,
                message: l10n.healthNoNutritionYet,
                cta: l10n.healthLogMealTitle,
                onCta: () => showMealLogSheet(context, ref),
              )
            else ...[
              _MacroSummary(aggregate: aggregate),
              const SizedBox(height: LifeTokens.space5),
              Text(
                l10n.healthMealTimelineHeader,
                style: LifeType.sectionLabel(context),
              ),
              const SizedBox(height: 10),
              recordsAsync.when(
                data: (records) => records.isEmpty
                    ? EmptyState(message: l10n.healthNoMealsLogged)
                    : _MealTimeline(records: records),
                loading: () => LinearProgressIndicator(
                  color: LifePalette.of(context).accent,
                  minHeight: 2,
                ),
                error: (e, _) => Text(
                  l10n.genericError,
                  style: LifeType.body(
                    context,
                  ).copyWith(color: LifePalette.of(context).danger),
                ),
              ),
            ],
          ],
        ),
        loading: () => Center(
          child: CircularProgressIndicator(
            color: LifePalette.of(context).accent,
          ),
        ),
        error: (e, _) {
          debugPrint('diet nutrition load failed: $e');
          return Center(
            child: Text(
              l10n.genericError,
              style: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).danger),
            ),
          );
        },
      ),
    );
  }
}

class _MacroSummary extends ConsumerWidget {
  const _MacroSummary({required this.aggregate});
  final DailyNutritionAggregate aggregate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final calorieTarget = ref.watch(calorieTargetProvider);
    final proteinTarget = ref.watch(proteinTargetProvider);
    final carbsTarget = ref.watch(carbsTargetProvider);
    final fatsTarget = ref.watch(fatsTargetProvider);

    final progress = calorieTarget <= 0
        ? null
        : (aggregate.totalCalories / calorieTarget).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.healthMacroCalories, style: LifeType.body(context)),
              Text(
                '${aggregate.totalCalories} / ${calorieTarget.round()}',
                style: LifeType.numCaption(
                  context,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          if (progress != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                color: LifePalette.of(context).success,
                backgroundColor: LifePalette.of(context).line,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _macroItem(
                context,
                l10n.healthMacroProtein,
                aggregate.totalProteinG,
                proteinTarget,
              ),
              _macroItem(
                context,
                l10n.healthMacroCarbs,
                aggregate.totalCarbsG,
                carbsTarget,
              ),
              _macroItem(
                context,
                l10n.healthMacroFat,
                aggregate.totalFatG,
                fatsTarget,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.healthMealsCount(aggregate.mealCount),
            style: LifeType.caption(
              context,
            ).copyWith(color: LifePalette.of(context).inkTertiary),
          ),
        ],
      ),
    );
  }

  Widget _macroItem(
    BuildContext context,
    String label,
    double current,
    double target,
  ) {
    return Column(
      children: [
        Text(
          '${current.round()}/${target.round()} g',
          style: LifeType.numCaption(
            context,
          ).copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 2),
        Text(label, style: LifeType.caption(context)),
      ],
    );
  }
}

class _MealTimeline extends StatelessWidget {
  const _MealTimeline({required this.records});
  final List<NutritionRecord> records;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final sorted = [...records]
      ..sort((a, b) => (a.mealTime ?? a.date).compareTo(b.mealTime ?? b.date));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < sorted.length; i++)
          TimelineRow(
            time: DateFormat.Hm(
              locale,
            ).format(sorted[i].mealTime ?? sorted[i].date),
            title: sorted[i].mealName?.trim().isNotEmpty == true
                ? sorted[i].mealName!
                : _mealTypeLabel(context, sorted[i].mealType),
            showBottomBorder: i == sorted.length - 1,
          ),
      ],
    );
  }

  /// Öğün türü etiketi UI'da çözülür — depoda enum saklanır, dile gömülü
  /// metin YAZILMAZ (L-031 dil sızıntısı dersi).
  static String _mealTypeLabel(BuildContext context, MealType type) {
    final l10n = AppLocalizations.of(context)!;
    return switch (type) {
      MealType.breakfast => l10n.mealBreakfast,
      MealType.lunch => l10n.mealLunch,
      MealType.dinner => l10n.mealDinner,
      MealType.snack => l10n.mealSnack,
      MealType.preworkout => l10n.mealPreWorkout,
      MealType.postworkout => l10n.mealPostWorkout,
    };
  }
}
