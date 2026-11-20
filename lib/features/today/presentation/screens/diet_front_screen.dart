import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/today_viewmodels_provider.dart';
import 'package:lifeos/features/today/presentation/widgets/health_front_page.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_saglik.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Bugün > Sağlık > Beslenme (LIFE-UI-04). Ekran yalnız gösterir: alınan
/// kalori ve öğünler. Yemek işaretleme / özel yemek ekleme sohbette.
class DietFrontScreen extends ConsumerWidget {
  const DietFrontScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final date = ref.watch(todayDateProvider);
    final vm = ref.watch(dietFrontVMProvider(date));

    return HealthFrontPage(
      title: l10n.todayDietTitle,
      children: [
        LifeHeroCard(
          label: s.caloriesIn,
          value:
              '${lifeGrouped(vm.consumedKcal)} / '
              '${lifeGrouped(vm.targetKcal)} ${s.kcalUnit}',
          caption: l10n.todayDietRemainingKcal(vm.remainingKcal),
          progress: vm.progress.clamp(0.0, 1.0),
        ),
        if (vm.mealGroups.isEmpty)
          LifeCard(child: Text(s.mealsEmpty, style: LifeType.body(context)))
        else
          for (final group in vm.mealGroups)
            LifeCard(
              title:
                  '${group.mealName} · ${group.eatenKcal} / '
                  '${group.totalKcal} ${s.kcalUnit}',
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Column(
                children: [
                  for (final item in group.items)
                    HealthKvRow(
                      title: item.foodName,
                      subtitle: item.isEaten ? s.done : null,
                      value: '${item.kcal} ${s.kcalUnit}',
                      divider: item != group.items.last,
                    ),
                ],
              ),
            ),
      ],
    );
  }
}
