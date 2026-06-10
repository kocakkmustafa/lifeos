import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/models/health_models.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/nutrition` — Claude Design V2.
///
/// Hero: serif başlık + italic AI line. Kalori/makro özet kartı,
/// öğün timeline'ı, AI koç içgörüsü, analiz uyarısı.
class DietDetailScreen extends ConsumerWidget {
  const DietDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(selectedDateProvider);
    final nutritionAsync = ref.watch(nutritionProgressProvider(date));

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.healthNutritionTopBarLabel,
        sync: SyncStatus.synced,
      ),
      child: nutritionAsync.when(
        data: (data) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(AppLocalizations.of(context)!.healthDailyNutritionHeader,
                style: LifeType.sectionLabel(context)),
            const SizedBox(height: 6),
            Text(AppLocalizations.of(context)!.healthTodaysBalanceTitle,
                style: LifeType.h1(context).copyWith(fontSize: 24)),
            const SizedBox(height: 16),
            _macroSummary(context, data),
            const SizedBox(height: LifeTokens.space5),
            Text(AppLocalizations.of(context)!.healthMealTimelineHeader,
                style: LifeType.sectionLabel(context)),
            const SizedBox(height: 10),
            const TimelineRow(
              time: '08:00',
              title: 'Kahvaltı',
              detail: 'Yulaf & yumurta',
              trailing: '+580 kcal',
            ),
            const TimelineRow(
              time: '12:30',
              title: 'Öğle yemeği',
              detail: 'Tavuk salata',
              trailing: '+640 kcal',
              showBottomBorder: true,
            ),
            const SizedBox(height: LifeTokens.space5),
            const AiCard(
              roleTag: 'AI KOÇ',
              body:
                  '"Aktif gün — akşam karbonhidratı arttır. Kinoa ya da tatlı patates ideal olur."',
            ),
            const SizedBox(height: LifeTokens.space5),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: LifeTokens.accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: LifeTokens.accent.withValues(alpha: 0.30)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      color: LifeTokens.accent, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.healthLowProteinWarning,
                      style: LifeType.body(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(color: LifeTokens.accent),
        ),
        error: (e, _) => Center(
          child: Text('Hata: $e',
              style: LifeType.body(context).copyWith(color: LifeTokens.danger)),
        ),
      ),
    );
  }

  Widget _macroSummary(BuildContext context, NutritionProgressModel data) {
    final progress =
        (data.caloriesConsumed / data.calorieTarget).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context)!.healthMacroCalories,
                  style: LifeType.body(context)),
              Text('${data.caloriesConsumed} / ${data.calorieTarget}',
                  style: LifeType.numCaption(context)
                      .copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              color: LifeTokens.success,
              backgroundColor: LifeTokens.line,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _macroItem(context, AppLocalizations.of(context)!.healthMacroProtein,
                  data.proteinConsumed, data.proteinTarget),
              _macroItem(context, AppLocalizations.of(context)!.healthMacroCarbs,
                  data.carbsConsumed, data.carbsTarget),
              _macroItem(context, AppLocalizations.of(context)!.healthMacroFat,
                  data.fatConsumed, data.fatTarget),
            ],
          ),
        ],
      ),
    );
  }

  Widget _macroItem(
      BuildContext context, String label, int current, int target) {
    return Column(
      children: [
        Text('$current/$target g',
            style: LifeType.numCaption(context)
                .copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(label, style: LifeType.caption(context)),
      ],
    );
  }
}
