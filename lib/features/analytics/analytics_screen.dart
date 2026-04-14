import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/home/domain/aggregators/strategic_aggregator.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/module_empty_state.dart';

/// AnalyticsScreen — Birebir Stitch implementation ("Intelligence Dashboard").
///
/// Two layouts switched by [Brightness]:
///   - Dark  → Night Pulse "PULSE MATRIX" (lime / violet on pure black)
///   - Light → LUMINA "Correlation Synthesis." (deep purple on soft surface)
///
/// Live data is sourced from [strategicSummaryProvider] (Riverpod →
/// weekly/monthly aggregators → Hive). All taps route through GoRouter.
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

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
            icon: Icons.analytics_outlined,
            title: 'Analytics yüklenemedi',
            subtitle:
                'Veriler yüklenirken bir sorun oluştu. Lütfen tekrar deneyin.',
            ctaLabel: 'Tekrar Dene',
            accentColor:
                isDark ? GlassTheme.primary : GlassTheme.lightPrimary,
            onCtaTap: () => ref.invalidate(strategicSummaryProvider),
          ),
          data: (summary) => isDark
              ? _NightPulseAnalytics(summary: summary)
              : _LuminaAnalytics(summary: summary),
        ),
      ),
    );
  }
}

// ─── Shared helpers ──────────────────────────────────────────────────────────

/// Returns a 7-value pair: (primary series, secondary series).
/// - primary = study hours (proxy for "Deep Sleep / Focus" axis in Stitch)
/// - secondary = normalized "output score" derived from radar averages.
class _PairedSeries {
  final List<double> primary;
  final List<double> secondary;
  const _PairedSeries(this.primary, this.secondary);
}

_PairedSeries _buildPairedSeries(StrategicSummary s) {
  final hours = List<double>.generate(
    7,
    (i) => i < s.education.weeklyStudyHoursGraph.length
        ? s.education.weeklyStudyHoursGraph[i]
        : 0.0,
  );

  // Derive an "output score" series by pulsing the aligned score across days,
  // weighted by study activity. Keeps shape lightweight & always live.
  final base = ((s.radarData.alignment + s.radarData.growth) / 2) / 10;
  final stab = s.lifeScore.stabilityIndex.clamp(0.0, 1.0);
  final secondary = List<double>.generate(7, (i) {
    final h = hours[i];
    final norm = h == 0 ? 0.0 : (h / 4).clamp(0.0, 1.0);
    return (base * 0.5 + norm * 0.4 + stab * 0.1).clamp(0.0, 1.0).toDouble();
  });

  return _PairedSeries(hours, secondary);
}

double _corrPercent(StrategicSummary s) {
  // Light-weight "match" indicator — blend of stability & alignment.
  final stab = s.lifeScore.stabilityIndex.clamp(0.0, 1.0);
  final align = (s.radarData.alignment / 10).clamp(0.0, 1.0);
  return ((stab * 0.4 + align * 0.6) * 100).clamp(0.0, 99.0);
}

// ═════════════════════════════════════════════════════════════════════════════
//  NIGHT PULSE  —  dark "PULSE MATRIX"
// ═════════════════════════════════════════════════════════════════════════════
class _NightPulseAnalytics extends StatelessWidget {
  final StrategicSummary summary;
  const _NightPulseAnalytics({required this.summary});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _NightPulseAnalyticsAppBar(),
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
            child: _NightPulseCorrelationCard(summary: summary),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.95,
            ),
            delegate: SliverChildListDelegate([
              _NightPulseFocusMeter(summary: summary),
              _NightPulseInsightCard(summary: summary),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: _NightPulseAnomalyCard(summary: summary),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
            child: _NightPulseSectionHeader(),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _NightPulseSectorBreakdown(summary: summary),
            ]),
          ),
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 140)),
      ],
    );
  }
}

class _NightPulseAnalyticsAppBar extends SliverPersistentHeaderDelegate {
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
                  const Icon(Icons.analytics_outlined,
                      color: GlassTheme.primary, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    'PULSE MATRIX',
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
                  child: const Icon(Icons.tune,
                      color: GlassTheme.primary, size: 18),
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
    final weekly = summary.lifeScore.weeklyTrend;
    final monthly = summary.lifeScore.monthlyTrend;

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
                'INTELLIGENCE DASHBOARD',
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
              fontSize: 52,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -2.5,
              height: 0.95,
            ),
            children: [
              const TextSpan(text: 'CORRELATION\n'),
              TextSpan(
                text: 'SYNTHESIS.',
                style: GlassTheme.manrope(
                  fontSize: 52,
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
          'Biological rhythms decoded. The relationship between your '
          'restorative cycles and cognitive output is live.',
          style: GlassTheme.manrope(
            fontSize: 13,
            color: GlassTheme.textSecondary,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        // Period selector — Week / Month / Year pills (static for now; wired
        // to monthly/weekly trend telemetry).
        const Row(
          children: [
            _NightPulsePeriodPill(label: 'WEEK', active: true),
            SizedBox(width: 8),
            _NightPulsePeriodPill(label: 'MONTH', active: false),
            SizedBox(width: 8),
            _NightPulsePeriodPill(label: 'YEAR', active: false),
          ],
        ),
        const SizedBox(height: 24),
        // Headline metric: Life Score + weekly/monthly trend.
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
                      fontSize: 40,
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
                height: 56,
                color: const Color(0x33C4C9AC),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _NightPulseTrendRow(
                      label: '7D',
                      value: weekly,
                    ),
                    const SizedBox(height: 8),
                    _NightPulseTrendRow(
                      label: '30D',
                      value: monthly,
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

class _NightPulsePeriodPill extends StatelessWidget {
  final String label;
  final bool active;
  const _NightPulsePeriodPill({required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: active
            ? GlassTheme.primary
            : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: active
              ? GlassTheme.primary
              : Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: GlassTheme.manrope(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          color: active ? Colors.black : GlassTheme.textSecondary,
          letterSpacing: 2.0,
        ),
      ),
    );
  }
}

class _NightPulseTrendRow extends StatelessWidget {
  final String label;
  final double value;
  const _NightPulseTrendRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final up = value >= 0;
    return Row(
      children: [
        Text(
          label,
          style: GlassTheme.manrope(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: GlassTheme.textSecondary,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(width: 10),
        Icon(
          up ? Icons.trending_up : Icons.trending_down,
          color: up ? GlassTheme.primary : GlassTheme.secondary,
          size: 14,
        ),
        const SizedBox(width: 4),
        Text(
          '${up ? '+' : ''}${value.toStringAsFixed(1)}',
          style: GlassTheme.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: up ? GlassTheme.primary : GlassTheme.secondary,
          ),
        ),
      ],
    );
  }
}

class _NightPulseCorrelationCard extends StatelessWidget {
  final StrategicSummary summary;
  const _NightPulseCorrelationCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final series = _buildPairedSeries(summary);
    final match = _corrPercent(summary);
    final maxP = series.primary.fold<double>(0.1, (a, b) => b > a ? b : a);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x0DFFFFFF), width: 1),
        boxShadow: GlassTheme.neonGlowPrimary,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'STUDY vs OUTPUT',
                      style: GlassTheme.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '7-day synchronized flow analysis',
                      style: GlassTheme.manrope(
                        fontSize: 12,
                        color: GlassTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: GlassTheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: GlassTheme.primary.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: Text(
                  '${match.toStringAsFixed(0)}% MATCH',
                  style: GlassTheme.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: GlassTheme.primary,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (i) {
                final pPct =
                    (series.primary[i] / maxP).clamp(0.05, 1.0).toDouble();
                final sPct = series.secondary[i].clamp(0.05, 1.0);
                return Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Secondary (violet) stacked above primary (lime)
                        Container(
                          height: 60 * sPct,
                          decoration: BoxDecoration(
                            color: GlassTheme.secondary,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(99),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: GlassTheme.secondary
                                    .withValues(alpha: 0.3),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          height: 100 * pPct,
                          decoration: BoxDecoration(
                            color: GlassTheme.primary,
                            borderRadius: BorderRadius.circular(99),
                            boxShadow: [
                              BoxShadow(
                                color: GlassTheme.primary
                                    .withValues(alpha: 0.3),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 20),
          const Row(
            children: [
              _NightPulseLegendDot(
                color: GlassTheme.primary,
                label: 'STUDY (HRS)',
              ),
              SizedBox(width: 20),
              _NightPulseLegendDot(
                color: GlassTheme.secondary,
                label: 'OUTPUT SCORE',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NightPulseLegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _NightPulseLegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GlassTheme.manrope(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: GlassTheme.textSecondary,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

class _NightPulseFocusMeter extends StatelessWidget {
  final StrategicSummary summary;
  const _NightPulseFocusMeter({required this.summary});

  @override
  Widget build(BuildContext context) {
    final score = summary.lifeScore.currentScore;
    final pct = (score / 100).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: GlassTheme.glassPanel(
        radius: 20,
        glow: GlassTheme.neonGlowPrimary,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'BIO-ENERGY',
            style: GlassTheme.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: GlassTheme.textSecondary,
              letterSpacing: 1.5,
            ),
          ),
          const Spacer(),
          Center(
            child: SizedBox(
              width: 104,
              height: 104,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 104,
                    height: 104,
                    child: CircularProgressIndicator(
                      value: pct,
                      strokeWidth: 8,
                      backgroundColor: Colors.white.withValues(alpha: 0.06),
                      valueColor: const AlwaysStoppedAnimation(
                          GlassTheme.primary),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$score',
                        style: GlassTheme.manrope(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1.0,
                        ),
                      ),
                      Text(
                        'FOCUS',
                        style: GlassTheme.manrope(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: GlassTheme.textSecondary,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Text(
            'Optimal range reached',
            style: GlassTheme.manrope(
              fontSize: 11,
              color: GlassTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _NightPulseInsightCard extends StatelessWidget {
  final StrategicSummary summary;
  const _NightPulseInsightCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final tip = summary.life.aiSuggestions.isNotEmpty
        ? summary.life.aiSuggestions.first
        : summary.life.coachingSentence.isNotEmpty
            ? summary.life.coachingSentence
            : summary.life.insight;

    return GestureDetector(
      onTap: () => context.push('/life-dashboard'),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: GlassTheme.primary,
          borderRadius: BorderRadius.circular(20),
          boxShadow: GlassTheme.neonGlowPrimary,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.auto_awesome,
                  color: Colors.black, size: 22),
            ),
            const SizedBox(height: 12),
            Text(
              'NEURAL INSIGHT',
              style: GlassTheme.manrope(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: Colors.black,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Text(
                tip,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: GlassTheme.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.black.withValues(alpha: 0.85),
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NightPulseAnomalyCard extends StatelessWidget {
  final StrategicSummary summary;
  const _NightPulseAnomalyCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    // Pull the weakest module's insight as the "anomaly".
    final modules = <StrategicModuleData>[
      summary.health,
      summary.finance,
      summary.education,
      summary.life,
    ];
    modules.sort((a, b) => a.trendValue.compareTo(b.trendValue));
    final weakest = modules.first;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: GlassTheme.glassPanel(radius: 20),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: GlassTheme.secondary.withValues(alpha: 0.12),
              border: Border.all(
                color: GlassTheme.secondary.withValues(alpha: 0.4),
                width: 1,
              ),
            ),
            child: const Icon(Icons.warning_amber_rounded,
                color: GlassTheme.secondary, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ANOMALY · ${weakest.title.toUpperCase()}',
                  style: GlassTheme.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: GlassTheme.secondary,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  weakest.insight,
                  style: GlassTheme.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.35,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.chevron_right,
              color: GlassTheme.textSecondary, size: 22),
        ],
      ),
    );
  }
}

class _NightPulseSectionHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'SECTOR BREAKDOWN',
          style: GlassTheme.manrope(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
        Text(
          '6 AXES',
          style: GlassTheme.manrope(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: GlassTheme.textSecondary,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}

class _NightPulseSectorBreakdown extends StatelessWidget {
  final StrategicSummary summary;
  const _NightPulseSectorBreakdown({required this.summary});

  @override
  Widget build(BuildContext context) {
    final r = summary.radarData;
    final axes = <_RadarAxis>[
      _RadarAxis('Freedom', r.freedom, Icons.explore_outlined),
      _RadarAxis('Discipline', r.discipline, Icons.military_tech_outlined),
      _RadarAxis('Growth', r.growth, Icons.trending_up),
      _RadarAxis('Energy', r.energy, Icons.bolt_outlined),
      _RadarAxis('Alignment', r.alignment, Icons.compass_calibration_outlined),
      _RadarAxis('Satisfaction', r.satisfaction, Icons.sentiment_satisfied),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: GlassTheme.glassPanel(radius: 20),
      child: Column(
        children: [
          for (int i = 0; i < axes.length; i++) ...[
            _NightPulseAxisRow(axis: axes[i]),
            if (i != axes.length - 1) const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _RadarAxis {
  final String label;
  final double value;
  final IconData icon;
  const _RadarAxis(this.label, this.value, this.icon);
}

class _NightPulseAxisRow extends StatelessWidget {
  final _RadarAxis axis;
  const _NightPulseAxisRow({required this.axis});

  @override
  Widget build(BuildContext context) {
    final pct = (axis.value / 10).clamp(0.0, 1.0);
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: GlassTheme.primary.withValues(alpha: 0.12),
          ),
          child: Icon(axis.icon, color: GlassTheme.primary, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    axis.label.toUpperCase(),
                    style: GlassTheme.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 1.0,
                    ),
                  ),
                  Text(
                    axis.value.toStringAsFixed(1),
                    style: GlassTheme.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: GlassTheme.primary,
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
                  valueColor:
                      const AlwaysStoppedAnimation(GlassTheme.primary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
//  LUMINA  —  light "Correlation Synthesis."
// ═════════════════════════════════════════════════════════════════════════════
class _LuminaAnalytics extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaAnalytics({required this.summary});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _LuminaAnalyticsAppBar(),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: _LuminaHero(summary: summary),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: _LuminaCorrelationCard(summary: summary),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.95,
            ),
            delegate: SliverChildListDelegate([
              _LuminaFocusMeter(summary: summary),
              _LuminaInsightCard(summary: summary),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: _LuminaAnomalyCard(summary: summary),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 8),
            child: _LuminaSectionHeader(),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.15,
            ),
            delegate: SliverChildListDelegate(
              _buildLuminaAxisCards(summary),
            ),
          ),
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 140)),
      ],
    );
  }

  List<Widget> _buildLuminaAxisCards(StrategicSummary s) {
    final r = s.radarData;
    final axes = <_RadarAxis>[
      _RadarAxis('Freedom', r.freedom, Icons.explore_outlined),
      _RadarAxis('Discipline', r.discipline, Icons.military_tech_outlined),
      _RadarAxis('Growth', r.growth, Icons.trending_up),
      _RadarAxis('Energy', r.energy, Icons.bolt_outlined),
      _RadarAxis('Alignment', r.alignment, Icons.compass_calibration_outlined),
      _RadarAxis('Satisfaction', r.satisfaction, Icons.sentiment_satisfied),
    ];
    return [for (final a in axes) _LuminaAxisCard(axis: a)];
  }
}

class _LuminaAnalyticsAppBar extends SliverPersistentHeaderDelegate {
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
                      Icons.insights,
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

class _LuminaHero extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaHero({required this.summary});

  @override
  Widget build(BuildContext context) {
    final score = summary.lifeScore.currentScore.toDouble();
    final weekly = summary.lifeScore.weeklyTrend;
    final up = weekly >= 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'INTELLIGENCE DASHBOARD',
          style: GlassTheme.manrope(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: GlassTheme.lightPrimary,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        RichText(
          text: TextSpan(
            style: GlassTheme.manrope(
              fontSize: 42,
              fontWeight: FontWeight.w800,
              color: GlassTheme.lightOnSurface,
              letterSpacing: -1.2,
              height: 1.0,
            ),
            children: [
              const TextSpan(text: 'Correlation\n'),
              TextSpan(
                text: 'Synthesis.',
                style: GlassTheme.manrope(
                  fontSize: 42,
                  fontWeight: FontWeight.w800,
                  color: GlassTheme.lightPrimary,
                  letterSpacing: -1.2,
                  height: 1.0,
                ).copyWith(fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Your biological rhythms are communicating. We\'ve decoded the '
          'relationship between your restorative cycles and cognitive output.',
          style: GlassTheme.manrope(
            fontSize: 13,
            color: GlassTheme.lightOnSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        const Row(
          children: [
            _LuminaPeriodPill(label: 'Week', active: true),
            SizedBox(width: 8),
            _LuminaPeriodPill(label: 'Month', active: false),
            SizedBox(width: 8),
            _LuminaPeriodPill(label: 'Year', active: false),
          ],
        ),
        const SizedBox(height: 20),
        Container(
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'LIFE SCORE',
                    style: GlassTheme.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: GlassTheme.lightOnSurfaceVariant,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    score.toStringAsFixed(1),
                    style: GlassTheme.manrope(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: GlassTheme.lightOnSurface,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Container(
                width: 1,
                height: 56,
                color: GlassTheme.lightOutlineVariant.withValues(alpha: 0.4),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          up ? Icons.trending_up : Icons.trending_down,
                          color: up
                              ? GlassTheme.lightSecondary
                              : GlassTheme.lightTertiary,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${up ? '+' : ''}${weekly.toStringAsFixed(1)}',
                          style: GlassTheme.manrope(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: up
                                ? GlassTheme.lightSecondary
                                : GlassTheme.lightTertiary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '7D',
                          style: GlassTheme.manrope(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: GlassTheme.lightOnSurfaceVariant,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Stability ${(summary.lifeScore.stabilityIndex * 100).round()}%',
                      style: GlassTheme.manrope(
                        fontSize: 11,
                        color: GlassTheme.lightOnSurfaceVariant,
                      ),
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

class _LuminaPeriodPill extends StatelessWidget {
  final String label;
  final bool active;
  const _LuminaPeriodPill({required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: active ? GlassTheme.lightPrimary : GlassTheme.lightCard,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label.toUpperCase(),
        style: GlassTheme.manrope(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          color: active ? Colors.white : GlassTheme.lightOnSurfaceVariant,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _LuminaCorrelationCard extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaCorrelationCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final series = _buildPairedSeries(summary);
    final match = _corrPercent(summary);
    final maxP = series.primary.fold<double>(0.1, (a, b) => b > a ? b : a);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(32),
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Study vs. Output',
                      style: GlassTheme.manrope(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.lightOnSurface,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '7-day synchronized flow analysis',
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
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color:
                      GlassTheme.lightSecondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${match.toStringAsFixed(0)}% MATCH',
                  style: GlassTheme.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: GlassTheme.lightSecondary,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (i) {
                final pPct =
                    (series.primary[i] / maxP).clamp(0.05, 1.0).toDouble();
                final sPct = series.secondary[i].clamp(0.05, 1.0);
                return Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: 60 * sPct,
                          decoration: const BoxDecoration(
                            color: GlassTheme.lightSecondary,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(99),
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          height: 100 * pPct,
                          decoration: BoxDecoration(
                            color: GlassTheme.lightPrimary,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 20),
          const Row(
            children: [
              _LuminaLegendDot(
                color: GlassTheme.lightPrimary,
                label: 'STUDY (HRS)',
              ),
              SizedBox(width: 20),
              _LuminaLegendDot(
                color: GlassTheme.lightSecondary,
                label: 'OUTPUT SCORE',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LuminaLegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LuminaLegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GlassTheme.manrope(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: GlassTheme.lightOnSurfaceVariant,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

class _LuminaFocusMeter extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaFocusMeter({required this.summary});

  @override
  Widget build(BuildContext context) {
    final score = summary.lifeScore.currentScore;
    final pct = (score / 100).clamp(0.0, 1.0);

    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'BIO-ENERGY',
            style: GlassTheme.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: GlassTheme.lightOnSurfaceVariant,
              letterSpacing: 1.2,
            ),
          ),
          const Spacer(),
          Center(
            child: SizedBox(
              width: 104,
              height: 104,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 104,
                    height: 104,
                    child: CircularProgressIndicator(
                      value: pct,
                      strokeWidth: 8,
                      backgroundColor: GlassTheme.lightCard,
                      valueColor: const AlwaysStoppedAnimation(
                          GlassTheme.lightTertiary),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$score',
                        style: GlassTheme.manrope(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: GlassTheme.lightOnSurface,
                          height: 1.0,
                        ),
                      ),
                      Text(
                        'FOCUS',
                        style: GlassTheme.manrope(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: GlassTheme.lightOnSurfaceVariant,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Text(
            'Optimal range reached',
            style: GlassTheme.manrope(
              fontSize: 11,
              color: GlassTheme.lightOnSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _LuminaInsightCard extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaInsightCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final tip = summary.life.aiSuggestions.isNotEmpty
        ? summary.life.aiSuggestions.first
        : summary.life.coachingSentence.isNotEmpty
            ? summary.life.coachingSentence
            : summary.life.insight;

    return GestureDetector(
      onTap: () => context.push('/life-dashboard'),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: GlassTheme.lightPrimary,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: GlassTheme.lightPrimary.withValues(alpha: 0.25),
              blurRadius: 32,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.auto_awesome,
                  color: Colors.white, size: 22),
            ),
            const SizedBox(height: 12),
            Text(
              'NEURAL INSIGHT',
              style: GlassTheme.manrope(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Text(
                tip,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: GlassTheme.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.9),
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LuminaAnomalyCard extends StatelessWidget {
  final StrategicSummary summary;
  const _LuminaAnomalyCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final modules = <StrategicModuleData>[
      summary.health,
      summary.finance,
      summary.education,
      summary.life,
    ];
    modules.sort((a, b) => a.trendValue.compareTo(b.trendValue));
    final weakest = modules.first;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: GlassTheme.lightCard,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: const Icon(Icons.warning_amber_rounded,
                color: GlassTheme.lightTertiary, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${weakest.title} Anomaly',
                  style: GlassTheme.manrope(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: GlassTheme.lightOnSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  weakest.insight,
                  style: GlassTheme.manrope(
                    fontSize: 12,
                    color: GlassTheme.lightOnSurfaceVariant,
                    height: 1.4,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right,
              color: GlassTheme.lightOutline, size: 24),
        ],
      ),
    );
  }
}

class _LuminaSectionHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Environmental Factors',
          style: GlassTheme.manrope(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: GlassTheme.lightOnSurface,
            letterSpacing: -0.4,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: GlassTheme.lightPrimary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '6 AXES',
            style: GlassTheme.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: GlassTheme.lightPrimary,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ],
    );
  }
}

class _LuminaAxisCard extends StatelessWidget {
  final _RadarAxis axis;
  const _LuminaAxisCard({required this.axis});

  @override
  Widget build(BuildContext context) {
    final pct = (axis.value / 10).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: GlassTheme.lightOutlineVariant.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(axis.icon,
                  color: GlassTheme.lightPrimary, size: 22),
              Text(
                axis.value.toStringAsFixed(1),
                style: GlassTheme.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.lightPrimary,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            axis.label,
            style: GlassTheme.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: GlassTheme.lightOnSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${(pct * 100).round()}% of target',
            style: GlassTheme.manrope(
              fontSize: 11,
              color: GlassTheme.lightOnSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 6,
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
