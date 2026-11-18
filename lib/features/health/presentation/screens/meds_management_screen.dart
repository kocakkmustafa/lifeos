import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/health/presentation/widgets/health_detail_parts.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health_detail.dart';

/// Programın: ilaç ve takviyeler. Salt-okur liste; ekleme/düzeltme/silme
/// sohbette yapılır (LIFE-UI-04). Alım işaretleme yalnız Bugün'dedir.
class MedsManagementScreen extends ConsumerWidget {
  const MedsManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(medsManagementProvider);
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    return HealthProgramScaffold(
      title: l10n.healthMedsManagementTitle,
      currentRoute: '/health/meds/manage',
      isLoading: state.isLoading,
      error: state.error,
      emptyMessage: l10n.healthMedsEmpty,
      rows: [
        for (final m in state.items)
          LifeRow(
            title: m.name,
            subtitle:
                '${m.type == 'supplement' ? l10n.healthMedsTypeSupplement : l10n.healthMedsTypeMedication}'
                ' · ${m.frequency == 'weekly' ? l10n.healthMedsFrequencyWeekly : l10n.healthMedsFrequencyDaily}',
            value: m.isActive ? m.dose : '${m.dose} · ${s.programPaused}',
          ),
      ],
    );
  }
}
