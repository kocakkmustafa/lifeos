import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/home/domain/aggregators/strategic_aggregator.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/module_empty_state.dart';

/// EducationScreen — Birebir Stitch implementation.
///
/// Two layouts switched by [Brightness]:
///   - Dark  → Night Pulse "KNOWLEDGE STREAM" (rose-neon on pure black)
///   - Light → LUMINA "Learning Flow is Optimal" (deep purple on soft surface)
///
/// Live data is sourced from [strategicSummaryProvider]
/// (`summary.education`). All taps route through GoRouter.
class EducationScreen extends ConsumerWidget {
  const EducationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final summaryAsync = ref.watch(strategicSummaryProvider);

    return Container(
      decoration: isDark
          ? const BoxDecoration(color: Color(0xFF000000))
          : GlassTheme.lightBackgroundGradientDecoration,
      child: SafeArea(
        bottom: false,
        child: summaryAsync.when(
          loading: () => Center(
            child: CircularProgressIndicator(
              color: isDark
                  ? const Color(0xFFFFB3B5)
                  : GlassTheme.lightPrimary,
              strokeWidth: 2,
            ),
          ),
          error: (_, __) => ModuleEmptyState(
            icon: Icons.school_outlined,
            title: 'Eğitim paneli yüklenemedi',
            subtitle:
                'Veriler yüklenirken bir sorun oluştu. Lütfen tekrar deneyin.',
            ctaLabel: 'Tekrar Dene',
            accentColor: isDark
                ? const Color(0xFFFFB3B5)
                : GlassTheme.lightPrimary,
            onCtaTap: () => ref.invalidate(strategicSummaryProvider),
          ),
          data: (summary) => isDark
              ? _NightPulseEducation(education: summary.education)
              : _LuminaEducation(education: summary.education),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  NIGHT PULSE  —  dark "KNOWLEDGE STREAM"
// ─────────────────────────────────────────────────────────────────────────────
class _NightPulseEducation extends StatelessWidget {
  final EducationModuleData education;
  const _NightPulseEducation({required this.education});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _NightPulseAppBar(),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: _NightPulseHero(education: education),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
            child: _NightPulseWeeklyChart(
              dailyHours: education.weeklyStudyHoursGraph,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _NightPulseCourseProgress(education: education),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _NightPulseSchedule(schedule: education.weeklySchedule),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _NightPulseTopTasks(tasks: education.topTasks),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _NightPulseAiStream(
              suggestions: education.aiSuggestions,
              insight: education.insight,
            ),
          ),
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 140)),
      ],
    );
  }
}

class _NightPulseAppBar extends SliverPersistentHeaderDelegate {
  @override
  double get minExtent => 64;
  @override
  double get maxExtent => 64;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 64,
          color: Colors.black.withValues(alpha: 0.8),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.psychology_outlined,
                      color: Color(0xFFFFB3B5), size: 24),
                  const SizedBox(width: 12),
                  Text(
                    'KNOWLEDGE_STREAM',
                    style: GlassTheme.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFFFB3B5),
                      letterSpacing: 2.5,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => context.push('/settings'),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFFFB3B5).withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: const Icon(Icons.tune,
                      color: Color(0xFFFFB3B5), size: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      false;
}

class _NightPulseHero extends StatelessWidget {
  final EducationModuleData education;
  const _NightPulseHero({required this.education});

  static const Color _accent = Color(0xFFFFB3B5);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // NEURAL SYNC pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: GlassTheme.pillDecoration(border: _accent),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _accent,
                  boxShadow: [
                    BoxShadow(
                      color: _accent.withValues(alpha: 0.8),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'NEURAL SYNC',
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.textSecondary,
                  letterSpacing: 2.0,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        RichText(
          text: TextSpan(
            style: GlassTheme.manrope(
              fontSize: 56,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -2.5,
              height: 0.95,
            ),
            children: [
              const TextSpan(text: 'STUDY\n'),
              TextSpan(
                text: 'STREAM',
                style: GlassTheme.manrope(
                  fontSize: 56,
                  fontWeight: FontWeight.w900,
                  color: _accent,
                  letterSpacing: -2.5,
                  height: 0.95,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Weekly hours + streak glass widget
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1F1F1F),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0x0DFFFFFF), width: 1),
            boxShadow: [
              BoxShadow(
                color: _accent.withValues(alpha: 0.15),
                blurRadius: 32,
              ),
            ],
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'WEEKLY HOURS',
                    style: GlassTheme.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: GlassTheme.textSecondary,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        education.weeklyHours.toStringAsFixed(1),
                        style: GlassTheme.manrope(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'H',
                        style: GlassTheme.manrope(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: GlassTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Container(
                width: 1.5,
                height: 48,
                color: const Color(0x33C4C9AC),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CONSISTENCY',
                      style: GlassTheme.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _accent,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        const Icon(Icons.local_fire_department,
                            color: _accent, size: 22),
                        const SizedBox(width: 4),
                        Text(
                          '${education.consistencyStreak}',
                          style: GlassTheme.manrope(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'DAYS',
                          style: GlassTheme.manrope(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: GlassTheme.textSecondary,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NightPulseWeeklyChart extends StatelessWidget {
  final List<double> dailyHours;
  const _NightPulseWeeklyChart({required this.dailyHours});

  static const Color _accent = Color(0xFFFFB3B5);

  @override
  Widget build(BuildContext context) {
    const labels = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    final values = List<double>.generate(
      7,
      (i) => i < dailyHours.length ? dailyHours[i] : 0.0,
    );
    final maxV = values.fold<double>(0.1, (a, b) => b > a ? b : a);
    final peakIdx = values.indexOf(maxV);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x0DFFFFFF), width: 1),
        boxShadow: [
          BoxShadow(
            color: _accent.withValues(alpha: 0.15),
            blurRadius: 32,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WEEKLY STUDY HOURS',
            style: GlassTheme.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Daily focus time across the last 7 days.',
            style: GlassTheme.manrope(
              fontSize: 12,
              color: GlassTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (i) {
                final pct = (values[i] / maxV).clamp(0.05, 1.0);
                final isPeak = i == peakIdx && values[i] > 0;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: 140 * pct,
                          decoration: BoxDecoration(
                            color: isPeak
                                ? _accent
                                : Colors.white.withValues(alpha: 0.10),
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(99)),
                            boxShadow: isPeak
                                ? [
                                    BoxShadow(
                                      color:
                                          _accent.withValues(alpha: 0.4),
                                      blurRadius: 20,
                                    )
                                  ]
                                : null,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          labels[i],
                          style: GlassTheme.manrope(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isPeak
                                ? _accent
                                : GlassTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _NightPulseCourseProgress extends StatelessWidget {
  final EducationModuleData education;
  const _NightPulseCourseProgress({required this.education});

  static const Color _accent = Color(0xFFFFB3B5);

  @override
  Widget build(BuildContext context) {
    final tasks = education.topTasks;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: GlassTheme.glassPanel(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'COURSE PROGRESS',
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.textSecondary,
                  letterSpacing: 2.0,
                ),
              ),
              Text(
                '${education.monthlyCompleted}/${education.monthlyTotal} MONTH',
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: _accent,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (tasks.isEmpty)
            Text(
              'No active courses yet.',
              style: GlassTheme.manrope(
                fontSize: 13,
                color: GlassTheme.textSecondary,
              ),
            )
          else
            for (int i = 0; i < tasks.length && i < 3; i++) ...[
              _CourseProgressRow(task: tasks[i]),
              if (i != tasks.length - 1 && i < 2)
                const SizedBox(height: 16),
            ],
        ],
      ),
    );
  }
}

class _CourseProgressRow extends StatelessWidget {
  final EducationTask task;
  const _CourseProgressRow({required this.task});

  static const Color _accent = Color(0xFFFFB3B5);

  @override
  Widget build(BuildContext context) {
    final pct = task.progress.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                task.title,
                style: GlassTheme.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${(pct * 100).round()}%',
              style: GlassTheme.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: _accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 6,
            backgroundColor: Colors.white.withValues(alpha: 0.08),
            valueColor: const AlwaysStoppedAnimation(_accent),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          task.nextStep,
          style: GlassTheme.manrope(
            fontSize: 11,
            color: GlassTheme.textSecondary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _NightPulseSchedule extends StatelessWidget {
  final List<ScheduleEntry> schedule;
  const _NightPulseSchedule({required this.schedule});

  static const Color _accent = Color(0xFFFFB3B5);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: GlassTheme.glassPanel(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WEEKLY SCHEDULE',
            style: GlassTheme.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: GlassTheme.textSecondary,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 16),
          if (schedule.isEmpty)
            Text(
              'No scheduled sessions.',
              style: GlassTheme.manrope(
                fontSize: 13,
                color: GlassTheme.textSecondary,
              ),
            )
          else
            for (int i = 0; i < schedule.length && i < 5; i++) ...[
              Row(
                children: [
                  Container(
                    width: 44,
                    padding: const EdgeInsets.symmetric(
                        vertical: 4, horizontal: 4),
                    decoration: BoxDecoration(
                      color: _accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      schedule[i].day.toUpperCase(),
                      style: GlassTheme.manrope(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        color: _accent,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    schedule[i].time,
                    style: GlassTheme.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: GlassTheme.textSecondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      schedule[i].courseName,
                      style: GlassTheme.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (i != schedule.length - 1 && i < 4)
                const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }
}

class _NightPulseTopTasks extends StatelessWidget {
  final List<EducationTask> tasks;
  const _NightPulseTopTasks({required this.tasks});

  static const Color _accent = Color(0xFFFFB3B5);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: GlassTheme.glassPanel(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TOP TASKS',
            style: GlassTheme.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: GlassTheme.textSecondary,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 16),
          if (tasks.isEmpty)
            Text(
              'No pending tasks.',
              style: GlassTheme.manrope(
                fontSize: 13,
                color: GlassTheme.textSecondary,
              ),
            )
          else
            for (int i = 0; i < tasks.length && i < 4; i++) ...[
              Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(6),
                      color: tasks[i].isCompleted
                          ? _accent
                          : Colors.transparent,
                      border: Border.all(
                        color: tasks[i].isCompleted
                            ? _accent
                            : _accent.withValues(alpha: 0.5),
                        width: 1.5,
                      ),
                    ),
                    child: tasks[i].isCompleted
                        ? const Icon(Icons.check,
                            color: Color(0xFF000000), size: 14)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      tasks[i].title,
                      style: GlassTheme.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ).copyWith(
                        decoration: tasks[i].isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${(tasks[i].progress * 100).round()}%',
                    style: GlassTheme.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: _accent,
                    ),
                  ),
                ],
              ),
              if (i != tasks.length - 1 && i < 3)
                const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }
}

class _NightPulseAiStream extends StatelessWidget {
  final List<String> suggestions;
  final String insight;
  const _NightPulseAiStream(
      {required this.suggestions, required this.insight});

  static const Color _accent = Color(0xFFFFB3B5);

  @override
  Widget build(BuildContext context) {
    final items = suggestions.isNotEmpty
        ? suggestions
        : (insight.isNotEmpty ? [insight] : const <String>[]);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _accent.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: _accent, size: 16),
              const SizedBox(width: 8),
              Text(
                'AI NEURAL TIPS',
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: _accent,
                  letterSpacing: 2.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Text(
              'No insights yet. Log a focus session to get tips.',
              style: GlassTheme.manrope(
                fontSize: 12,
                color: GlassTheme.textSecondary,
              ),
            )
          else
            for (int i = 0; i < items.length && i < 3; i++) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: _accent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      items[i],
                      style: GlassTheme.manrope(
                        fontSize: 12,
                        color: Colors.white,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              if (i != items.length - 1 && i < 2)
                const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  LUMINA  —  light "Learning Flow is Optimal"
// ─────────────────────────────────────────────────────────────────────────────
class _LuminaEducation extends StatelessWidget {
  final EducationModuleData education;
  const _LuminaEducation({required this.education});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _LuminaAppBar(),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _LuminaHero(education: education),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _LuminaActiveCourses(tasks: education.topTasks),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _LuminaWeeklyChart(
              hours: education.weeklyStudyHoursGraph,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _LuminaSchedule(schedule: education.weeklySchedule),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _LuminaUpcomingTasks(tasks: education.topTasks),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _LuminaAiInsights(
              suggestions: education.aiSuggestions,
              insight: education.insight,
            ),
          ),
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 140)),
      ],
    );
  }
}

class _LuminaAppBar extends SliverPersistentHeaderDelegate {
  @override
  double get minExtent => 64;
  @override
  double get maxExtent => 64;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 64,
          color: Colors.white.withValues(alpha: 0.7),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: GlassTheme.lightCard,
                    ),
                    child: const Icon(
                      Icons.school,
                      color: GlassTheme.lightPrimary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'LUMINA',
                    style: GlassTheme.manrope(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: GlassTheme.lightPrimary,
                      letterSpacing: -0.4,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => context.push('/settings'),
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(
                    Icons.settings_outlined,
                    color: GlassTheme.lightOnSurfaceVariant,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      false;
}

class _LuminaHero extends StatelessWidget {
  final EducationModuleData education;
  const _LuminaHero({required this.education});

  @override
  Widget build(BuildContext context) {
    // Weekly hours vs a soft 6-hour daily target × 7.
    final target =
        education.weeklyHours > 0 ? (education.weeklyHours * 1.5) : 42.0;
    final pct = (education.weeklyHours / target).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(36),
        boxShadow: [
          BoxShadow(
            color: GlassTheme.lightPrimary.withValues(alpha: 0.08),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DAILY STUDY PULSE'.toUpperCase(),
            style: GlassTheme.manrope(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: GlassTheme.lightPrimary,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          RichText(
            text: TextSpan(
              style: GlassTheme.manrope(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: GlassTheme.lightOnSurface,
                letterSpacing: -1.0,
                height: 1.1,
              ),
              children: [
                const TextSpan(text: 'Learning Flow\nis '),
                TextSpan(
                  text: 'Optimal',
                  style: GlassTheme.manrope(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: GlassTheme.lightSecondary,
                    letterSpacing: -1.0,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          education.weeklyHours.toStringAsFixed(1),
                          style: GlassTheme.manrope(
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            color: GlassTheme.lightOnSurface,
                            letterSpacing: -1.0,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '/ ${target.toStringAsFixed(0)} hrs',
                          style: GlassTheme.manrope(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: GlassTheme.lightOnSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Focus time achieved this week',
                      style: GlassTheme.manrope(
                        fontSize: 12,
                        color: GlassTheme.lightOnSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: GlassTheme.lightSecondary.withValues(alpha: 0.12),
                    ),
                    child: const Icon(Icons.bolt,
                        color: GlassTheme.lightSecondary, size: 18),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${education.consistencyStreak}d',
                    style: GlassTheme.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: GlassTheme.lightSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 12,
              backgroundColor: GlassTheme.lightCard,
              valueColor:
                  const AlwaysStoppedAnimation(GlassTheme.lightPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _LuminaActiveCourses extends StatelessWidget {
  final List<EducationTask> tasks;
  const _LuminaActiveCourses({required this.tasks});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Active Courses',
              style: GlassTheme.manrope(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: GlassTheme.lightOnSurface,
                letterSpacing: -0.4,
              ),
            ),
            Text(
              'View All',
              style: GlassTheme.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: GlassTheme.lightPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (tasks.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Text(
              'No active courses yet.',
              style: GlassTheme.manrope(
                fontSize: 13,
                color: GlassTheme.lightOnSurfaceVariant,
              ),
            ),
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (tasks.isNotEmpty)
                Expanded(
                  child: _LuminaCourseCard(
                    task: tasks[0],
                    accent: GlassTheme.lightSecondary,
                    iconBg: const Color(0xFFE0F2F1),
                    icon: Icons.data_thresholding,
                  ),
                ),
              if (tasks.length > 1) const SizedBox(width: 16),
              if (tasks.length > 1)
                Expanded(
                  child: _LuminaCourseCard(
                    task: tasks[1],
                    accent: GlassTheme.lightPrimary,
                    iconBg: const Color(0xFFF3E5F5),
                    icon: Icons.architecture,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _LuminaCourseCard extends StatelessWidget {
  final EducationTask task;
  final Color accent;
  final Color iconBg;
  final IconData icon;
  const _LuminaCourseCard({
    required this.task,
    required this.accent,
    required this.iconBg,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (task.progress * 100).round();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.06),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: accent, size: 24),
          ),
          const SizedBox(height: 14),
          Text(
            task.title,
            style: GlassTheme.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: GlassTheme.lightOnSurface,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            task.nextStep,
            style: GlassTheme.manrope(
              fontSize: 11,
              color: GlassTheme.lightOnSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '$pct% Progress',
                  style: GlassTheme.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_ios,
                  size: 12, color: GlassTheme.lightOnSurfaceVariant),
            ],
          ),
        ],
      ),
    );
  }
}

class _LuminaWeeklyChart extends StatelessWidget {
  final List<double> hours;
  const _LuminaWeeklyChart({required this.hours});

  @override
  Widget build(BuildContext context) {
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final values = List<double>.generate(
      7,
      (i) => i < hours.length ? hours[i] : 0.0,
    );
    final maxV = values.fold<double>(0.1, (a, b) => b > a ? b : a);
    final total = values.fold<double>(0, (a, b) => a + b);
    final today = DateTime.now().weekday - 1;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F1F1),
        borderRadius: BorderRadius.circular(36),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weekly Study Hours',
                      style: GlassTheme.manrope(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: GlassTheme.lightOnSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${total.toStringAsFixed(1)} hrs of focus this week.',
                      style: GlassTheme.manrope(
                        fontSize: 12,
                        color: GlassTheme.lightOnSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.insights,
                  color: GlassTheme.lightPrimary, size: 22),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (i) {
                final pct = (values[i] / maxV).clamp(0.05, 1.0);
                final isToday = i == today;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: 110 * pct,
                          decoration: BoxDecoration(
                            color: isToday
                                ? GlassTheme.lightPrimary
                                : GlassTheme.lightPrimary
                                    .withValues(alpha: 0.22),
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(99)),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          labels[i],
                          style: GlassTheme.manrope(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isToday
                                ? GlassTheme.lightPrimary
                                : GlassTheme.lightOnSurfaceVariant,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _LuminaSchedule extends StatelessWidget {
  final List<ScheduleEntry> schedule;
  const _LuminaSchedule({required this.schedule});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(36),
        boxShadow: [
          BoxShadow(
            color: GlassTheme.lightPrimary.withValues(alpha: 0.06),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Weekly Schedule',
                style: GlassTheme.manrope(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: GlassTheme.lightOnSurface,
                ),
              ),
              const Icon(Icons.calendar_month,
                  color: GlassTheme.lightOnSurfaceVariant, size: 20),
            ],
          ),
          const SizedBox(height: 16),
          if (schedule.isEmpty)
            Text(
              'No scheduled sessions.',
              style: GlassTheme.manrope(
                fontSize: 13,
                color: GlassTheme.lightOnSurfaceVariant,
              ),
            )
          else
            for (int i = 0; i < schedule.length && i < 5; i++) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 68,
                    child: Text(
                      '${schedule[i].day.substring(0, (schedule[i].day.length < 3 ? schedule[i].day.length : 3)).toUpperCase()} · ${schedule[i].time}',
                      style: GlassTheme.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: GlassTheme.lightOnSurfaceVariant,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F1F1),
                        borderRadius: BorderRadius.circular(14),
                        border: const Border(
                          left: BorderSide(
                              color: GlassTheme.lightPrimary, width: 4),
                        ),
                      ),
                      child: Text(
                        schedule[i].courseName,
                        style: GlassTheme.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: GlassTheme.lightOnSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              if (i != schedule.length - 1 && i < 4)
                const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _LuminaUpcomingTasks extends StatelessWidget {
  final List<EducationTask> tasks;
  const _LuminaUpcomingTasks({required this.tasks});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Upcoming',
          style: GlassTheme.manrope(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: GlassTheme.lightOnSurface,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 16),
        if (tasks.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Text(
              'No pending tasks.',
              style: GlassTheme.manrope(
                fontSize: 13,
                color: GlassTheme.lightOnSurfaceVariant,
              ),
            ),
          )
        else
          for (int i = 0; i < tasks.length && i < 4; i++) ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: GlassTheme.lightPrimary.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tasks[i].isCompleted
                          ? GlassTheme.lightSecondary
                          : GlassTheme.lightTertiary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tasks[i].title,
                          style: GlassTheme.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: GlassTheme.lightOnSurface,
                          ).copyWith(
                            decoration: tasks[i].isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tasks[i].nextStep.toUpperCase(),
                          style: GlassTheme.manrope(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: GlassTheme.lightOnSurfaceVariant,
                            letterSpacing: 0.8,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${(tasks[i].progress * 100).round()}%',
                    style: GlassTheme.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: GlassTheme.lightPrimary,
                    ),
                  ),
                ],
              ),
            ),
            if (i != tasks.length - 1 && i < 3) const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _LuminaAiInsights extends StatelessWidget {
  final List<String> suggestions;
  final String insight;
  const _LuminaAiInsights(
      {required this.suggestions, required this.insight});

  @override
  Widget build(BuildContext context) {
    final tip = suggestions.isNotEmpty
        ? suggestions.first
        : (insight.isNotEmpty
            ? insight
            : 'Log a focus session to unlock AI insights.');

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: GlassTheme.lightOutlineVariant.withValues(alpha: 0.4),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: GlassTheme.lightPrimary.withValues(alpha: 0.10),
            ),
            child: const Icon(Icons.psychology,
                color: GlassTheme.lightPrimary, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI INSIGHTS',
                  style: GlassTheme.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: GlassTheme.lightOnSurface,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tip,
                  style: GlassTheme.manrope(
                    fontSize: 12,
                    color: GlassTheme.lightOnSurfaceVariant,
                    height: 1.4,
                  ),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
                if (suggestions.length > 1) ...[
                  const SizedBox(height: 10),
                  for (int i = 1; i < suggestions.length && i < 3; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            width: 4,
                            height: 4,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: GlassTheme.lightPrimary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              suggestions[i],
                              style: GlassTheme.manrope(
                                fontSize: 11,
                                color: GlassTheme.lightOnSurfaceVariant,
                                height: 1.4,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
