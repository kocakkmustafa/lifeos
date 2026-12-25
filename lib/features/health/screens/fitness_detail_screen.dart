import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/features/health/providers/health_detail_providers.dart';
import 'package:lifeos/features/health/widgets/health_ui04.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/life_format.dart';

/// `/health/workout` — antrenman + vücut kompozisyonu (Gümüş Erik, UI-04).
/// Yalnız okur: seanslar `trainingEntriesProvider`, vücut verisi
/// `bodyCompositionSnapshotProvider`. Kayıt ekleme sohbette.
class FitnessDetailScreen extends ConsumerWidget {
  const FitnessDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final trainingAsync = ref.watch(trainingEntriesProvider);
    final bodyAsync = ref.watch(bodyCompositionSnapshotProvider);

    return LifeScreenScaffold(
      title: s.areaTraining,
      showBack: true,
      child: ListView(
        padding: kHealthPadding,
        children: [
          HealthSectionLabel(s.trainingSessions),
          trainingAsync.when(
            data: (entries) {
              if (entries.isEmpty) return HealthNote(s.trainingEmpty);
              var total = 0;
              for (final e in entries) {
                total += e.durationMinutes;
              }
              final shown = entries.take(10).toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.healthTrainingSessionsCount(entries.length, total),
                    style: LifeType.caption(context),
                  ),
                  const SizedBox(height: 8),
                  HealthRows(
                    rows: [
                      for (var i = 0; i < shown.length; i++)
                        LifeRow(
                          title: shown[i].title.isNotEmpty
                              ? shown[i].title
                              : (shown[i].isCardio
                                    ? l10n.healthTrainingTypeCardio
                                    : l10n.healthTrainingTypeStrength),
                          subtitle: DateFormat.MMMd(
                            locale,
                          ).format(shown[i].date),
                          value: l10n.unitMinutesShort(
                            '${shown[i].durationMinutes}',
                          ),
                          divider: i < shown.length - 1,
                        ),
                    ],
                  ),
                ],
              );
            },
            loading: () => healthLoading(context),
            error: (_, _) => HealthNote(s.loadError),
          ),
          HealthSectionLabel(s.bodyComposition),
          bodyAsync.when(
            data: (snapshot) {
              if (!snapshot.hasData) return HealthNote(s.bodyEmpty);
              final decimal = NumberFormat.decimalPattern(locale)
                ..maximumFractionDigits = 1;
              final m = snapshot.measurement;
              final stats = <(String, String)>[
                if (snapshot.weightKg != null)
                  (
                    l10n.healthStatWeight,
                    '${decimal.format(snapshot.weightKg)} kg',
                  ),
                if (snapshot.bodyFatPct != null)
                  (
                    l10n.healthStatFat,
                    lifePercent(snapshot.bodyFatPct!, fractionDigits: 1),
                  ),
                if (m?.waistCm != null)
                  (l10n.healthMeasureWaist, '${decimal.format(m!.waistCm)} cm'),
                if (m?.hipsCm != null)
                  (l10n.healthMeasureHip, '${decimal.format(m!.hipsCm)} cm'),
                if (m?.chestCm != null)
                  (l10n.healthMeasureChest, '${decimal.format(m!.chestCm)} cm'),
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HealthRows(
                    rows: [
                      for (var i = 0; i < stats.length; i++)
                        LifeRow(
                          title: stats[i].$1,
                          value: stats[i].$2,
                          divider: true,
                        ),
                      LifeRow(
                        title: s.seeAll,
                        divider: false,
                        onTap: () => context.push('/health/body-measurements'),
                      ),
                    ],
                  ),
                  if (m != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.healthBodyCompLatest(
                        DateFormat.yMMMd(locale).format(m.date),
                      ),
                      style: LifeType.caption(context),
                    ),
                  ],
                ],
              );
            },
            loading: () => healthLoading(context),
            error: (_, _) => HealthNote(s.loadError),
          ),
          HealthFooter(chatLabel: s.chatAsk),
        ],
      ),
    );
  }
}
