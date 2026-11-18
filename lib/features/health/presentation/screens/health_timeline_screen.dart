import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/health/domain/services/preventive_screening_service.dart';
import 'package:lifeos/features/health/presentation/widgets/health_detail_parts.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health_detail.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Sağlık zaman çizelgesi (LIFE-UI-04, Gümüş Erik): önleyici tarama
/// hatırlatmaları ve kilometre taşları. Yalnız okur.
class HealthTimelineScreen extends ConsumerWidget {
  const HealthTimelineScreen({super.key});

  static String _typeLabel(LifeStrings s, HealthMilestoneType t) => switch (t) {
    HealthMilestoneType.labChange => s.milestoneLab,
    HealthMilestoneType.fitnessMilestone => s.milestoneFitness,
    HealthMilestoneType.injury => s.milestoneInjury,
    HealthMilestoneType.weightMilestone => s.milestoneWeight,
    HealthMilestoneType.riskShift => s.milestoneRisk,
    HealthMilestoneType.screeningCompleted => s.milestoneScreening,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final milestonesAsync = ref.watch(healthMilestonesProvider);
    final reminders = ref.watch(preventiveRemindersProvider);
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    final overdue = reminders.where((r) => r.isOverdue).toList();
    final upcoming = reminders.where((r) => !r.isOverdue).take(4).toList();

    LifeRow reminderRow(PreventiveReminder r, bool last) => LifeRow(
      title: r.title,
      subtitle: r.ageRationale.isEmpty ? null : r.ageRationale,
      value: r.nextDue == null ? null : healthShortDate(context, r.nextDue!),
      divider: !last,
    );

    return LifeScreenScaffold(
      title: l10n.healthTimelineScreenTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          if (overdue.isNotEmpty) ...[
            HealthSectionLabel(l10n.healthTimelineDueOverdue),
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (var i = 0; i < overdue.length; i++)
                    reminderRow(overdue[i], i == overdue.length - 1),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (upcoming.isNotEmpty) ...[
            HealthSectionLabel(l10n.healthTimelineUpcoming),
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (var i = 0; i < upcoming.length; i++)
                    reminderRow(upcoming[i], i == upcoming.length - 1),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.healthTimelinePreventiveDisclaimer,
              style: LifeType.caption(context),
            ),
            const SizedBox(height: 16),
          ],
          HealthSectionLabel(l10n.healthTimelineMilestonesHeading),
          milestonesAsync.when(
            data: (milestones) {
              if (milestones.isEmpty) {
                return LifeCard(
                  child: EmptyState(
                    message: l10n.healthTimelineEmpty,
                    icon: Icons.timeline,
                  ),
                );
              }
              return LifeCard(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    for (var i = 0; i < milestones.length; i++)
                      LifeRow(
                        title: milestones[i].description,
                        subtitle: [
                          _typeLabel(s, milestones[i].type),
                          ?milestones[i].details,
                        ].join(' · '),
                        value: healthShortDate(context, milestones[i].date),
                        divider: i < milestones.length - 1,
                      ),
                  ],
                ),
              );
            },
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (_, _) => Text(
              l10n.healthTimelineLoadError,
              style: LifeType.caption(context).copyWith(color: p.danger),
            ),
          ),
          const SizedBox(height: 20),
          LifeChatLink(label: s.chatAdd),
          const HealthNotMedical(),
        ],
      ),
    );
  }
}
