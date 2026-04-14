import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/home/domain/aggregators/strategic_aggregator.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/module_empty_state.dart';

/// LifeScreen — Birebir Stitch implementation.
///
/// Two layouts switched by [Brightness]:
///   - Dark  → Night Pulse "LIFE OS" (lime / violet on pure black)
///   - Light → LUMINA "Life Dashboard" (deep purple on soft surface)
///
/// Live data sourced from [strategicSummaryProvider] → `summary.life`
/// (LifeModuleData). Surfaces alignmentScore, lifeScore/lifeScoreTrend,
/// visionProgress, strategicDriftWarning, currentFocusMode, subRadarData,
/// shortTermGoal*, longTermGoals, coachingSentence, aiSuggestions,
/// status/trendValue/insight.
class LifeScreen extends ConsumerWidget {
  const LifeScreen({super.key});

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
            icon: Icons.auto_awesome_outlined,
            title: 'Life paneli yüklenemedi',
            subtitle:
                'Stratejik veriler alınırken bir sorun oluştu. Lütfen tekrar deneyin.',
            ctaLabel: 'Tekrar Dene',
            accentColor:
                isDark ? GlassTheme.primary : GlassTheme.lightPrimary,
            onCtaTap: () => ref.invalidate(strategicSummaryProvider),
          ),
          data: (summary) => isDark
              ? _NightPulseLife(life: summary.life)
              : _LuminaLife(life: summary.life),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  NIGHT PULSE  —  dark "LIFE OS"
// ─────────────────────────────────────────────────────────────────────────────
class _NightPulseLife extends StatelessWidget {
  final LifeModuleData life;
  const _NightPulseLife({required this.life});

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
            child: _NightPulseHero(life: life),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
            child: _NightPulseGoals(life: life),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _NightPulseRadar(radar: life.subRadarData),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _NightPulseFocusMode(life: life),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _NightPulseAiSuggestions(life: life),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: _NightPulseCoaching(sentence: life.coachingSentence),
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
                  const Icon(Icons.auto_awesome,
                      color: GlassTheme.primary, size: 22),
                  const SizedBox(width: 12),
                  Text(
                    'LIFE OS',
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
                onTap: () => context.push('/life/goals/new'),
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
  final LifeModuleData life;
  const _NightPulseHero({required this.life});

  @override
  Widget build(BuildContext context) {
    final alignmentPct = (life.alignmentScore / 10).clamp(0.0, 1.0);
    final visionPct = life.visionProgress.clamp(0.0, 1.0);
    final drift = life.strategicDriftWarning;
    final trend = life.lifeScoreTrend;
    final trendSign = trend >= 0 ? '+' : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Status pill (drift-aware)
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: GlassTheme.pillDecoration(
            border: drift
                ? const Color(0xFFE9B3FF).withValues(alpha: 0.5)
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: drift ? GlassTheme.secondary : GlassTheme.primary,
                  boxShadow: [
                    BoxShadow(
                      color: (drift ? GlassTheme.secondary : GlassTheme.primary)
                          .withValues(alpha: 0.8),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                drift ? 'STRATEGIC DRIFT' : 'ALIGNED',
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
              const TextSpan(text: 'LIFE\n'),
              TextSpan(
                text: 'SCORE',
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
        // Score panel: life score + trend + alignment gauge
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
                    life.lifeScore.toString(),
                    style: GlassTheme.manrope(
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$trendSign${trend.toStringAsFixed(1)} 7D',
                    style: GlassTheme.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: trend >= 0
                          ? GlassTheme.primary
                          : GlassTheme.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Container(
                width: 1.5,
                height: 72,
                color: const Color(0x33C4C9AC),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ALIGNMENT',
                      style: GlassTheme.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.primary,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${(alignmentPct * 100).toInt()}%',
                      style: GlassTheme.manrope(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: alignmentPct,
                        minHeight: 6,
                        backgroundColor:
                            GlassTheme.primary.withValues(alpha: 0.15),
                        valueColor: const AlwaysStoppedAnimation(
                            GlassTheme.primary),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'VISION ${(visionPct * 100).toInt()}%',
                      style: GlassTheme.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.textSecondary,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: visionPct,
                        minHeight: 4,
                        backgroundColor:
                            GlassTheme.secondary.withValues(alpha: 0.15),
                        valueColor: const AlwaysStoppedAnimation(
                            GlassTheme.secondary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (life.insight.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            life.insight,
            style: GlassTheme.manrope(
              fontSize: 13,
              color: GlassTheme.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }
}

class _NightPulseGoals extends StatelessWidget {
  final LifeModuleData life;
  const _NightPulseGoals({required this.life});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'OBJECTIVES',
          style: GlassTheme.manrope(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: GlassTheme.primary,
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Short & Long Horizon',
          style: GlassTheme.manrope(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 16),
        // Short term goal card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: GlassTheme.glassPanel(radius: 20),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: GlassTheme.primary.withValues(alpha: 0.12),
                  border: Border.all(
                    color: GlassTheme.primary.withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                ),
                child: const Icon(Icons.bolt,
                    color: GlassTheme.primary, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SHORT TERM · ACTIVE',
                      style: GlassTheme.manrope(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.primary,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      life.shortTermGoalTitle.isEmpty
                          ? 'No active sprint'
                          : life.shortTermGoalTitle,
                      style: GlassTheme.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(life.shortTermGoalProgress * 100).toInt()}%',
                style: GlassTheme.manrope(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Long-term goals
        if (life.longTermGoals.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: GlassTheme.glassPanel(radius: 20),
            child: Text(
              'No long-term objectives mapped yet.',
              style: GlassTheme.manrope(
                fontSize: 13,
                color: GlassTheme.textSecondary,
              ),
            ),
          )
        else
          for (int i = 0; i < life.longTermGoals.length; i++) ...[
            _NightPulseLongTermRow(
              index: i + 1,
              goal: life.longTermGoals[i],
            ),
            if (i != life.longTermGoals.length - 1)
              const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _NightPulseLongTermRow extends StatelessWidget {
  final int index;
  final LongTermGoal goal;
  const _NightPulseLongTermRow({required this.index, required this.goal});

  @override
  Widget build(BuildContext context) {
    final pct = (goal.progress * 100).toInt();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: GlassTheme.glassPanel(radius: 18),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: GlassTheme.secondary.withValues(alpha: 0.12),
            ),
            alignment: Alignment.center,
            child: Text(
              goal.horizon,
              style: GlassTheme.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: GlassTheme.secondary,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.title,
                  style: GlassTheme.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  goal.summary,
                  style: GlassTheme.manrope(
                    fontSize: 11,
                    color: GlassTheme.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$pct%',
                style: GlassTheme.manrope(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.primary,
                ),
              ),
              Text(
                '#${index.toString().padLeft(2, '0')}',
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.textSecondary,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NightPulseRadar extends StatelessWidget {
  final StrategicRadarData radar;
  const _NightPulseRadar({required this.radar});

  @override
  Widget build(BuildContext context) {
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
            'STRATEGIC RADAR',
            style: GlassTheme.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Six-axis balance snapshot.',
            style: GlassTheme.manrope(
              fontSize: 12,
              color: GlassTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 240,
            child: CustomPaint(
              size: const Size.fromHeight(240),
              painter: _RadarPainter(
                radar: radar,
                stroke: GlassTheme.primary,
                fill: GlassTheme.primary.withValues(alpha: 0.18),
                axis: Colors.white.withValues(alpha: 0.15),
                label: GlassTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NightPulseFocusMode extends StatelessWidget {
  final LifeModuleData life;
  const _NightPulseFocusMode({required this.life});

  @override
  Widget build(BuildContext context) {
    final mode = life.currentFocusMode ?? 'BALANCED';
    return Container(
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
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: GlassTheme.primary.withValues(alpha: 0.15),
              boxShadow: GlassTheme.neonGlowPrimary,
            ),
            child: const Icon(Icons.center_focus_strong,
                color: GlassTheme.primary, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FOCUS MODE',
                  style: GlassTheme.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: GlassTheme.primary,
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  mode.toUpperCase(),
                  style: GlassTheme.manrope(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  'Trend ${life.trendValue >= 0 ? '+' : ''}${life.trendValue.toStringAsFixed(1)}',
                  style: GlassTheme.manrope(
                    fontSize: 11,
                    color: GlassTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios,
              color: GlassTheme.primary, size: 16),
        ],
      ),
    );
  }
}

class _NightPulseAiSuggestions extends StatelessWidget {
  final LifeModuleData life;
  const _NightPulseAiSuggestions({required this.life});

  @override
  Widget build(BuildContext context) {
    final suggestions = life.aiSuggestions;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: GlassTheme.glassPanel(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology,
                  color: GlassTheme.primary, size: 18),
              const SizedBox(width: 8),
              Text(
                'AI SUGGESTIONS',
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.textSecondary,
                  letterSpacing: 2.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (suggestions.isEmpty)
            Text(
              'No suggestions right now — keep executing.',
              style: GlassTheme.manrope(
                fontSize: 13,
                color: GlassTheme.textSecondary,
              ),
            )
          else
            for (int i = 0; i < suggestions.length; i++) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: GlassTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      suggestions[i],
                      style: GlassTheme.manrope(
                        fontSize: 13,
                        color: Colors.white,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
              if (i != suggestions.length - 1) const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _NightPulseCoaching extends StatelessWidget {
  final String sentence;
  const _NightPulseCoaching({required this.sentence});

  @override
  Widget build(BuildContext context) {
    if (sentence.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GlassTheme.secondary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: GlassTheme.secondary.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.format_quote,
              color: GlassTheme.secondary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              sentence,
              style: GlassTheme.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1.45,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  LUMINA  —  light "Life Dashboard"
// ─────────────────────────────────────────────────────────────────────────────
class _LuminaLife extends StatelessWidget {
  final LifeModuleData life;
  const _LuminaLife({required this.life});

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
            child: _LuminaHero(life: life),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
            child: _LuminaObjectivesHeader(),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _LuminaShortTermCard(life: life),
              const SizedBox(height: 12),
              for (int i = 0; i < life.longTermGoals.length; i++) ...[
                _LuminaLongTermCard(
                    index: i + 1, goal: life.longTermGoals[i]),
                if (i != life.longTermGoals.length - 1)
                  const SizedBox(height: 12),
              ],
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
            child: _LuminaRadar(radar: life.subRadarData),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _LuminaFocusAndCoaching(life: life),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _LuminaAiBanner(life: life),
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
                      Icons.auto_awesome,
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
                onTap: () => context.push('/life/goals/new'),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: const Icon(
                    Icons.add,
                    color: GlassTheme.lightPrimary,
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
  final LifeModuleData life;
  const _LuminaHero({required this.life});

  @override
  Widget build(BuildContext context) {
    final alignmentPct = (life.alignmentScore / 10).clamp(0.0, 1.0);
    final visionPct = life.visionProgress.clamp(0.0, 1.0);
    final drift = life.strategicDriftWarning;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            drift ? 'STRATEGIC DRIFT' : 'LIFE DASHBOARD',
            style: GlassTheme.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: drift
                  ? GlassTheme.lightTertiary
                  : GlassTheme.lightPrimary,
              letterSpacing: 0.6,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: RichText(
            text: TextSpan(
              style: GlassTheme.manrope(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: GlassTheme.lightOnSurface,
                letterSpacing: -1.0,
                height: 1.1,
              ),
              children: [
                const TextSpan(text: 'Optimize your '),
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
        ),
        const SizedBox(height: 24),
        // Circular life score ring
        SizedBox(
          width: 240,
          height: 240,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 240,
                height: 240,
                child: CircularProgressIndicator(
                  value: alignmentPct,
                  strokeWidth: 6,
                  backgroundColor: GlassTheme.lightCard,
                  valueColor: const AlwaysStoppedAnimation(
                      GlassTheme.lightPrimary),
                ),
              ),
              Container(
                width: 184,
                height: 184,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      GlassTheme.lightPrimary,
                      GlassTheme.lightPrimaryFixed,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color:
                          GlassTheme.lightPrimary.withValues(alpha: 0.25),
                      blurRadius: 32,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'LIFE SCORE',
                      style: GlassTheme.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Colors.white.withValues(alpha: 0.85),
                        letterSpacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      life.lifeScore.toString(),
                      style: GlassTheme.manrope(
                        fontSize: 60,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.0,
                        letterSpacing: -2.0,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${life.lifeScoreTrend >= 0 ? '+' : ''}${life.lifeScoreTrend.toStringAsFixed(1)} 7D',
                      style: GlassTheme.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withValues(alpha: 0.85),
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          life.insight.isEmpty
              ? 'Your alignment across Health, Finance, and Growth is stable.'
              : life.insight,
          textAlign: TextAlign.center,
          style: GlassTheme.manrope(
            fontSize: 13,
            color: GlassTheme.lightOnSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _LuminaMiniStat(
                label: 'ALIGNMENT',
                value: '${(alignmentPct * 100).toInt()}%',
                color: GlassTheme.lightPrimary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _LuminaMiniStat(
                label: 'VISION',
                value: '${(visionPct * 100).toInt()}%',
                color: GlassTheme.lightSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LuminaMiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _LuminaMiniStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: GlassTheme.lightPrimary.withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GlassTheme.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GlassTheme.manrope(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: GlassTheme.lightOnSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _LuminaObjectivesHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TIMELINE',
              style: GlassTheme.manrope(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: GlassTheme.lightPrimary,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Annual Objectives',
              style: GlassTheme.manrope(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: GlassTheme.lightOnSurface,
                letterSpacing: -0.6,
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: () => context.push('/life/goals/new'),
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: GlassTheme.lightCardElevated,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              'NEW',
              style: GlassTheme.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: GlassTheme.lightPrimary,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LuminaShortTermCard extends StatelessWidget {
  final LifeModuleData life;
  const _LuminaShortTermCard({required this.life});

  @override
  Widget build(BuildContext context) {
    final pct = (life.shortTermGoalProgress * 100).toInt();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: GlassTheme.lightPrimary.withValues(alpha: 0.06),
            blurRadius: 28,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: GlassTheme.lightPrimary.withValues(alpha: 0.1),
            ),
            child: const Icon(Icons.bolt,
                color: GlassTheme.lightPrimary, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SHORT TERM · ACTIVE',
                  style: GlassTheme.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: GlassTheme.lightPrimary,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  life.shortTermGoalTitle.isEmpty
                      ? 'No active sprint'
                      : life.shortTermGoalTitle,
                  style: GlassTheme.manrope(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: GlassTheme.lightOnSurface,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$pct%',
                style: GlassTheme.manrope(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.lightOnSurface,
                ),
              ),
              Text(
                'ACTIVE',
                style: GlassTheme.manrope(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: GlassTheme.lightSecondary,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LuminaLongTermCard extends StatelessWidget {
  final int index;
  final LongTermGoal goal;
  const _LuminaLongTermCard(
      {required this.index, required this.goal});

  @override
  Widget build(BuildContext context) {
    final pct = (goal.progress * 100).toInt();
    final colors = [
      GlassTheme.lightPrimary,
      GlassTheme.lightSecondary,
      GlassTheme.lightTertiary,
    ];
    final color = colors[(index - 1) % colors.length];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: GlassTheme.lightPrimary.withValues(alpha: 0.04),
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
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.1),
            ),
            alignment: Alignment.center,
            child: Text(
              goal.horizon,
              style: GlassTheme.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.title,
                  style: GlassTheme.manrope(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: GlassTheme.lightOnSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  goal.summary,
                  style: GlassTheme.manrope(
                    fontSize: 12,
                    color: GlassTheme.lightOnSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                goal.progress >= 0.8
                    ? 'ON TRACK'
                    : goal.progress >= 0.3
                        ? 'ACTIVE'
                        : 'PENDING',
                style: GlassTheme.manrope(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: color,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$pct%',
                style: GlassTheme.manrope(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.lightOnSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LuminaRadar extends StatelessWidget {
  final StrategicRadarData radar;
  const _LuminaRadar({required this.radar});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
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
            'STRATEGIC RADAR',
            style: GlassTheme.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: GlassTheme.lightPrimary,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Six-axis balance',
            style: GlassTheme.manrope(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: GlassTheme.lightOnSurface,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 260,
            child: CustomPaint(
              size: const Size.fromHeight(260),
              painter: _RadarPainter(
                radar: radar,
                stroke: GlassTheme.lightPrimary,
                fill: GlassTheme.lightPrimary.withValues(alpha: 0.15),
                axis:
                    GlassTheme.lightOnSurfaceVariant.withValues(alpha: 0.3),
                label: GlassTheme.lightOnSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LuminaFocusAndCoaching extends StatelessWidget {
  final LifeModuleData life;
  const _LuminaFocusAndCoaching({required this.life});

  @override
  Widget build(BuildContext context) {
    final mode = life.currentFocusMode ?? 'BALANCED';
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: GlassTheme.lightPrimary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: GlassTheme.lightPrimary.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: GlassTheme.lightPrimary,
                ),
                child: const Icon(Icons.center_focus_strong,
                    color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FOCUS MODE',
                      style: GlassTheme.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: GlassTheme.lightPrimary,
                        letterSpacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mode,
                      style: GlassTheme.manrope(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: GlassTheme.lightOnSurface,
                      ),
                    ),
                    Text(
                      'Trend ${life.trendValue >= 0 ? '+' : ''}${life.trendValue.toStringAsFixed(1)}',
                      style: GlassTheme.manrope(
                        fontSize: 12,
                        color: GlassTheme.lightOnSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (life.coachingSentence.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: GlassTheme.lightOutlineVariant.withValues(alpha: 0.4),
                width: 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.format_quote,
                    color: GlassTheme.lightPrimary, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    life.coachingSentence,
                    style: GlassTheme.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: GlassTheme.lightOnSurface,
                      height: 1.45,
                    ).copyWith(fontStyle: FontStyle.italic),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _LuminaAiBanner extends StatelessWidget {
  final LifeModuleData life;
  const _LuminaAiBanner({required this.life});

  @override
  Widget build(BuildContext context) {
    final tip = life.aiSuggestions.isNotEmpty
        ? life.aiSuggestions.first
        : (life.insight.isNotEmpty
            ? life.insight
            : 'Your metrics look aligned across all pillars.');
    final extras = life.aiSuggestions.length > 1
        ? life.aiSuggestions.sublist(1)
        : const <String>[];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF0C0F0F),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      GlassTheme.lightPrimaryFixed.withValues(alpha: 0.25),
                ),
                child: const Icon(Icons.psychology,
                    color: GlassTheme.lightPrimaryFixed, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LUMINA AI INSIGHT',
                      style: GlassTheme.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: GlassTheme.lightPrimaryFixed,
                        letterSpacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'High-leverage next step',
                      style: GlassTheme.manrope(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            tip,
            style: GlassTheme.manrope(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.7),
              height: 1.45,
            ),
          ),
          if (extras.isNotEmpty) ...[
            const SizedBox(height: 14),
            for (final s in extras) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: GlassTheme.lightPrimaryFixed,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s,
                      style: GlassTheme.manrope(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.75),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ],
          const SizedBox(height: 18),
          GestureDetector(
            onTap: () => context.push('/life/insights'),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 22, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                'EXPLORE PLAN',
                style: GlassTheme.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0C0F0F),
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Shared six-axis radar painter
// ─────────────────────────────────────────────────────────────────────────────
class _RadarPainter extends CustomPainter {
  final StrategicRadarData radar;
  final Color stroke;
  final Color fill;
  final Color axis;
  final Color label;

  _RadarPainter({
    required this.radar,
    required this.stroke,
    required this.fill,
    required this.axis,
    required this.label,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 36;

    final values = <double>[
      (radar.freedom / 10).clamp(0.0, 1.0),
      (radar.discipline / 10).clamp(0.0, 1.0),
      (radar.growth / 10).clamp(0.0, 1.0),
      (radar.energy / 10).clamp(0.0, 1.0),
      (radar.alignment / 10).clamp(0.0, 1.0),
      (radar.satisfaction / 10).clamp(0.0, 1.0),
    ];
    const labels = [
      'FREE',
      'DISC',
      'GROW',
      'ENRG',
      'ALGN',
      'SATS',
    ];
    const n = 6;

    final axisPaint = Paint()
      ..color = axis
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Concentric rings
    for (int r = 1; r <= 4; r++) {
      final rr = radius * r / 4;
      final path = Path();
      for (int i = 0; i < n; i++) {
        final angle = -math.pi / 2 + (2 * math.pi * i / n);
        final dx = center.dx + rr * math.cos(angle);
        final dy = center.dy + rr * math.sin(angle);
        if (i == 0) {
          path.moveTo(dx, dy);
        } else {
          path.lineTo(dx, dy);
        }
      }
      path.close();
      canvas.drawPath(path, axisPaint);
    }

    // Axis spokes
    for (int i = 0; i < n; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / n);
      canvas.drawLine(
        center,
        Offset(center.dx + radius * math.cos(angle),
            center.dy + radius * math.sin(angle)),
        axisPaint,
      );
    }

    // Data polygon
    final dataPath = Path();
    for (int i = 0; i < n; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / n);
      final r = radius * values[i];
      final dx = center.dx + r * math.cos(angle);
      final dy = center.dy + r * math.sin(angle);
      if (i == 0) {
        dataPath.moveTo(dx, dy);
      } else {
        dataPath.lineTo(dx, dy);
      }
    }
    dataPath.close();

    canvas.drawPath(
      dataPath,
      Paint()
        ..color = fill
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      dataPath,
      Paint()
        ..color = stroke
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    // Vertex dots
    for (int i = 0; i < n; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / n);
      final r = radius * values[i];
      canvas.drawCircle(
        Offset(center.dx + r * math.cos(angle),
            center.dy + r * math.sin(angle)),
        3.5,
        Paint()..color = stroke,
      );
    }

    // Labels
    for (int i = 0; i < n; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / n);
      final lr = radius + 20;
      final lx = center.dx + lr * math.cos(angle);
      final ly = center.dy + lr * math.sin(angle);
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: GlassTheme.manrope(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: label,
            letterSpacing: 1.2,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
          canvas, Offset(lx - tp.width / 2, ly - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) =>
      oldDelegate.radar != radar;
}
