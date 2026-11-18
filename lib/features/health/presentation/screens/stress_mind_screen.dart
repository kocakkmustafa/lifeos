import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/health/presentation/widgets/health_detail_parts.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/providers/health_viewmodels_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health_detail.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Stres ve zihin (LIFE-UI-04, Gümüş Erik). Salt-okur: mevcut PSS-10 sonucu,
/// günlük stres özeti, nefes oturumları ve ruh hâli sayısı gösterilir.
/// Anket, günlük stres ve nefes sayacı girişi ekrandan kalktı; sohbette
/// yanıtlanır / eklenir.
class StressMindScreen extends ConsumerWidget {
  const StressMindScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final vm = ref.watch(stressAnalyticsVMProvider);
    final moodAsync = ref.watch(moodRecordsProvider);
    final pss = vm.pss10;

    return LifeScreenScaffold(
      title: l10n.healthStressScreenTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          LifeCard(
            title: l10n.healthStressPss10Title,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (pss != null) ...[
                  Text(
                    l10n.healthStressPss10LatestScore(pss.totalScore),
                    style: LifeType.h2(context),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.healthPss10ResultDisclaimer,
                    style: LifeType.caption(context),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.healthStressPss10Completed(
                      '${pss.date.day}/${pss.date.month}/${pss.date.year}',
                    ),
                    style: LifeType.caption(context),
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  l10n.healthPss10CollectionPaused,
                  style: LifeType.caption(context),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.healthStressPss10Citation,
                  style: LifeType.caption(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          LifeChatLink(label: s.chatReply),
          const SizedBox(height: 16),
          HealthSectionLabel(l10n.healthStressDailyLogTitle),
          LifeCard(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: LifeRow(
              title: vm.dailyStressHistory.isEmpty
                  ? s.stressDailyEmpty
                  : l10n.healthStressDailySummary(
                      vm.dailyStressHistory.length,
                      l10n.healthStressAverage(vm.averageStressText),
                    ),
              divider: false,
            ),
          ),
          const SizedBox(height: 16),
          HealthSectionLabel(l10n.healthStressBreathworkTitle),
          LifeCard(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                LifeRow(
                  title: l10n.healthStressBreathworkSessions(
                    vm.breathworkSessions,
                  ),
                  subtitle: l10n.healthStressBreathworkNote,
                  divider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          HealthSectionLabel(l10n.healthStressMoodTitle),
          LifeCard(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: moodAsync.when(
              data: (moods) => LifeRow(
                title: moods.isEmpty
                    ? l10n.healthStressMoodEmpty
                    : l10n.healthStressMoodCount(moods.length),
                divider: false,
              ),
              loading: () => const LifeRow(title: '…', divider: false),
              error: (_, _) =>
                  LifeRow(title: l10n.healthStressMoodEmpty, divider: false),
            ),
          ),
          const SizedBox(height: 16),
          LifeInsightCard(
            tag: s.patternsTag,
            text: l10n.healthStressCorrelationEmpty,
            footer: Text(s.correlationNote, style: LifeType.caption(context)),
          ),
          const HealthNotMedical(),
        ],
      ),
    );
  }
}
