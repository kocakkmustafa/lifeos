import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/home/domain/aggregators/strategic_aggregator.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/module_empty_state.dart';

/// HomeScreen — Birebir Stitch implementation.
///
/// Two layouts switched by [Brightness]:
///   - Dark  → Night Pulse "CONTROL CENTER" (lime / violet on pure black)
///   - Light → LUMINA "Your life is in flow" (deep purple on soft surface)
///
/// Live data is sourced from [strategicSummaryProvider] (Riverpod →
/// weekly/monthly aggregators → Hive). All taps route through GoRouter.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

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
            icon: Icons.dashboard_outlined,
            title: 'Panel yüklenemedi',
            subtitle:
                'Veriler yüklenirken bir sorun oluştu. Lütfen tekrar deneyin.',
            ctaLabel: 'Tekrar Dene',
            accentColor:
                isDark ? GlassTheme.primary : GlassTheme.lightPrimary,
            onCtaTap: () => ref.invalidate(strategicSummaryProvider),
          ),
          data: (summary) => isDark
              ? _NightPulseHome(summary: summary)
              : _LuminaHome(summary: summary),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  NIGHT PULSE  —  dark "CONTROL CENTER"
// ─────────────────────────────────────────────────────────────────────────────
class _NightPulseHome extends StatelessWidget {
  final StrategicSummary summary;
  const _NightPulseHome({required this.summary});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // Sticky frosted top app bar
        SliverPersistentHeader(
          pinned: true,
          delegate: _NightPulseAppBar(),
        ),

        // Hero "CONTROL CENTER" + Life Score widget
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: _NightPulseHero(summary: summary),
          ),
        ),

        // Bento cards: Health · Finance · Education (3 cards stacked)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _NightPulseModuleCard(
                icon: Icons.monitor_heart_outlined,
                bgIcon: Icons.favorite,
                accent: GlassTheme.primary,
                statusLabel: 'VITALS LIVE',
                title: 'Health',
                subtitle: 'Optimizing biological flow.',
                bigValue:
                    summary.health.totalAdherenceScore.toString(),
                bigUnit: '/35 ADH',
                unitColor: GlassTheme.textSecondary,
                onTap: () => context.push('/health'),
              ),
              const SizedBox(height: 16),
              _NightPulseModuleCard(
                icon: Icons.trending_up,
                bgIcon: Icons.account_balance_wallet,
                accent: GlassTheme.secondary,
                statusLabel: 'MARKET ACTIVE',
                title: 'Finance',
                subtitle: 'Capital generation active.',
                bigValue:
                    '${summary.finance.todayChange >= 0 ? '+' : ''}${summary.finance.todayChange.toStringAsFixed(1)}',
                bigUnit: '% NET',
                unitColor: GlassTheme.secondary,
                onTap: () => context.push('/finance'),
              ),
              const SizedBox(height: 16),
              _NightPulseModuleCard(
                icon: Icons.psychology_outlined,
                bgIcon: Icons.school,
                accent: const Color(0xFFFFB3B5),
                statusLabel: 'NEURAL SYNC',
                title: 'Education',
                subtitle: 'Knowledge acquisition stream.',
                bigValue: summary.education.weeklyHours.toStringAsFixed(1),
                bigUnit: 'H STUDY',
                unitColor: GlassTheme.textSecondary,
                onTap: () => context.push('/education'),
              ),
            ]),
          ),
        ),

        // Weekly consistency bar chart
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _NightPulseWeeklyChart(
              dailyHours: summary.education.weeklyStudyHoursGraph,
            ),
          ),
        ),

        // System logs
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _NightPulseSystemLogs(summary: summary),
          ),
        ),

        // Next protocol prompt
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: _NightPulseNextProtocol(
              title: summary.life.shortTermGoalTitle,
              progress: summary.life.shortTermGoalProgress,
              onTap: () => context.push('/life-dashboard'),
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

class _NightPulseHero extends StatelessWidget {
  final StrategicSummary summary;
  const _NightPulseHero({required this.summary});

  @override
  Widget build(BuildContext context) {
    final score = summary.lifeScore.currentScore.toDouble();
    final bars = (score / 20).clamp(0, 5).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // SYSTEM ACTIVE pill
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
                'SYSTEM ACTIVE',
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
        // CONTROL\nCENTER hero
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
              const TextSpan(text: 'CONTROL\n'),
              TextSpan(
                text: 'CENTER',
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
        // Life Score glass widget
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
                    'LIFE SCORE',
                    style: GlassTheme.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: GlassTheme.textSecondary,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    score.toStringAsFixed(1),
                    style: GlassTheme.manrope(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.0,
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
                      'PEAK PERFORMANCE',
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

class _NightPulseModuleCard extends StatelessWidget {
  final IconData icon;
  final IconData bgIcon;
  final Color accent;
  final String statusLabel;
  final String title;
  final String subtitle;
  final String bigValue;
  final String bigUnit;
  final Color unitColor;
  final VoidCallback onTap;

  const _NightPulseModuleCard({
    required this.icon,
    required this.bgIcon,
    required this.accent,
    required this.statusLabel,
    required this.title,
    required this.subtitle,
    required this.bigValue,
    required this.bigUnit,
    required this.unitColor,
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
            // Giant background icon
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
                      statusLabel,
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
                      bigValue,
                      style: GlassTheme.manrope(
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      bigUnit,
                      style: GlassTheme.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: unitColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NightPulseWeeklyChart extends StatelessWidget {
  final List<double> dailyHours;
  const _NightPulseWeeklyChart({required this.dailyHours});

  @override
  Widget build(BuildContext context) {
    const labels = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    final values = List<double>.generate(
      7,
      (i) => i < dailyHours.length ? dailyHours[i] : 0.0,
    );
    final maxV = values.fold<double>(0.1, (a, b) => b > a ? b : a);
    final peakIdx = values.indexOf(maxV);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push('/analytics'),
      child: Container(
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
            'WEEKLY CONSISTENCY',
            style: GlassTheme.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Aggregate output across all sectors.',
            style: GlassTheme.manrope(
              fontSize: 12,
              color: GlassTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 168,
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
      ),
    );
  }
}

class _NightPulseSystemLogs extends StatelessWidget {
  final StrategicSummary summary;
  const _NightPulseSystemLogs({required this.summary});

  @override
  Widget build(BuildContext context) {
    final logs = <_LogEntry>[
      _LogEntry(
        icon: Icons.bolt,
        accent: GlassTheme.primary,
        title: 'Daily Goal Achieved',
        subtitle:
            'Health sector: ${summary.health.totalAdherenceScore}/35 adherence',
      ),
      if (summary.finance.topHoldings.isNotEmpty)
        _LogEntry(
          icon: Icons.payments_outlined,
          accent: GlassTheme.secondary,
          title: 'Portfolio Sync',
          subtitle:
              '${summary.finance.topHoldings.length} holdings · net ${summary.finance.todayChange >= 0 ? '+' : ''}${summary.finance.todayChange.toStringAsFixed(1)}%',
        ),
      _LogEntry(
        icon: Icons.school_outlined,
        accent: const Color(0xFFFFB3B5),
        title: 'Study Block Complete',
        subtitle:
            '${summary.education.weeklyHours.toStringAsFixed(1)}h this week',
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: GlassTheme.glassPanel(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SYSTEM LOGS',
            style: GlassTheme.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: GlassTheme.textSecondary,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 16),
          for (final log in logs) ...[
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: log.accent.withValues(alpha: 0.12),
                  ),
                  child: Icon(log.icon, color: log.accent, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        log.title,
                        style: GlassTheme.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        log.subtitle,
                        style: GlassTheme.manrope(
                          fontSize: 11,
                          color: GlassTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (log != logs.last) const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _LogEntry {
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  _LogEntry({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
  });
}

class _NightPulseNextProtocol extends StatelessWidget {
  final String title;
  final double progress;
  final VoidCallback onTap;
  const _NightPulseNextProtocol({
    required this.title,
    required this.progress,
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
                    'NEXT PROTOCOL',
                    style: GlassTheme.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: GlassTheme.primary,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: GlassTheme.manrope(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(progress * 100).toInt()}% complete',
                    style: GlassTheme.manrope(
                      fontSize: 12,
                      color: GlassTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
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
//  LUMINA  —  light "Your life is in flow"
// ─────────────────────────────────────────────────────────────────────────────
class _LuminaHome extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaHome({required this.summary});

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
            child: _LuminaWelcome(),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.78,
            ),
            delegate: SliverChildListDelegate([
              _LuminaHealthCard(summary: summary),
              _LuminaFinanceCard(summary: summary),
              _LuminaEducationCard(summary: summary),
              _LuminaLifeCard(summary: summary),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
            child: _LuminaWeeklyConsistency(summary: summary),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _LuminaInsightsRow(summary: summary),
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

class _LuminaWelcome extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 18
            ? 'Good afternoon'
            : 'Good evening';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$greeting, Alex'.toUpperCase(),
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
              const TextSpan(text: 'Your life is in '),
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
      ],
    );
  }
}

class _LuminaCardShell extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  const _LuminaCardShell({required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: GlassTheme.lightPrimary.withValues(alpha: 0.06),
              blurRadius: 32,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

class _LuminaHealthCard extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaHealthCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final pct = (summary.health.totalAdherenceScore / 35).clamp(0.0, 1.0);
    final pctInt = (pct * 100).round();
    return _LuminaCardShell(
      onTap: () => context.push('/health'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.monitor_heart,
                        color: GlassTheme.lightSecondary, size: 28),
                    const SizedBox(height: 12),
                    Text(
                      'Health',
                      style: GlassTheme.manrope(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.lightOnSurface,
                      ),
                    ),
                    Text(
                      'Vitality Score',
                      style: GlassTheme.manrope(
                        fontSize: 12,
                        color: GlassTheme.lightOnSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$pctInt%',
                style: GlassTheme.manrope(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.lightSecondary,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'OPTIMAL STATE',
                style: GlassTheme.manrope(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.lightSecondary,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 8,
                  backgroundColor: GlassTheme.lightCard,
                  valueColor: const AlwaysStoppedAnimation(
                      GlassTheme.lightSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LuminaFinanceCard extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaFinanceCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    // Use savings rate as "monthly target" proxy.
    final pct = summary.finance.savingsRate.clamp(0.0, 1.0);
    final pctInt = (pct * 100).round();
    final history = summary.finance.netWorthHistory;
    final last5 = history.length >= 5
        ? history.sublist(history.length - 5)
        : history;
    final maxV = last5.fold<double>(0.1, (a, b) => b > a ? b : a);

    return _LuminaCardShell(
      onTap: () => context.push('/finance'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.payments,
                        color: GlassTheme.lightPrimary, size: 28),
                    const SizedBox(height: 12),
                    Text(
                      'Finance',
                      style: GlassTheme.manrope(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.lightOnSurface,
                      ),
                    ),
                    Text(
                      'Monthly Target',
                      style: GlassTheme.manrope(
                        fontSize: 12,
                        color: GlassTheme.lightOnSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$pctInt%',
                style: GlassTheme.manrope(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.lightPrimary,
                ),
              ),
            ],
          ),
          SizedBox(
            height: 48,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(last5.length, (i) {
                final h = (last5[i] / maxV).clamp(0.1, 1.0);
                final isPeak = i == last5.length - 1;
                final opacity = (0.15 + (i / last5.length) * 0.5)
                    .clamp(0.0, 1.0)
                    .toDouble();
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Container(
                      height: 48 * h,
                      decoration: BoxDecoration(
                        color: isPeak
                            ? GlassTheme.lightPrimary
                            : GlassTheme.lightPrimary
                                .withValues(alpha: opacity),
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6)),
                      ),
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

class _LuminaEducationCard extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaEducationCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final pct = summary.education.completionRate.clamp(0.0, 1.0);
    final pctInt = (pct * 100).round();
    return _LuminaCardShell(
      onTap: () => context.push('/education'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.school,
                        color: GlassTheme.lightTertiary, size: 28),
                    const SizedBox(height: 12),
                    Text(
                      'Education',
                      style: GlassTheme.manrope(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.lightOnSurface,
                      ),
                    ),
                    Text(
                      'Course Progress',
                      style: GlassTheme.manrope(
                        fontSize: 12,
                        color: GlassTheme.lightOnSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$pctInt%',
                style: GlassTheme.manrope(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.lightTertiary,
                ),
              ),
            ],
          ),
          Row(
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
                        strokeWidth: 6,
                        backgroundColor: GlassTheme.lightCard,
                        valueColor: const AlwaysStoppedAnimation(
                            GlassTheme.lightTertiary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DEEP LEARNING',
                      style: GlassTheme.manrope(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.lightOnSurfaceVariant,
                        letterSpacing: 1.0,
                      ),
                    ),
                    Text(
                      summary.education.topTasks.isNotEmpty
                          ? summary.education.topTasks.first.title
                          : 'Module 4',
                      style: GlassTheme.manrope(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.lightOnSurface,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LuminaLifeCard extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaLifeCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final pct = (summary.life.alignmentScore / 10).clamp(0.0, 1.0);
    final pctInt = (pct * 100).round();
    return _LuminaCardShell(
      onTap: () => context.push('/life-dashboard'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.auto_awesome,
                        color: Color(0xFFFF9800), size: 28),
                    const SizedBox(height: 12),
                    Text(
                      'Life',
                      style: GlassTheme.manrope(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.lightOnSurface,
                      ),
                    ),
                    Text(
                      'Social & Hobby',
                      style: GlassTheme.manrope(
                        fontSize: 12,
                        color: GlassTheme.lightOnSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$pctInt%',
                style: GlassTheme.manrope(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFFFF9800),
                ),
              ),
            ],
          ),
          SizedBox(
            height: 36,
            child: Stack(
              children: [
                for (int i = 0; i < 2; i++)
                  Positioned(
                    left: i * 24.0,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: GlassTheme.lightCard,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(Icons.person,
                          size: 18,
                          color: GlassTheme.lightOnSurfaceVariant),
                    ),
                  ),
                Positioned(
                  left: 48,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: GlassTheme.lightPrimary,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '+4',
                      style: GlassTheme.manrope(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LuminaWeeklyConsistency extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaWeeklyConsistency({required this.summary});

  @override
  Widget build(BuildContext context) {
    final hours = summary.education.weeklyStudyHoursGraph;
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final today = DateTime.now().weekday - 1; // 0..6
    final completed = List<bool>.generate(
      7,
      (i) => i <= today && i < hours.length && hours[i] > 0,
    );
    final streak = completed.where((c) => c).length;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push('/analytics'),
      child: Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: GlassTheme.lightCard,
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
                      'Weekly Consistency',
                      style: GlassTheme.manrope(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.lightOnSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "You've hit your goals $streak days this week.",
                      style: GlassTheme.manrope(
                        fontSize: 12,
                        color: GlassTheme.lightOnSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.workspace_premium,
                  color: GlassTheme.lightPrimary, size: 22),
              const SizedBox(width: 6),
              Text(
                'MASTER',
                style: GlassTheme.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.lightPrimary,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: List.generate(7, (i) {
              final done = completed[i];
              return Expanded(
                child: Column(
                  children: [
                    Text(
                      labels[i],
                      style: GlassTheme.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.lightOnSurfaceVariant,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: done
                            ? GlassTheme.lightSecondary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: done
                            ? null
                            : Border.all(
                                color: GlassTheme.lightOutlineVariant,
                                width: 1.5,
                                style: BorderStyle.solid,
                              ),
                        boxShadow: done
                            ? [
                                BoxShadow(
                                  color: GlassTheme.lightSecondary
                                      .withValues(alpha: 0.2),
                                  blurRadius: 16,
                                ),
                              ]
                            : null,
                      ),
                      child: done
                          ? const Icon(Icons.check_circle,
                              color: Colors.white, size: 22)
                          : null,
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
      ),
    );
  }
}

class _LuminaInsightsRow extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaInsightsRow({required this.summary});

  @override
  Widget build(BuildContext context) {
    final aiTip = summary.life.aiSuggestions.isNotEmpty
        ? summary.life.aiSuggestions.first
        : summary.life.coachingSentence;

    return Column(
      children: [
        // AI Insights
        Container(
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
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: GlassTheme.lightPrimary.withValues(alpha: 0.10),
                ),
                child: const Icon(Icons.psychology,
                    color: GlassTheme.lightPrimary, size: 36),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI INSIGHTS',
                      style: GlassTheme.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: GlassTheme.lightOnSurface,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      aiTip,
                      style: GlassTheme.manrope(
                        fontSize: 12,
                        color: GlassTheme.lightOnSurfaceVariant,
                        height: 1.4,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () => context.push('/life-dashboard'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          color: GlassTheme.lightPrimary,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          'Explore Plan',
                          style: GlassTheme.manrope(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Up Next
        GestureDetector(
          onTap: () => context.push('/today'),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F1F1),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'UP NEXT',
                  style: GlassTheme.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: GlassTheme.lightOnSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.timer_outlined,
                        color: GlassTheme.lightTertiary, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        summary.life.shortTermGoalTitle,
                        style: GlassTheme.manrope(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: GlassTheme.lightOnSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${(summary.life.shortTermGoalProgress * 100).toInt()}% complete · ${summary.education.weeklyHours.toStringAsFixed(1)}h studied',
                  style: GlassTheme.manrope(
                    fontSize: 12,
                    color: GlassTheme.lightOnSurfaceVariant,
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
