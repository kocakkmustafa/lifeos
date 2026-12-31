import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/widgets/health_ui04.dart';
import 'package:lifeos/features/health/widgets/nutrition_target_row.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/features/today/domain/providers/journal_food_provider.dart';
import 'package:lifeos/features/today/domain/saved_day_figure_change.dart';
import 'package:lifeos/features/today/presentation/widgets/day_entry_open.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health.dart';
import 'package:lifeos/shared/widgets/saved_record_actions.dart';

/// `healthPillMacros` parametreleri yer tutucu adı sırasıyla üretilir:
/// carbs, fat, protein. Depo alanları bu adlara bağlı kalır.
String healthPillMacroDetail(AppLocalizations l10n, NutritionRecord record) =>
    l10n.healthPillMacros(
      record.carbsG.round(),
      record.fatG.round(),
      record.proteinG.round(),
    );

/// `/health/nutrition` — günün beslenme özeti (Gümüş Erik, UI-04).
/// Yalnız okur: toplam `dailyNutritionAggregateProvider`, öğünler
/// `nutritionRecordsProvider`. Hedef yoksa oran çubuğu çizilmez; hedefi kişi
/// [NutritionTargetRow] ile kendisi koyar. Sohbetin
/// yazdığı kalori/makro bu kaynakları henüz beslemez (UI-08); bu yüzden
/// bağlantı "Sohbette sor". L2-080: what the AI journal saved is listed below,
/// not summed up, so that it can be corrected and deleted.
class DietDetailScreen extends ConsumerWidget {
  const DietDetailScreen({super.key});

  static String _grams(double amount, double? target) =>
      target == null || target <= 0
      ? '${amount.round()} g'
      : '${amount.round()}/${target.round()} g';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final aggregateAsync = ref.watch(dailyNutritionAggregateProvider);
    final recordsAsync = ref.watch(nutritionRecordsProvider);
    final calorieTarget = ref.watch(calorieTargetProvider);
    final proteinTarget = ref.watch(proteinTargetProvider);
    final carbsTarget = ref.watch(carbsTargetProvider);
    final fatsTarget = ref.watch(fatsTargetProvider);

    return LifeScreenScaffold(
      title: s.areaNutrition,
      showBack: true,
      child: ListView(
        padding: kHealthPadding,
        children: [
          aggregateAsync.when(
            data: (a) {
              if (a.mealCount == 0) return HealthNote(s.nutritionEmpty);
              return LifeHeroCard(
                label: s.nutritionToday,
                value: '${a.totalCalories}',
                caption: calorieTarget != null && calorieTarget > 0
                    ? '${s.calories} · ${s.caloriesOfTarget(calorieTarget.round())}'
                    : s.calories,
                progress: calorieTarget == null || calorieTarget <= 0
                    ? null
                    : (a.totalCalories / calorieTarget).clamp(0.0, 1.0),
                stats: [
                  LifeHeroStat(
                    s.protein,
                    _grams(a.totalProteinG, proteinTarget),
                  ),
                  LifeHeroStat(s.carbs, _grams(a.totalCarbsG, carbsTarget)),
                  LifeHeroStat(s.fat, _grams(a.totalFatG, fatsTarget)),
                ],
              );
            },
            loading: () => healthLoading(context),
            error: (_, _) => HealthNote(s.loadError),
          ),
          if (aggregateAsync.value?.mealCount case final n? when n > 0) ...[
            HealthSectionLabel(s.meals),
            recordsAsync.when(
              data: (records) => records.isEmpty
                  ? HealthNote(s.nutritionEmpty)
                  : _MealList(records: records),
              loading: () => healthLoading(context),
              error: (_, _) => HealthNote(s.loadError),
            ),
          ],
          const SizedBox(height: 12),
          const NutritionTargetRow(),
          const _JournalFood(),
          HealthFooter(chatLabel: s.chatAsk),
        ],
      ),
    );
  }
}

/// The numbers the AI journal saved, each opened by a tap.
class _JournalFood extends ConsumerWidget {
  const _JournalFood();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    // Never the last account's numbers while the new ones are read.
    final owner = OwnerAtWrite.now().ownerRef;
    final all = [
      for (final f in ref.watch(journalFoodProvider).value ?? <DayFigure>[])
        if (f.ownerRef == owner) f,
    ];
    // Taken now: the row can be gone when the question is answered.
    final change = ref.watch(savedDayFigureChangeProvider);
    if (all.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HealthSectionLabel(AppLocalizations.of(context)!.nehirAiJournal),
        HealthRows(
          rows: [
            for (final f in all)
              () {
                final (name, unit) = switch (f.figure) {
                  HealthDayFigure.calories => (s.calories, 'kcal'),
                  HealthDayFigure.protein => (s.protein, 'g'),
                  HealthDayFigure.carbs => (s.carbs, 'g'),
                  _ => (s.fat, 'g'),
                };
                final date = DateTime.tryParse(f.date);
                final day = date == null ? f.date : dayEntryDate(context, date);
                return LifeRow(
                  key: Key('journal_food_${f.date}_${f.figure.name}'),
                  title: name,
                  subtitle: day,
                  value: '${f.value} $unit',
                  divider: f != all.last,
                  onTap: () => openSavedRecord(
                    context,
                    SavedRecordActions(
                      title: '$day · $name · ${f.value} $unit',
                      value: f.value.toDouble(),
                      unit: unit,
                      correct: (v) => change.correct(f, v),
                      delete: () => change.delete(f),
                    ),
                  ),
                );
              }(),
          ],
        ),
      ],
    );
  }
}

class _MealList extends StatelessWidget {
  const _MealList({required this.records});
  final List<NutritionRecord> records;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final sorted = [...records]
      ..sort((a, b) => (a.mealTime ?? a.date).compareTo(b.mealTime ?? b.date));
    return HealthRows(
      rows: [
        for (var i = 0; i < sorted.length; i++)
          LifeRow(
            title: sorted[i].mealName?.trim().isNotEmpty == true
                ? sorted[i].mealName!
                : _mealTypeLabel(l10n, sorted[i].mealType),
            subtitle:
                '${DateFormat.Hm(locale).format(sorted[i].mealTime ?? sorted[i].date)} · ${healthPillMacroDetail(l10n, sorted[i])}',
            value: '${sorted[i].calories} kcal',
            divider: i < sorted.length - 1,
          ),
      ],
    );
  }

  /// Öğün türü etiketi UI'da çözülür; depoda enum saklanır.
  static String _mealTypeLabel(AppLocalizations l10n, MealType type) =>
      switch (type) {
        MealType.breakfast => l10n.mealBreakfast,
        MealType.lunch => l10n.mealLunch,
        MealType.dinner => l10n.mealDinner,
        MealType.snack => l10n.mealSnack,
        MealType.preworkout => l10n.mealPreWorkout,
        MealType.postworkout => l10n.mealPostWorkout,
      };
}
