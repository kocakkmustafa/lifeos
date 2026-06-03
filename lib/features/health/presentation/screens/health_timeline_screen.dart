import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/l10n/app_localizations.dart';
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

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.healthTimelineScreenTitle,
            style: const TextStyle(color: Color(0xFF1F1E1B), fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFFFAF9F6), scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1F1E1B), size: 18),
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
              'Health Milestones',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 16,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            milestonesAsync.when(
              data: (milestones) {
                if (milestones.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        'No milestones yet. Continue tracking to build your health timeline.',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return Column(
                  children:
                      milestones.map((m) => _TimelineEntry(event: m)).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Text('Error loading timeline',
                  style: TextStyle(color: Color(0xFFA84A3A))),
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
    final overdue = reminders.where((r) => r.isOverdue).toList();
    final upcoming = reminders.where((r) => !r.isOverdue).toList();

    return GlassHealthCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassCardHeader(
            title: 'Preventive Screenings',
            icon: Icons.event_note,
            accentColor: Color(0xFF6B8E5A),
          ),
          const SizedBox(height: 12),
          if (overdue.isNotEmpty) ...[
            Text(
              'Due / Overdue',
              style: TextStyle(
                  color: const Color(0xFFA84A3A).withValues(alpha: 0.8),
                  fontSize: 11,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            ...overdue.map((r) => _ReminderTile(reminder: r, isOverdue: true)),
            const SizedBox(height: 10),
          ],
          if (upcoming.isNotEmpty) ...[
            Text(
              'Upcoming',
              style: TextStyle(
                  color: const Color(0xFF6B8E5A).withValues(alpha: 0.8),
                  fontSize: 11,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            ...upcoming
                .take(4)
                .map((r) => _ReminderTile(reminder: r, isOverdue: false)),
          ],
          const SizedBox(height: 6),
          Text(
            'General health awareness reminders. '
            'Consult your healthcare provider for personalized recommendations.',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.25),
                fontSize: 8,
                fontStyle: FontStyle.italic),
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
    final color = isOverdue ? const Color(0xFFA84A3A) : const Color(0xFF6B8E5A);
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
                  Text(reminder.title,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                  Text(
                    reminder.ageRationale,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.4),
                        fontSize: 9),
                  ),
                ],
              ),
            ),
            if (reminder.nextDue != null)
              Text(
                _formatDate(reminder.nextDue!),
                style: TextStyle(
                    color: color, fontSize: 10, fontWeight: FontWeight.w600),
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
    final color = _typeColor(event.type);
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
                      color: Colors.white.withValues(alpha: 0.06),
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
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 12,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${event.date.day}/${event.date.month}/${event.date.year}',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.3),
                          fontSize: 9),
                    ),
                    if (event.details != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        event.details!,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 10),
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

  Color _typeColor(HealthMilestoneType type) {
    switch (type) {
      case HealthMilestoneType.labChange:
        return const Color(0xFFC86B3C);
      case HealthMilestoneType.fitnessMilestone:
        return const Color(0xFF6B8E5A);
      case HealthMilestoneType.injury:
        return const Color(0xFFA84A3A);
      case HealthMilestoneType.weightMilestone:
        return const Color(0xFFB88A3E);
      case HealthMilestoneType.riskShift:
        return const Color(0xFFC86B3C);
      case HealthMilestoneType.screeningCompleted:
        return const Color(0xFF6B8E5A);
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
