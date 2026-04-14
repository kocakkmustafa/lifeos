import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/home/domain/aggregators/strategic_aggregator.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/module_empty_state.dart';

/// HealthScreen — Birebir Stitch implementation.
///
/// Two layouts switched by [Brightness]:
///   - Dark  → Night Pulse "VITALS LIVE" (lime / violet on pure black)
///   - Light → LUMINA "Sleep Quality" (deep purple on soft surface)
///
/// Live data is sourced from [strategicSummaryProvider] (Riverpod →
/// weekly/monthly aggregators → Hive). All taps route through GoRouter
/// to the real health detail / front screens.
class HealthScreen extends ConsumerWidget {
  const HealthScreen({super.key});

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
              color: isDark ? GlassTheme.primary : GlassTheme.lightPrimary,
              strokeWidth: 2,
            ),
          ),
          error: (_, __) => ModuleEmptyState(
            icon: Icons.monitor_heart_outlined,
            title: 'Sağlık paneli yüklenemedi',
            subtitle:
                'Veriler yüklenirken bir sorun oluştu. Lütfen tekrar deneyin.',
            ctaLabel: 'Tekrar Dene',
            accentColor:
                isDark ? GlassTheme.primary : GlassTheme.lightPrimary,
            onCtaTap: () => ref.invalidate(strategicSummaryProvider),
          ),
          data: (summary) => isDark
              ? _NightPulseHealth(summary: summary)
              : _LuminaHealth(summary: summary),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  NIGHT PULSE  —  dark "VITALS LIVE"
// ─────────────────────────────────────────────────────────────────────────────
class _NightPulseHealth extends StatelessWidget {
  final StrategicSummary summary;
  const _NightPulseHealth({required this.summary});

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
            child: _NightPulseHero(summary: summary),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
            child: _NightPulseVitalsRow(summary: summary),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _NightPulseAdherenceCard(
                icon: Icons.fitness_center,
                bgIcon: Icons.fitness_center,
                accent: GlassTheme.primary,
                title: 'Fitness',
                subtitle: 'Workout protocol stream.',
                adherence: summary.health.fitnessAdherence,
                streak: summary.health.fitnessStreak,
                daily: summary.health.dailyAdherence['Fitness'] ?? const [],
                onTap: () => context.push('/health/workout'),
              ),
              const SizedBox(height: 16),
              _NightPulseAdherenceCard(
                icon: Icons.restaurant,
                bgIcon: Icons.restaurant,
                accent: GlassTheme.secondary,
                title: 'Diet',
                subtitle: 'Macro intake flow.',
                adherence: summary.health.dietAdherence,
                streak: summary.health.dietStreak,
                daily: summary.health.dailyAdherence['Diet'] ?? const [],
                onTap: () => context.push('/health/nutrition'),
              ),
              const SizedBox(height: 16),
              _NightPulseAdherenceCard(
                icon: Icons.bedtime_outlined,
                bgIcon: Icons.bedtime,
                accent: const Color(0xFFFFB3B5),
                title: 'Sleep',
                subtitle: 'Recovery cycles tracked.',
                adherence: summary.health.sleepAdherence,
                streak: summary.health.sleepStreak,
                daily: summary.health.dailyAdherence['Sleep'] ?? const [],
                onTap: () => context.push('/today/health/sleep'),
              ),
              const SizedBox(height: 16),
              _NightPulseAdherenceCard(
                icon: Icons.self_improvement,
                bgIcon: Icons.self_improvement,
                accent: GlassTheme.primary,
                title: 'Stress',
                subtitle: 'Nervous system calm.',
                adherence: summary.health.stressAdherence,
                streak: summary.health.stressStreak,
                daily: summary.health.dailyAdherence['Stress'] ?? const [],
                onTap: () => context.push('/today/health/stress'),
              ),
              const SizedBox(height: 16),
              _NightPulseAdherenceCard(
                icon: Icons.medication_outlined,
                bgIcon: Icons.medication,
                accent: GlassTheme.secondary,
                title: 'Meds',
                subtitle: 'Protocol compliance.',
                adherence: summary.health.medAdherence,
                streak: summary.health.medStreak,
                daily: summary.health.dailyAdherence['Meds'] ?? const [],
                onTap: () => context.push('/health/medications'),
              ),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _NightPulseWeeklyChart(summary: summary),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _NightPulseAiLogs(suggestions: summary.health.aiSuggestions),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: _NightPulseNextProtocol(
              momentum: summary.health.weeklyMomentum,
              onTap: () => context.push('/health/workout'),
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
                  const Icon(Icons.monitor_heart,
                      color: GlassTheme.primary, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    'NEON_PULSE',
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
                onTap: () => context.push('/health/vitals'),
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
                  child: const Icon(Icons.add,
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

class _NightPulseHero extends StatelessWidget {
  final StrategicSummary summary;
  const _NightPulseHero({required this.summary});

  @override
  Widget build(BuildContext context) {
    final score = summary.health.totalAdherenceScore;
    final pct = (score / 35).clamp(0.0, 1.0);
    final bars = (pct * 5).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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
                'VITALS LIVE',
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
              const TextSpan(text: 'BODY\n'),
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
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: GlassTheme.glassPanel(
            radius: 20,
            glow: GlassTheme.neonGlowPrimary,
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'READINESS',
                    style: GlassTheme.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: GlassTheme.textSecondary,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: score.toString(),
                          style: GlassTheme.manrope(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.0,
                          ),
                        ),
                        TextSpan(
                          text: '/35',
                          style: GlassTheme.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: GlassTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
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
                      'OPTIMAL FLOW',
                      style: GlassTheme.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.primary,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: List.generate(5, (i) {
                        final filled = i < bars;
                        return Container(
                          margin: const EdgeInsets.only(right: 4),
                          height: 16,
                          width: 4,
                          color: filled
                              ? GlassTheme.primary
                              : GlassTheme.primary.withValues(alpha: 0.2),
                        );
                      }),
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

class _NightPulseVitalsRow extends StatelessWidget {
  final StrategicSummary summary;
  const _NightPulseVitalsRow({required this.summary});

  @override
  Widget build(BuildContext context) {
    // Synthesize 4 vital tiles from health module (BPM/Sleep/Steps/HRV).
    // Values derive from adherence where live sensors aren't wired.
    final fitness = summary.health.fitnessAdherence;
    final sleep = summary.health.sleepAdherence;
    final stress = summary.health.stressAdherence;

    final tiles = <_Vital>[
      _Vital(
        label: 'BPM',
        value: (58 + (stress * 2)).toString(),
        accent: GlassTheme.primary,
        icon: Icons.favorite,
      ),
      _Vital(
        label: 'SLEEP',
        value: '${(5 + sleep * 0.5).toStringAsFixed(1)}H',
        accent: const Color(0xFFFFB3B5),
        icon: Icons.bedtime_outlined,
      ),
      _Vital(
        label: 'STEPS',
        value: '${(fitness * 1.4).toStringAsFixed(1)}K',
        accent: GlassTheme.secondary,
        icon: Icons.directions_walk,
      ),
      _Vital(
        label: 'HRV',
        value: '${52 + stress * 2}',
        accent: GlassTheme.primary,
        icon: Icons.graphic_eq,
      ),
    ];

    return Row(
      children: List.generate(tiles.length, (i) {
        final t = tiles[i];
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: i == tiles.length - 1 ? 0 : 8,
            ),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: GlassTheme.glassPanel(radius: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(t.icon, color: t.accent, size: 16),
                  const SizedBox(height: 8),
                  Text(
                    t.value,
                    style: GlassTheme.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    t.label,
                    style: GlassTheme.manrope(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: GlassTheme.textSecondary,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _Vital {
  final String label;
  final String value;
  final Color accent;
  final IconData icon;
  _Vital({
    required this.label,
    required this.value,
    required this.accent,
    required this.icon,
  });
}

class _NightPulseAdherenceCard extends StatelessWidget {
  final IconData icon;
  final IconData bgIcon;
  final Color accent;
  final String title;
  final String subtitle;
  final int adherence;
  final int streak;
  final List<bool> daily;
  final VoidCallback onTap;

  const _NightPulseAdherenceCard({
    required this.icon,
    required this.bgIcon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.adherence,
    required this.streak,
    required this.daily,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: GlassTheme.glassPanel(radius: 20),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              top: -20,
              right: -20,
              child: Icon(
                bgIcon,
                size: 140,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(icon, color: accent, size: 28),
                    Text(
                      '$streak DAY STREAK',
                      style: GlassTheme.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.textSecondary,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Text(
                  title,
                  style: GlassTheme.manrope(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GlassTheme.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: GlassTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '$adherence',
                      style: GlassTheme.manrope(
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '/7 DAYS',
                      style: GlassTheme.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _WeeklyDotsRow(daily: daily, accent: accent),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyDotsRow extends StatelessWidget {
  final List<bool> daily;
  final Color accent;
  const _WeeklyDotsRow({required this.daily, required this.accent});

  @override
  Widget build(BuildContext context) {
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Row(
      children: List.generate(7, (i) {
        final done = i < daily.length && daily[i];
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(
              children: [
                Container(
                  height: 24,
                  decoration: BoxDecoration(
                    color: done
                        ? accent.withValues(alpha: 0.9)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: done
                        ? [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.35),
                              blurRadius: 10,
                            ),
                          ]
                        : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  labels[i],
                  style: GlassTheme.manrope(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: GlassTheme.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _NightPulseWeeklyChart extends StatelessWidget {
  final StrategicSummary summary;
  const _NightPulseWeeklyChart({required this.summary});

  @override
  Widget build(BuildContext context) {
    const labels = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    // Aggregate number of "adhered" categories per day across all trackers.
    final trackers = summary.health.dailyAdherence.values.toList();
    final values = List<double>.generate(7, (i) {
      var count = 0;
      for (final t in trackers) {
        if (i < t.length && t[i]) count++;
      }
      return count.toDouble();
    });
    final maxV = values.fold<double>(0.1, (a, b) => b > a ? b : a);
    final peakIdx = values.indexOf(maxV);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x0DFFFFFF), width: 1),
        boxShadow: GlassTheme.neonGlowPrimary,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WEEKLY ADHERENCE',
            style: GlassTheme.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Aggregate output across all protocols.',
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
                final isPeak = i == peakIdx;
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
                                ? GlassTheme.primary
                                : Colors.white.withValues(alpha: 0.10),
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(99)),
                            boxShadow: isPeak
                                ? [
                                    BoxShadow(
                                      color: GlassTheme.primary
                                          .withValues(alpha: 0.4),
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
                                ? GlassTheme.primary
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

class _NightPulseAiLogs extends StatelessWidget {
  final List<String> suggestions;
  const _NightPulseAiLogs({required this.suggestions});

  @override
  Widget build(BuildContext context) {
    final items = suggestions.take(3).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: GlassTheme.glassPanel(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AI PROTOCOL LOGS',
            style: GlassTheme.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: GlassTheme.textSecondary,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            Text(
              'No active protocols detected.',
              style: GlassTheme.manrope(
                fontSize: 13,
                color: GlassTheme.textSecondary,
              ),
            )
          else
            for (var i = 0; i < items.length; i++) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: GlassTheme.primary.withValues(alpha: 0.12),
                    ),
                    child: const Icon(Icons.bolt,
                        color: GlassTheme.primary, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      items[i],
                      style: GlassTheme.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              if (i != items.length - 1) const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }
}

class _NightPulseNextProtocol extends StatelessWidget {
  final String momentum;
  final VoidCallback onTap;
  const _NightPulseNextProtocol({
    required this.momentum,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: GlassTheme.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: GlassTheme.primary.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'WEEKLY MOMENTUM',
                    style: GlassTheme.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: GlassTheme.primary,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    momentum,
                    style: GlassTheme.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Icon(
              Icons.arrow_forward_ios,
              color: GlassTheme.primary,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  LUMINA  —  light "Health Dashboard"
// ─────────────────────────────────────────────────────────────────────────────
class _LuminaHealth extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaHealth({required this.summary});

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
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
            child: _LuminaWelcome(summary: summary),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _LuminaHeroBento(summary: summary),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _LuminaDailyRoutine(summary: summary),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
            child: _LuminaWorkoutBanner(
              onTap: () => context.push('/today/health/program/workout'),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
            child: _LuminaDietBalance(summary: summary),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
            child: _LuminaSupplements(summary: summary),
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
                      Icons.monitor_heart,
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
                onTap: () => context.push('/health/vitals'),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: const Icon(
                    Icons.tune,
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

class _LuminaWelcome extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaWelcome({required this.summary});

  @override
  Widget build(BuildContext context) {
    final pct = (summary.health.totalAdherenceScore / 35).clamp(0.0, 1.0);
    final pctInt = (pct * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'HEALTH DASHBOARD',
          style: GlassTheme.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: GlassTheme.lightPrimary,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 8),
        RichText(
          text: TextSpan(
            style: GlassTheme.manrope(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: GlassTheme.lightOnSurface,
              letterSpacing: -1.0,
              height: 1.1,
            ),
            children: [
              const TextSpan(text: 'Your body is in '),
              TextSpan(
                text: 'flow',
                style: GlassTheme.manrope(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: GlassTheme.lightPrimary,
                  letterSpacing: -1.0,
                  height: 1.1,
                ).copyWith(fontStyle: FontStyle.italic),
              ),
              const TextSpan(text: '.'),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$pctInt% protocol adherence this week.',
          style: GlassTheme.manrope(
            fontSize: 13,
            color: GlassTheme.lightOnSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _LuminaHeroBento extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaHeroBento({required this.summary});

  @override
  Widget build(BuildContext context) {
    final sleep = summary.health.sleepAdherence;
    final stress = summary.health.stressAdherence;
    final readinessPct =
        (summary.health.totalAdherenceScore / 35).clamp(0.0, 1.0);
    final recoveryScore = (readinessPct * 100).round();

    return Column(
      children: [
        // Sleep + Recovery row
        Row(
          children: [
            Expanded(
              flex: 3,
              child: GestureDetector(
                onTap: () => context.push('/today/health/sleep'),
                child: Container(
                  height: 170,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color:
                            GlassTheme.lightPrimary.withValues(alpha: 0.06),
                        blurRadius: 32,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SLEEP QUALITY',
                            style: GlassTheme.manrope(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: GlassTheme.lightOnSurfaceVariant,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${(5 + sleep * 0.5).toStringAsFixed(1)}h',
                            style: GlassTheme.manrope(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              color: GlassTheme.lightOnSurface,
                              letterSpacing: -1.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$sleep/7 days on target',
                            style: GlassTheme.manrope(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: GlassTheme.lightSecondary,
                            ),
                          ),
                        ],
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Icon(
                          Icons.bedtime,
                          size: 48,
                          color:
                              GlassTheme.lightPrimary.withValues(alpha: 0.25),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 28,
                          height: 68,
                          decoration: BoxDecoration(
                            color: GlassTheme.lightPrimary
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: 28,
                              height: 68 * (sleep / 7).clamp(0.0, 1.0),
                              decoration: BoxDecoration(
                                color: GlassTheme.lightPrimary,
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: GestureDetector(
                onTap: () => context.push('/health'),
                child: Container(
                  height: 170,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: GlassTheme.lightSecondary
                            .withValues(alpha: 0.06),
                        blurRadius: 32,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 84,
                        height: 84,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 84,
                              height: 84,
                              child: CircularProgressIndicator(
                                value: readinessPct,
                                strokeWidth: 6,
                                backgroundColor: GlassTheme.lightSecondary
                                    .withValues(alpha: 0.1),
                                valueColor: const AlwaysStoppedAnimation(
                                    GlassTheme.lightSecondary),
                              ),
                            ),
                            Text(
                              '$recoveryScore',
                              style: GlassTheme.manrope(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: GlassTheme.lightOnSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'RECOVERY',
                        style: GlassTheme.manrope(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: GlassTheme.lightOnSurfaceVariant,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Stress level
        GestureDetector(
          onTap: () => context.push('/today/health/stress'),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: GlassTheme.lightPrimary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(32),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'STRESS LEVEL',
                      style: GlassTheme.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.lightOnSurfaceVariant,
                        letterSpacing: 1.0,
                      ),
                    ),
                    Text(
                      stress >= 5 ? 'Low' : 'Moderate',
                      style: GlassTheme.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.lightTertiary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: ((7 - stress) / 7).clamp(0.0, 1.0),
                    minHeight: 8,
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
    );
  }
}

class _LuminaDailyRoutine extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaDailyRoutine({required this.summary});

  @override
  Widget build(BuildContext context) {
    final h = summary.health;
    final items = <_RoutineItem>[
      _RoutineItem(
        icon: Icons.fitness_center,
        accent: GlassTheme.lightSecondary,
        title: 'Fitness Protocol',
        subtitle: '${h.fitnessAdherence}/7 days · ${h.fitnessStreak} streak',
        done: h.fitnessAdherence >= 5,
        route: '/health/workout',
      ),
      _RoutineItem(
        icon: Icons.restaurant,
        accent: GlassTheme.lightPrimary,
        title: 'Dietary Intake',
        subtitle: '${h.dietAdherence}/7 days · ${h.dietStreak} streak',
        done: h.dietAdherence >= 5,
        route: '/health/nutrition',
      ),
      _RoutineItem(
        icon: Icons.self_improvement,
        accent: GlassTheme.lightTertiary,
        title: 'Stress & Mindfulness',
        subtitle: '${h.stressAdherence}/7 days · ${h.stressStreak} streak',
        done: h.stressAdherence >= 5,
        route: '/today/health/stress',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Daily Routine',
              style: GlassTheme.manrope(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: GlassTheme.lightOnSurface,
                letterSpacing: -0.3,
              ),
            ),
            GestureDetector(
              onTap: () => context.push('/health'),
              child: Text(
                'Edit Plan',
                style: GlassTheme.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.lightPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < items.length; i++) ...[
          GestureDetector(
            onTap: () => context.push(items[i].route),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: items[i].accent.withValues(alpha: 0.06),
                    blurRadius: 24,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: items[i].accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(items[i].icon,
                        color: items[i].accent, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          items[i].title,
                          style: GlassTheme.manrope(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: GlassTheme.lightOnSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          items[i].subtitle,
                          style: GlassTheme.manrope(
                            fontSize: 12,
                            color: GlassTheme.lightOnSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    items[i].done
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: items[i].done
                        ? items[i].accent
                        : GlassTheme.lightOutlineVariant,
                    size: 26,
                  ),
                ],
              ),
            ),
          ),
          if (i != items.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _RoutineItem {
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final bool done;
  final String route;
  _RoutineItem({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.done,
    required this.route,
  });
}

class _LuminaWorkoutBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _LuminaWorkoutBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Today's Workout",
          style: GlassTheme.manrope(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: GlassTheme.lightOnSurface,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  GlassTheme.lightPrimary,
                  GlassTheme.lightPrimary.withValues(alpha: 0.7),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: GlassTheme.lightPrimary.withValues(alpha: 0.24),
                  blurRadius: 32,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: GlassTheme.lightSecondaryFixed,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'ADVANCED',
                    style: GlassTheme.manrope(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      color: GlassTheme.lightSecondary,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Power Hypertrophy',
                  style: GlassTheme.manrope(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Lower Body Focus · 55 Min · 420 kcal',
                  style: GlassTheme.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 22, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Start Session',
                        style: GlassTheme.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: GlassTheme.lightPrimary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.play_arrow,
                          color: GlassTheme.lightPrimary, size: 18),
                    ],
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

class _LuminaDietBalance extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaDietBalance({required this.summary});

  @override
  Widget build(BuildContext context) {
    final dietRatio = (summary.health.dietAdherence / 7).clamp(0.0, 1.0);
    // Derive macro fill from diet adherence as a coherent proxy.
    final protein = (0.6 + dietRatio * 0.35).clamp(0.0, 1.0);
    final carbs = (0.5 + dietRatio * 0.35).clamp(0.0, 1.0);
    final fats = (0.55 + dietRatio * 0.25).clamp(0.0, 1.0);

    final aiTip = summary.health.aiSuggestions.isNotEmpty
        ? summary.health.aiSuggestions.first
        : 'Protein alımını artırarak hipertrofi hedefine yaklaş.';

    return GestureDetector(
      onTap: () => context.push('/health/nutrition'),
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: GlassTheme.lightPrimary.withValues(alpha: 0.08),
              blurRadius: 40,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dietary Balance',
              style: GlassTheme.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: GlassTheme.lightOnSurface,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 20),
            _LuminaMacroBar(
              label: 'Protein',
              value: protein,
              accent: GlassTheme.lightPrimary,
              right: '${(protein * 180).round()}g / 180g',
            ),
            const SizedBox(height: 14),
            _LuminaMacroBar(
              label: 'Carbs',
              value: carbs,
              accent: GlassTheme.lightSecondary,
              right: '${(carbs * 250).round()}g / 250g',
            ),
            const SizedBox(height: 14),
            _LuminaMacroBar(
              label: 'Fats',
              value: fats,
              accent: GlassTheme.lightTertiary,
              right: '${(fats * 70).round()}g / 70g',
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F1F1),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome,
                          color: GlassTheme.lightSecondary, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'AI INSIGHT',
                        style: GlassTheme.manrope(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: GlassTheme.lightOnSurfaceVariant,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    aiTip,
                    style: GlassTheme.manrope(
                      fontSize: 13,
                      color: GlassTheme.lightOnSurface,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LuminaMacroBar extends StatelessWidget {
  final String label;
  final double value;
  final Color accent;
  final String right;
  const _LuminaMacroBar({
    required this.label,
    required this.value,
    required this.accent,
    required this.right,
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
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: GlassTheme.lightOnSurface,
              ),
            ),
            Text(
              right,
              style: GlassTheme.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 8,
            backgroundColor: GlassTheme.lightCard,
            valueColor: AlwaysStoppedAnimation(accent),
          ),
        ),
      ],
    );
  }
}

class _LuminaSupplements extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaSupplements({required this.summary});

  @override
  Widget build(BuildContext context) {
    final medStreak = summary.health.medStreak;
    final medAdherence = summary.health.medAdherence;

    final supplements = <_Supplement>[
      _Supplement(
        icon: Icons.medication,
        name: 'Protocol Meds',
        detail: '$medAdherence/7 Taken',
        full: true,
      ),
      _Supplement(
        icon: Icons.vaccines,
        name: 'Vitamin D3',
        detail: 'Streak: $medStreak',
        full: medStreak > 0,
      ),
      _Supplement(
        icon: Icons.medical_services,
        name: 'Omega-3',
        detail: '2/2 Taken',
        full: true,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Supplements',
              style: GlassTheme.manrope(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: GlassTheme.lightOnSurface,
                letterSpacing: -0.3,
              ),
            ),
            GestureDetector(
              onTap: () => context.push('/health/medications'),
              child: Text(
                'View All',
                style: GlassTheme.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.lightPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.3,
          children: [
            for (final s in supplements)
              GestureDetector(
                onTap: () => context.push('/today/health/meds'),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: GlassTheme.lightOutlineVariant
                          .withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: GlassTheme.lightPrimary
                              .withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(s.icon,
                            color: GlassTheme.lightPrimary, size: 22),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.name,
                            style: GlassTheme.manrope(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: GlassTheme.lightOnSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.detail,
                            style: GlassTheme.manrope(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: s.full
                                  ? GlassTheme.lightSecondary
                                  : GlassTheme.lightOnSurfaceVariant,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            GestureDetector(
              onTap: () => context.push('/health/medications'),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F1F1),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: GlassTheme.lightOutlineVariant
                        .withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add,
                        color: GlassTheme.lightOnSurfaceVariant, size: 28),
                    const SizedBox(height: 6),
                    Text(
                      'ADD NEW',
                      style: GlassTheme.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: GlassTheme.lightOnSurfaceVariant,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Supplement {
  final IconData icon;
  final String name;
  final String detail;
  final bool full;
  _Supplement({
    required this.icon,
    required this.name,
    required this.detail,
    required this.full,
  });
}
