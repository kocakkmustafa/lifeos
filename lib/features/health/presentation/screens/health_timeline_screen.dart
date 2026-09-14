import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/features/health/domain/services/preventive_screening_service.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

/// Health Trajectory Timeline — Lifetime view of health milestones.
///
/// Shows a scrollable vertical timeline of:
/// - Lab marker shifts
/// - Fitness milestones
/// - Injury events
/// - Weight change thresholds
/// - Risk category transitions
/// - Screening completions
///
/// Premium-only feature.
class HealthTimelineScreen extends ConsumerWidget {
  const HealthTimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final milestonesAsync = ref.watch(healthMilestonesProvider);
    final reminders = ref.watch(preventiveRemindersProvider);

    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      appBar: AppBar(
        title: Text(
          l10n.healthTimelineScreenTitle,
          style: TextStyle(
            color: LifePalette.of(context).inkPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: LifePalette.of(context).bgPrimary,
        scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: IconThemeData(
          color: LifePalette.of(context).inkPrimary,
          size: 18,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Preventive Screening Reminders
            _ScreeningRemindersCard(reminders: reminders),
            const SizedBox(height: 16),

            // Timeline
            Text(
              l10n.healthTimelineMilestonesHeading,
              style: TextStyle(
                color: LifePalette.of(context).inkPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            milestonesAsync.when(
              data: (milestones) {
                if (milestones.isEmpty) {
                  return EmptyState(
                    message: l10n.healthTimelineEmpty,
                    icon: Icons.timeline,
                  );
                }
                return Column(
                  children: milestones
                      .map((m) => _TimelineEntry(event: m))
                      .toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Text(
                l10n.healthTimelineLoadError,
                style: TextStyle(color: LifePalette.of(context).danger),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScreeningRemindersCard extends StatelessWidget {
  final List<PreventiveReminder> reminders;
  const _ScreeningRemindersCard({required this.reminders});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final overdue = reminders.where((r) => r.isOverdue).toList();
    final upcoming = reminders.where((r) => !r.isOverdue).toList();

    return GlassHealthCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassCardHeader(
            title: l10n.healthTimelinePreventiveTitle,
            icon: Icons.event_note,
            accentColor: LifePalette.of(context).success,
          ),
          const SizedBox(height: 12),
          if (overdue.isNotEmpty) ...[
            Text(
              l10n.healthTimelineDueOverdue,
              style: TextStyle(
                color: LifePalette.of(context).danger,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            ...overdue.map((r) => _ReminderTile(reminder: r, isOverdue: true)),
            const SizedBox(height: 10),
          ],
          if (upcoming.isNotEmpty) ...[
            Text(
              l10n.healthTimelineUpcoming,
              style: TextStyle(
                color: LifePalette.of(context).success,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            ...upcoming
                .take(4)
                .map((r) => _ReminderTile(reminder: r, isOverdue: false)),
          ],
          const SizedBox(height: 6),
          Text(
            l10n.healthTimelinePreventiveDisclaimer,
            style: TextStyle(
              color: LifePalette.of(context).inkTertiary,
              fontSize: 8,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  final PreventiveReminder reminder;
  final bool isOverdue;
  const _ReminderTile({required this.reminder, required this.isOverdue});

  @override
  Widget build(BuildContext context) {
    final color = isOverdue
        ? LifePalette.of(context).danger
        : LifePalette.of(context).success;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Icon(
              isOverdue ? Icons.warning_amber : Icons.check_circle_outline,
              color: color,
              size: 16,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reminder.title,
                    style: TextStyle(
                      color: LifePalette.of(context).inkPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    reminder.ageRationale,
                    style: TextStyle(
                      color: LifePalette.of(context).inkSecondary,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
            if (reminder.nextDue != null)
              Text(
                _formatDate(reminder.nextDue!),
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}';
}

class _TimelineEntry extends StatelessWidget {
  final HealthMilestoneEvent event;
  const _TimelineEntry({required this.event});

  @override
  Widget build(BuildContext context) {
    final color = _typeColor(context, event.type);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Timeline line + dot
            SizedBox(
              width: 30,
              child: Column(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: 2),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      width: 2,
                      color: LifePalette.of(context).line,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Content
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withValues(alpha: 0.1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(_typeIcon(event.type), color: color, size: 14),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            event.description,
                            style: TextStyle(
                              color: LifePalette.of(context).inkPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${event.date.day}/${event.date.month}/${event.date.year}',
                      style: TextStyle(
                        color: LifePalette.of(context).inkTertiary,
                        fontSize: 9,
                      ),
                    ),
                    if (event.details != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        event.details!,
                        style: TextStyle(
                          color: LifePalette.of(context).inkSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _typeColor(BuildContext context, HealthMilestoneType type) {
    switch (type) {
      case HealthMilestoneType.labChange:
        return LifePalette.of(context).accent;
      case HealthMilestoneType.fitnessMilestone:
        return LifePalette.of(context).success;
      case HealthMilestoneType.injury:
        return LifePalette.of(context).danger;
      case HealthMilestoneType.weightMilestone:
        return LifePalette.of(context).warning;
      case HealthMilestoneType.riskShift:
        return LifePalette.of(context).accent;
      case HealthMilestoneType.screeningCompleted:
        return LifePalette.of(context).success;
    }
  }

  IconData _typeIcon(HealthMilestoneType type) {
    switch (type) {
      case HealthMilestoneType.labChange:
        return Icons.science;
      case HealthMilestoneType.fitnessMilestone:
        return Icons.emoji_events;
      case HealthMilestoneType.injury:
        return Icons.healing;
      case HealthMilestoneType.weightMilestone:
        return Icons.monitor_weight;
      case HealthMilestoneType.riskShift:
        return Icons.trending_up;
      case HealthMilestoneType.screeningCompleted:
        return Icons.event_available;
    }
  }
}
