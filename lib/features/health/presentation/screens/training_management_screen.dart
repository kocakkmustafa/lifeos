import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/health/presentation/widgets/health_detail_parts.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health_detail.dart';

/// Programın: antrenman programları. Salt-okur liste; kurma/düzeltme/silme
/// sohbette yapılır (LIFE-UI-04).
class TrainingManagementScreen extends ConsumerWidget {
  const TrainingManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(trainingManagementProvider);
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    return HealthProgramScaffold(
      title: l10n.healthTrainingManagementTitle,
      currentRoute: '/health/training/manage',
      isLoading: state.isLoading,
      error: state.error,
      emptyMessage: l10n.healthTrainingEmpty,
      rows: [
        for (final p in state.programs)
          LifeRow(
            title: p.name,
            subtitle:
                '${p.type} · ${p.weeklyFrequency}${l10n.healthTrainingPerWeekShort}',
            value:
                '${p.durationMinutes} ${l10n.healthTrainingMinutesShort}'
                '${p.isActive ? '' : ' · ${s.programPaused}'}',
          ),
      ],
    );
  }
}
