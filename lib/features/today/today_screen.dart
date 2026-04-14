import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/home/domain/aggregators/strategic_aggregator.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/module_empty_state.dart';

/// TodayScreen — Birebir Stitch implementation.
///
/// Two layouts switched by [Brightness]:
///   - Dark  → Night Pulse "DAILY PULSE" (lime / violet on pure black)
///   - Light → LUMINA "Today / Current Schedule" (deep purple on soft surface)
///
/// Live data is sourced from [strategicSummaryProvider]. Tap targets route via
/// GoRouter. A local [selectedDateProvider] controls the horizontal date strip
/// selection; the routine trackers are bound to [routineTrackersProvider].
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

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
        child: Stack(
          children: [
            summaryAsync.when(
              loading: () => Center(
                child: CircularProgressIndicator(
                  color: isDark ? GlassTheme.primary : GlassTheme.lightPrimary,
                  strokeWidth: 2,
                ),
              ),
              error: (_, __) => ModuleEmptyState(
                icon: Icons.today_outlined,
                title: 'Today yüklenemedi',
                subtitle:
                    'Günlük verileriniz yüklenirken bir sorun oluştu. Lütfen tekrar deneyin.',
                ctaLabel: 'Tekrar Dene',
                accentColor:
                    isDark ? GlassTheme.primary : GlassTheme.lightPrimary,
                onCtaTap: () => ref.invalidate(strategicSummaryProvider),
              ),
              data: (summary) => isDark
                  ? _NightPulseToday(summary: summary)
                  : _LuminaToday(summary: summary),
            ),

            // Floating Action Button — routes to quick-add
            Positioned(
              right: 20,
              bottom: 112,
              child: _TodayFab(isDark: isDark),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Local state ──────────────────────────────────────────────────────────────

/// Currently-selected date in the Today horizontal strip. Defaults to today.
final selectedDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

/// In-memory routine tracker values (0.0–1.0). Sliders mutate this state.
final routineTrackersProvider =
    StateProvider<Map<String, double>>((ref) => {
          'hydration': 0.65,
          'deepWork': 0.75,
          'meditation': 0.80,
        });

// ─────────────────────────────────────────────────────────────────────────────
//  NIGHT PULSE  —  dark "DAILY PULSE"
// ─────────────────────────────────────────────────────────────────────────────
class _NightPulseToday extends ConsumerWidget {
  final StrategicSummary summary;
  const _NightPulseToday({required this.summary});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomScrollView(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _NightPulseAppBar(),
        ),

        // Horizontal date picker
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 20, 0, 8),
            child: _NightPulseDateStrip(),
          ),
        ),

        // Daily Pulse hero + efficiency card
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: _NightPulseHero(summary: summary),
          ),
        ),

        // Bento: Health tasks + Finance tasks (2 col)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
          sliver: SliverToBoxAdapter(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                    child: _NightPulseTasksCard(
                  accent: GlassTheme.primary,
                  icon: Icons.bolt,
                  title: 'HEALTH',
                  statusLabel: 'BIOSYNC',
                  primaryTaskTitle: 'High Intensity Training',
                  primaryTaskSubtitle:
                      '${summary.health.fitnessAdherence}/7 days · this week',
                  completedTaskTitle: 'Nutrient Protocol',
                  completedTaskSubtitle:
                      '${summary.health.dietAdherence}/7 days · on track',
                  onTap: () => context.push('/health'),
                )),
                const SizedBox(width: 16),
                Expanded(
                    child: _NightPulseTasksCard(
                  accent: GlassTheme.secondary,
                  icon: Icons.analytics,
                  title: 'FINANCE',
                  statusLabel: 'CAPITAL',
                  deltaLabel: 'PORTFOLIO DELTA',
                  deltaValue:
                      '${summary.finance.todayChange >= 0 ? '+' : ''}${summary.finance.todayChange.toStringAsFixed(1)}%',
                  deltaSub:
                      'Net worth \$${_compact(summary.finance.netWorth)}',
                  primaryTaskTitle: 'Market Analysis Wrap',
                  primaryTaskSubtitle:
                      summary.finance.topHoldings.isNotEmpty
                          ? '${summary.finance.topHoldings.length} holdings · pending EOD'
                          : 'Pending EOD',
                  onTap: () => context.push('/finance'),
                )),
              ],
            ),
          ),
        ),

        // Routine trackers full-width panel
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _NightPulseRoutineTrackers(),
          ),
        ),

        const SliverPadding(padding: EdgeInsets.only(bottom: 180)),
      ],
    );
  }

  String _compact(double v) {
    if (v.abs() >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v.abs() >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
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
                  const Icon(Icons.bubble_chart,
                      color: GlassTheme.primary, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    'NEON_OS',
                    style: GlassTheme.manrope(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: GlassTheme.primary,
                      letterSpacing: 3.0,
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
                      color: GlassTheme.primary.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: const Icon(Icons.person_outline,
                      color: GlassTheme.primary, size: 20),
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

class _NightPulseDateStrip extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedDateProvider);
    final today = DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);

    // Show a 7-day window centered around today (today at index 2)
    final days = List<DateTime>.generate(
      7,
      (i) => startOfToday.add(Duration(days: i - 2)),
    );

    return SizedBox(
      height: 108,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: days.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final d = days[i];
          final isSelected = d.year == selected.year &&
              d.month == selected.month &&
              d.day == selected.day;
          final isToday = d == startOfToday;
          return GestureDetector(
            onTap: () =>
                ref.read(selectedDateProvider.notifier).state = d,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              width: isSelected ? 76 : 60,
              decoration: BoxDecoration(
                color: isSelected
                    ? GlassTheme.primary
                    : const Color(0xFF1F1F1F).withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isSelected
                      ? GlassTheme.primary
                      : Colors.white.withValues(alpha: 0.05),
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: GlassTheme.primary.withValues(alpha: 0.3),
                          blurRadius: 24,
                          spreadRadius: 2,
                        )
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isToday ? 'TODAY' : _weekdayAbbr(d.weekday),
                    style: GlassTheme.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: isSelected
                          ? const Color(0xFF161E00)
                          : GlassTheme.textSecondary,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${d.day}',
                    style: GlassTheme.manrope(
                      fontSize: isSelected ? 28 : 20,
                      fontWeight: FontWeight.w900,
                      color: isSelected
                          ? const Color(0xFF161E00)
                          : Colors.white,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _weekdayAbbr(int weekday) {
    const names = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    return names[(weekday - 1) % 7];
  }
}

class _NightPulseHero extends StatelessWidget {
  final StrategicSummary summary;
  const _NightPulseHero({required this.summary});

  @override
  Widget build(BuildContext context) {
    final efficiency =
        (summary.lifeScore.currentScore / 100).clamp(0.0, 1.0);
    final efficiencyPct = (efficiency * 100).round();
    final remaining = summary.education.topTasks
        .where((t) => !t.isCompleted)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: GlassTheme.pillDecoration(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: GlassTheme.primary,
                  boxShadow: [
                    BoxShadow(
                      color: GlassTheme.primary.withValues(alpha: 0.8),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'SYSTEM STATUS: ACTIVE',
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.primary,
                  letterSpacing: 2.0,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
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
              const TextSpan(text: 'DAILY\n'),
              TextSpan(
                text: 'PULSE',
                style: GlassTheme.manrope(
                  fontSize: 56,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.primary,
                  letterSpacing: -2.5,
                  height: 0.95,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          remaining > 0
              ? 'Synchronizing daily performance metrics. $remaining task${remaining == 1 ? '' : 's'} pending completion for optimal output.'
              : 'All protocols green. Daily performance metrics synced and optimal.',
          style: GlassTheme.manrope(
            fontSize: 15,
            color: GlassTheme.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1F1F1F),
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
            border: const Border(
              left: BorderSide(color: GlassTheme.primary, width: 4),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'EFFICIENCY RATING',
                    style: GlassTheme.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: GlassTheme.textSecondary,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    '$efficiencyPct%',
                    style: GlassTheme.manrope(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: GlassTheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: Container(
                  height: 4,
                  color: const Color(0xFF353535),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: efficiency,
                    child: Container(
                      decoration: BoxDecoration(
                        color: GlassTheme.primary,
                        boxShadow: [
                          BoxShadow(
                            color:
                                GlassTheme.primary.withValues(alpha: 0.8),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NightPulseTasksCard extends StatelessWidget {
  final Color accent;
  final IconData icon;
  final String title;
  final String statusLabel;
  final String primaryTaskTitle;
  final String primaryTaskSubtitle;
  final String? completedTaskTitle;
  final String? completedTaskSubtitle;
  final String? deltaLabel;
  final String? deltaValue;
  final String? deltaSub;
  final VoidCallback onTap;

  const _NightPulseTasksCard({
    required this.accent,
    required this.icon,
    required this.title,
    required this.statusLabel,
    required this.primaryTaskTitle,
    required this.primaryTaskSubtitle,
    this.completedTaskTitle,
    this.completedTaskSubtitle,
    this.deltaLabel,
    this.deltaValue,
    this.deltaSub,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1B1B1B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.05),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: accent, size: 26),
                Text(
                  statusLabel,
                  style: GlassTheme.manrope(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: GlassTheme.textSecondary,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: GlassTheme.manrope(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 20),
            if (deltaValue != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      deltaLabel!,
                      style: GlassTheme.manrope(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.textSecondary,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      deltaValue!,
                      style: GlassTheme.manrope(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: accent,
                      ),
                    ),
                    if (deltaSub != null)
                      Text(
                        deltaSub!,
                        style: GlassTheme.manrope(
                          fontSize: 10,
                          color: accent.withValues(alpha: 0.7),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            _TaskRow(
              accent: accent,
              done: false,
              title: primaryTaskTitle,
              subtitle: primaryTaskSubtitle,
            ),
            if (completedTaskTitle != null) ...[
              const SizedBox(height: 14),
              _TaskRow(
                accent: accent,
                done: true,
                title: completedTaskTitle!,
                subtitle: completedTaskSubtitle ?? '',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  final Color accent;
  final bool done;
  final String title;
  final String subtitle;
  const _TaskRow({
    required this.accent,
    required this.done,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? accent : Colors.transparent,
            border: Border.all(color: accent, width: 2),
          ),
          child: done
              ? Icon(
                  Icons.check,
                  size: 14,
                  color: accent == GlassTheme.primary
                      ? const Color(0xFF161E00)
                      : Colors.black,
                )
              : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GlassTheme.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: done
                      ? Colors.white.withValues(alpha: 0.4)
                      : Colors.white,
                ).copyWith(
                  decoration:
                      done ? TextDecoration.lineThrough : TextDecoration.none,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GlassTheme.manrope(
                  fontSize: 10,
                  color: GlassTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NightPulseRoutineTrackers extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trackers = ref.watch(routineTrackersProvider);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ROUTINE TRACKERS',
            style: GlassTheme.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 24),
          _TrackerSlider(
            label: 'HYDRATION',
            valueText:
                '${(trackers['hydration']! * 3.5).toStringAsFixed(1)} / 3.5 L',
            value: trackers['hydration']!,
            accent: GlassTheme.primary,
            onChanged: (v) => ref
                .read(routineTrackersProvider.notifier)
                .state = {...trackers, 'hydration': v},
          ),
          const SizedBox(height: 20),
          _TrackerSlider(
            label: 'DEEP WORK',
            valueText:
                '${(trackers['deepWork']! * 240).round()} / 240 M',
            value: trackers['deepWork']!,
            accent: GlassTheme.secondary,
            onChanged: (v) => ref
                .read(routineTrackersProvider.notifier)
                .state = {...trackers, 'deepWork': v},
          ),
          const SizedBox(height: 20),
          _TrackerSlider(
            label: 'MEDITATION',
            valueText:
                '${(trackers['meditation']! * 20).round()} / 20 M',
            value: trackers['meditation']!,
            accent: const Color(0xFFFFB3B5),
            onChanged: (v) => ref
                .read(routineTrackersProvider.notifier)
                .state = {...trackers, 'meditation': v},
          ),
        ],
      ),
    );
  }
}

class _TrackerSlider extends StatelessWidget {
  final String label;
  final String valueText;
  final double value;
  final Color accent;
  final ValueChanged<double> onChanged;

  const _TrackerSlider({
    required this.label,
    required this.valueText,
    required this.value,
    required this.accent,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GlassTheme.manrope(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: GlassTheme.textSecondary,
                letterSpacing: 1.5,
              ),
            ),
            Text(
              valueText,
              style: GlassTheme.manrope(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: GlassTheme.textSecondary,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            activeTrackColor: accent,
            inactiveTrackColor: const Color(0xFF353535),
            thumbColor: accent,
            overlayColor: accent.withValues(alpha: 0.2),
            thumbShape:
                const RoundSliderThumbShape(enabledThumbRadius: 8),
            overlayShape:
                const RoundSliderOverlayShape(overlayRadius: 16),
          ),
          child: Slider(
            value: value.clamp(0.0, 1.0),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  LUMINA  —  light "Today / Current Schedule"
// ─────────────────────────────────────────────────────────────────────────────
class _LuminaToday extends ConsumerWidget {
  final StrategicSummary summary;
  const _LuminaToday({required this.summary});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomScrollView(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _LuminaAppBar(),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
            child: _LuminaScheduleHeader(),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
            child: _LuminaDateStrip(),
          ),
        ),

        // Morning Routine bento + Daily Energy
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: _LuminaMorningRoutine(summary: summary),
          ),
        ),

        // Health Focus section
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
            child: _LuminaHealthFocus(summary: summary),
          ),
        ),

        // Financial Status section
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
            child: _LuminaFinancialStatus(summary: summary),
          ),
        ),

        // Growth + Life Logic row
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
            child: _LuminaGrowthAndLife(summary: summary),
          ),
        ),

        const SliverPadding(padding: EdgeInsets.only(bottom: 180)),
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
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: GlassTheme.lightCard,
                      border: Border.all(
                        color: GlassTheme.lightPrimary.withValues(alpha: 0.3),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.person,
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
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: const Icon(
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

class _LuminaScheduleHeader extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedDateProvider);
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    final title = '${months[selected.month - 1]} ${selected.day}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CURRENT SCHEDULE',
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.lightOnSurfaceVariant,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: GlassTheme.manrope(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: GlassTheme.lightOnSurface,
                  letterSpacing: -1.0,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => context.push('/archive'),
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
            decoration: BoxDecoration(
              color: GlassTheme.lightPrimary,
              borderRadius: BorderRadius.circular(99),
              boxShadow: [
                BoxShadow(
                  color: GlassTheme.lightPrimary.withValues(alpha: 0.3),
                  blurRadius: 15,
                ),
              ],
            ),
            child: Text(
              'Calendar',
              style: GlassTheme.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LuminaDateStrip extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedDateProvider);
    final today = DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    final days = List<DateTime>.generate(
      7,
      (i) => startOfToday.add(Duration(days: i - 3)),
    );

    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: days.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final d = days[i];
          final isSelected = d.year == selected.year &&
              d.month == selected.month &&
              d.day == selected.day;
          return GestureDetector(
            onTap: () =>
                ref.read(selectedDateProvider.notifier).state = d,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              width: isSelected ? 76 : 64,
              decoration: BoxDecoration(
                color: isSelected
                    ? GlassTheme.lightPrimary
                    : const Color(0xFFF0F1F1),
                borderRadius: BorderRadius.circular(32),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color:
                              GlassTheme.lightPrimary.withValues(alpha: 0.25),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                        )
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _weekdayAbbr(d.weekday),
                    style: GlassTheme.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.9)
                          : GlassTheme.lightOnSurfaceVariant,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${d.day}',
                    style: GlassTheme.manrope(
                      fontSize: isSelected ? 22 : 18,
                      fontWeight: FontWeight.w900,
                      color: isSelected
                          ? Colors.white
                          : GlassTheme.lightOnSurface,
                    ),
                  ),
                  if (isSelected) ...[
                    const SizedBox(height: 6),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _weekdayAbbr(int weekday) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[(weekday - 1) % 7];
  }
}

class _LuminaMorningRoutine extends ConsumerWidget {
  final StrategicSummary summary;
  const _LuminaMorningRoutine({required this.summary});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trackers = ref.watch(routineTrackersProvider);
    final progress = (trackers.values.fold<double>(0, (a, b) => a + b) /
            trackers.length)
        .clamp(0.0, 1.0);
    final stepsDone = trackers.values.where((v) => v > 0.8).length;
    final totalSteps = trackers.length;
    final energy =
        (summary.lifeScore.currentScore / 100 * 100).round();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Morning Routine card (2/3)
        Expanded(
          flex: 2,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 24,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  top: -8,
                  right: -8,
                  child: Icon(
                    Icons.auto_awesome,
                    size: 72,
                    color: GlassTheme.lightPrimaryFixed
                        .withValues(alpha: 0.35),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Morning Routine',
                      style: GlassTheme.manrope(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: GlassTheme.lightOnSurface,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Fuel your potential. $stepsDone of $totalSteps steps completed.',
                      style: GlassTheme.manrope(
                        fontSize: 12,
                        color: GlassTheme.lightOnSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 12,
                        backgroundColor: GlassTheme.lightCard,
                        valueColor: const AlwaysStoppedAnimation(
                            GlassTheme.lightPrimary),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => context.push('/trackers'),
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0F1F1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.check_circle,
                                      size: 14,
                                      color: GlassTheme.lightPrimary),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Trackers',
                                    style: GlassTheme.manrope(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: GlassTheme.lightOnSurface,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => context.push('/quick-add'),
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: GlassTheme.lightPrimary,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: GlassTheme.lightPrimary
                                        .withValues(alpha: 0.2),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.add,
                                      size: 14, color: Colors.white),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Log Step',
                                    style: GlassTheme.manrope(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Daily Energy card (1/3)
        Expanded(
          flex: 1,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFDBDDDD),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DAILY ENERGY',
                      style: GlassTheme.manrope(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.lightOnSurfaceVariant,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '$energy',
                            style: GlassTheme.manrope(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: GlassTheme.lightOnSurface,
                            ),
                          ),
                          TextSpan(
                            text: '%',
                            style: GlassTheme.manrope(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: GlassTheme.lightOnSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 60,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: _energyBars(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _energyBars() {
    // Use adherence snapshot as weekly energy proxy
    final data = [
      summary.health.fitnessAdherence / 7,
      summary.health.dietAdherence / 7,
      summary.health.sleepAdherence / 7,
      summary.health.stressAdherence / 7,
      summary.health.medAdherence / 7,
      (summary.education.learningConsistency).clamp(0.0, 1.0),
    ];
    final peakIdx = data.indexOf(data.fold<double>(0, (a, b) => b > a ? b : a));
    return List.generate(data.length, (i) {
      final v = data[i].clamp(0.05, 1.0);
      final isPeak = i == peakIdx;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1.5),
          child: FractionallySizedBox(
            heightFactor: v.toDouble(),
            child: Container(
              decoration: BoxDecoration(
                color: isPeak
                    ? GlassTheme.lightPrimary
                    : GlassTheme.lightPrimary.withValues(alpha: 0.35),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
                boxShadow: isPeak
                    ? [
                        BoxShadow(
                          color:
                              GlassTheme.lightPrimary.withValues(alpha: 0.3),
                          blurRadius: 10,
                        ),
                      ]
                    : null,
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _LuminaHealthFocus extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaHealthFocus({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LuminaSectionHeader(
          icon: Icons.monitor_heart,
          iconColor: GlassTheme.lightSecondary,
          iconBg: GlassTheme.lightSecondaryFixed.withValues(alpha: 0.3),
          title: 'Health Focus',
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _LuminaTaskTile(
                icon: Icons.fitness_center,
                title: 'Workout Session',
                subtitle:
                    '${summary.health.fitnessAdherence}/7 · ${summary.health.fitnessStreak}d streak',
                accent: GlassTheme.lightSecondary,
                onTap: () => context.push('/health'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _LuminaTaskTile(
                icon: Icons.water_drop,
                title: 'Hydration Goal',
                subtitle:
                    '${summary.health.dietAdherence}/7 · diet adherence',
                accent: GlassTheme.lightSecondary,
                onTap: () => context.push('/health'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LuminaFinancialStatus extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaFinancialStatus({required this.summary});

  @override
  Widget build(BuildContext context) {
    final pct = summary.finance.savingsRate.clamp(0.0, 1.0);
    final pctInt = (pct * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LuminaSectionHeader(
          icon: Icons.payments,
          iconColor: GlassTheme.lightPrimary,
          iconBg: GlassTheme.lightPrimaryFixed.withValues(alpha: 0.3),
          title: 'Financial Status',
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: () => context.push('/finance'),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: GlassTheme.lightCard),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 24,
                ),
              ],
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 56,
                        height: 56,
                        child: CircularProgressIndicator(
                          value: pct,
                          strokeWidth: 4,
                          backgroundColor: GlassTheme.lightCard,
                          valueColor: const AlwaysStoppedAnimation(
                              GlassTheme.lightPrimary),
                        ),
                      ),
                      Text(
                        '$pctInt%',
                        style: GlassTheme.manrope(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: GlassTheme.lightOnSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Portfolio Review',
                        style: GlassTheme.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: GlassTheme.lightOnSurface,
                        ),
                      ),
                      Text(
                        'Today ${summary.finance.todayChange >= 0 ? '+' : ''}${summary.finance.todayChange.toStringAsFixed(1)}% · savings $pctInt%',
                        style: GlassTheme.manrope(
                          fontSize: 12,
                          color: GlassTheme.lightOnSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: GlassTheme.lightCard,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'REVIEW',
                    style: GlassTheme.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: GlassTheme.lightOnSurface,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LuminaGrowthAndLife extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaGrowthAndLife({required this.summary});

  @override
  Widget build(BuildContext context) {
    final topTask = summary.education.topTasks.isNotEmpty
        ? summary.education.topTasks.first
        : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Growth / Education
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LuminaSectionHeader(
                icon: Icons.school,
                iconColor: GlassTheme.lightOnSurface,
                iconBg: GlassTheme.lightCard,
                title: 'Growth',
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () => context.push('/education'),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFFF0F1F1),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F1F1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.menu_book,
                          color: GlassTheme.lightPrimary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        topTask?.title ?? 'No active module',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GlassTheme.manrope(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: GlassTheme.lightOnSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        topTask != null
                            ? '${summary.education.weeklyHours.toStringAsFixed(1)}h this week'
                            : 'Start a course to see it here',
                        style: GlassTheme.manrope(
                          fontSize: 11,
                          color: GlassTheme.lightOnSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: GlassTheme.lightPrimaryFixed
                                  .withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'STUDY',
                              style: GlassTheme.manrope(
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                color: GlassTheme.lightPrimary,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: GlassTheme.lightCard,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${summary.education.consistencyStreak}D',
                              style: GlassTheme.manrope(
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                color: GlassTheme.lightOnSurfaceVariant,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        // Life Logic
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LuminaSectionHeader(
                icon: Icons.auto_awesome,
                iconColor: GlassTheme.lightTertiary,
                iconBg: const Color(0xFFFF928B).withValues(alpha: 0.35),
                title: 'Life Logic',
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () => context.push('/life-dashboard'),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFFF0F1F1),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              summary.life.shortTermGoalTitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GlassTheme.manrope(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: GlassTheme.lightOnSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${(summary.life.shortTermGoalProgress * 100).toInt()}% complete',
                        style: GlassTheme.manrope(
                          fontSize: 11,
                          color: GlassTheme.lightOnSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'PRIORITY',
                        style: GlassTheme.manrope(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          color: GlassTheme.lightTertiary,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: summary.life.shortTermGoalProgress
                              .clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: GlassTheme.lightCard,
                          valueColor: const AlwaysStoppedAnimation(
                              GlassTheme.lightTertiary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LuminaSectionHeader extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  const _LuminaSectionHeader({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: GlassTheme.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: GlassTheme.lightOnSurface,
            letterSpacing: -0.4,
          ),
        ),
      ],
    );
  }
}

class _LuminaTaskTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;
  const _LuminaTaskTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFF0F1F1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border:
                    Border.all(color: accent.withValues(alpha: 0.25), width: 2),
              ),
              child: Icon(icon, color: accent, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GlassTheme.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: GlassTheme.lightOnSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GlassTheme.manrope(
                fontSize: 11,
                color: GlassTheme.lightOnSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Floating Action Button ──────────────────────────────────────────────────

class _TodayFab extends StatelessWidget {
  final bool isDark;
  const _TodayFab({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final color = isDark ? GlassTheme.primary : GlassTheme.lightPrimary;
    return GestureDetector(
      onTap: () => context.push('/quick-add'),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(
            color: isDark ? GlassTheme.primary : Colors.white,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.4),
              blurRadius: 24,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(
          Icons.add,
          size: 28,
          color: isDark ? const Color(0xFF161E00) : Colors.white,
        ),
      ),
    );
  }
}
