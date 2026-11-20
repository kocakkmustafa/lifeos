import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/health/presentation/widgets/health_detail_parts.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health_detail.dart';

/// Programın: günlük ve haftalık rutinler. Salt-okur liste; rutin kurma,
/// düzeltme ve silme sohbette yapılır. Tamamlama yalnız Bugün'dedir.
class RoutineManagementScreen extends ConsumerWidget {
  const RoutineManagementScreen({super.key});

  static String _category(AppLocalizations l10n, String c) => switch (c) {
    'mindset' => l10n.healthRoutineCategoryMindset,
    'mobility' => l10n.healthRoutineCategoryMobility,
    'recovery' => l10n.healthRoutineCategoryRecovery,
    _ => l10n.healthRoutineCategoryHealth,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(routineManagementProvider);
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    return HealthProgramScaffold(
      title: l10n.healthRoutinesManagementTitle,
      currentRoute: '/health/routines/manage',
      isLoading: state.isLoading,
      error: state.error,
      emptyMessage: l10n.healthRoutineEmpty,
      rows: [
        for (final r in state.routines)
          LifeRow(
            title: r.name,
            subtitle:
                '${r.type == 'weekly' ? l10n.healthRoutineTypeWeekly : l10n.healthRoutineTypeDaily}'
                ' · ${_category(l10n, r.category)}',
            value: r.isActive ? s.programActive : s.programPaused,
          ),
      ],
    );
  }
}
