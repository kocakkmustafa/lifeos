import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/health/models/health_models.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';
import 'package:lifeos/features/health/widgets/health_ui04.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health.dart';

/// `/health/medications` — bugünün ilaç programı (Gümüş Erik, UI-04).
/// Yalnız okur: durum "Alındı / Bekliyor" yazısıdır, işaretleme ve ilaç
/// kurma sohbette.
class MedicationDetailScreen extends ConsumerWidget {
  const MedicationDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final date = ref.watch(selectedDateProvider);
    final medsAsync = ref.watch(medicationProvider(date));

    return LifeScreenScaffold(
      title: s.areaMeds,
      showBack: true,
      child: ListView(
        padding: kHealthPadding,
        children: [
          HealthSectionLabel(s.medsToday),
          medsAsync.when(
            data: (meds) {
              if (meds.isEmpty) return HealthNote(s.medsEmpty);
              final supplements = meds
                  .where((m) => m.type == 'supplement')
                  .toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HealthRows(
                    rows: [
                      for (var i = 0; i < meds.length; i++)
                        _row(s, meds[i], i < meds.length - 1),
                    ],
                  ),
                  if (supplements.isNotEmpty) ...[
                    HealthSectionLabel(s.supplementStack),
                    HealthNote(supplements.map((m) => m.name).join(' · ')),
                  ],
                ],
              );
            },
            loading: () => healthLoading(context),
            error: (e, _) {
              debugPrint('medication schedule load failed: $e');
              return HealthNote(s.loadError);
            },
          ),
          HealthFooter(chatLabel: s.chatChange),
        ],
      ),
    );
  }

  LifeRow _row(LifeStrings s, MedicationScheduleModel med, bool divider) =>
      LifeRow(
        title: med.name,
        subtitle: med.dosage.isEmpty ? null : med.dosage,
        value: med.isTaken ? s.taken : s.pending,
        divider: divider,
      );
}
