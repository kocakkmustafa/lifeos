import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/health/presentation/widgets/health_detail_parts.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health_detail.dart';

/// Programın: beslenme planları. Salt-okur liste; kurma/düzeltme/silme
/// sohbette yapılır. Öğün kaydı yalnız Bugün'dedir (LIFE-UI-04).
class NutritionManagementScreen extends ConsumerWidget {
  const NutritionManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(nutritionManagementProvider);
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    return HealthProgramScaffold(
      title: l10n.healthNutritionLabTitle,
      currentRoute: '/health/nutrition/manage',
      isLoading: state.isLoading,
      error: state.error,
      emptyMessage: l10n.healthNutritionEmpty,
      rows: [
        for (final p in state.plans)
          LifeRow(
            title: p.name,
            subtitle:
                'P ${p.proteinG.toInt()}g · C ${p.carbsG.toInt()}g · F ${p.fatsG.toInt()}g',
            value:
                '${p.targetCalories.toInt()} ${l10n.healthNutritionKcalShort}'
                '${p.isActive ? '' : ' · ${s.programPaused}'}',
          ),
      ],
    );
  }
}
