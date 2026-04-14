import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/home/domain/aggregators/strategic_aggregator.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/module_empty_state.dart';

/// FinanceScreen — birebir Stitch implementation.
///
/// Two layouts switched by [Brightness]:
///   - Dark  → Night Pulse "NEON_OS" finance dashboard (lime / violet on black)
///   - Light → LUMINA finance dashboard (deep purple on soft surface)
///
/// Live data is sourced from [strategicSummaryProvider].finance
/// (Riverpod → aggregators → Hive). All taps route through GoRouter using
/// the real `/finance/*` routes defined in `lib/app/routes/finance_routes.dart`.
class FinanceScreen extends ConsumerWidget {
  const FinanceScreen({super.key});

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
            icon: Icons.account_balance_wallet_outlined,
            title: 'Finance paneli yüklenemedi',
            subtitle:
                'Veriler yüklenirken bir sorun oluştu. Lütfen tekrar deneyin.',
            ctaLabel: 'Tekrar Dene',
            accentColor:
                isDark ? GlassTheme.primary : GlassTheme.lightPrimary,
            onCtaTap: () => ref.invalidate(strategicSummaryProvider),
          ),
          data: (summary) => isDark
              ? _NightPulseFinance(finance: summary.finance)
              : _LuminaFinance(finance: summary.finance),
        ),
      ),
    );
  }
}

// ─── shared helpers ──────────────────────────────────────────────────────────

String _compactUsd(double value) {
  final sign = value < 0 ? '-' : '';
  final v = value.abs();
  if (v >= 1e9) return '$sign\$${(v / 1e9).toStringAsFixed(2)}B';
  if (v >= 1e6) return '$sign\$${(v / 1e6).toStringAsFixed(2)}M';
  if (v >= 1e3) return '$sign\$${(v / 1e3).toStringAsFixed(1)}K';
  return '$sign\$${v.toStringAsFixed(0)}';
}

String _fullUsd(double value) {
  final sign = value < 0 ? '-' : '';
  final v = value.abs();
  final whole = v.truncate();
  final buf = StringBuffer();
  final s = whole.toString();
  for (int i = 0; i < s.length; i++) {
    final rem = s.length - i;
    buf.write(s[i]);
    if (rem > 1 && rem % 3 == 1) buf.write(',');
  }
  return '$sign\$${buf.toString()}';
}

IconData _iconForAsset(String key) {
  final k = key.toLowerCase();
  if (k.contains('crypto') || k.contains('btc') || k.contains('eth')) {
    return Icons.currency_bitcoin;
  }
  if (k.contains('stock') ||
      k.contains('equity') ||
      k.contains('index') ||
      k.contains('fund')) {
    return Icons.show_chart;
  }
  if (k.contains('real') || k.contains('estate') || k.contains('property')) {
    return Icons.apartment;
  }
  if (k.contains('cash') || k.contains('reserve') || k.contains('saving')) {
    return Icons.savings;
  }
  if (k.contains('bond')) return Icons.account_balance;
  if (k.contains('gold') || k.contains('commod')) return Icons.diamond;
  return Icons.pie_chart;
}

// ─────────────────────────────────────────────────────────────────────────────
//  NIGHT PULSE  —  dark "NEON_OS" Finance Dashboard
// ─────────────────────────────────────────────────────────────────────────────
class _NightPulseFinance extends StatelessWidget {
  final FinanceModuleData finance;
  const _NightPulseFinance({required this.finance});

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
            child: _NightPulseHero(finance: finance),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
            child: _NightPulseRiskMotor(finance: finance),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: _NightPulseFireProject(finance: finance),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _NightPulseAssetClusters(finance: finance),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: _NightPulseHealthNodes(finance: finance),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: _NightPulseStreamHistory(finance: finance),
          ),
        ),
        if (finance.aiSuggestions.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: _NightPulseAiInsight(
                message: finance.aiSuggestions.first,
                onTap: () => context.push('/finance/portfolio'),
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
              GestureDetector(
                onTap: () => context.pop(),
                child: Row(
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
              ),
              Row(
                children: [
                  _NpNavPill(
                      label: 'PULSE',
                      active: true,
                      onTap: () {}),
                  const SizedBox(width: 10),
                  _NpNavPill(
                      label: 'PORTFOLIO',
                      active: false,
                      onTap: () => context.push('/finance/portfolio')),
                ],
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

class _NpNavPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _NpNavPill(
      {required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: GlassTheme.manrope(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: active ? GlassTheme.primary : GlassTheme.textSecondary,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _NightPulseHero extends StatelessWidget {
  final FinanceModuleData finance;
  const _NightPulseHero({required this.finance});

  @override
  Widget build(BuildContext context) {
    final change = finance.todayChange;
    final positive = change >= 0;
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
                'TOTAL LIQUIDITY MATRIX',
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
        // Giant NET WORTH number
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            _fullUsd(finance.netWorth),
            style: GlassTheme.manrope(
              fontSize: 72,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -3.0,
              height: 0.95,
            ),
          ),
        ),
        const SizedBox(height: 20),
        // Velocity pulse
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF1F1F1F),
            borderRadius: BorderRadius.circular(14),
            border: const Border(
              left: BorderSide(color: GlassTheme.primary, width: 4),
            ),
          ),
          child: Row(
            children: [
              Icon(
                positive ? Icons.trending_up : Icons.trending_down,
                color: GlassTheme.primary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                '${positive ? '+' : ''}${change.toStringAsFixed(1)}%',
                style: GlassTheme.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.primary,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                '24H VELOCITY PULSE',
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
      ],
    );
  }
}

class _NightPulseRiskMotor extends StatelessWidget {
  final FinanceModuleData finance;
  const _NightPulseRiskMotor({required this.finance});

  @override
  Widget build(BuildContext context) {
    // Convert riskLevel text → 0..1 progress
    double pct;
    switch (finance.riskLevel.toLowerCase()) {
      case 'low':
      case 'conservative':
        pct = 0.25;
        break;
      case 'medium':
      case 'moderate':
        pct = 0.5;
        break;
      case 'high':
      case 'aggressive':
      case 'hyper-active':
        pct = 0.85;
        break;
      default:
        pct = 0.72;
    }
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: GlassTheme.glassPanel(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'RISK MOTOR',
                style: GlassTheme.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.primary,
                  letterSpacing: 1.2,
                ),
              ),
              const Icon(Icons.speed, color: GlassTheme.secondary, size: 22),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: Container(
              height: 14,
              color: const Color(0xFF353535),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: pct,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFABD600), GlassTheme.primary],
                      ),
                      borderRadius: BorderRadius.circular(99),
                      boxShadow: [
                        BoxShadow(
                          color:
                              GlassTheme.primary.withValues(alpha: 0.5),
                          blurRadius: 15,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'CONSERVATIVE',
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.textSecondary,
                ),
              ),
              Text(
                'HYPER-ACTIVE',
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          RichText(
            text: TextSpan(
              style: GlassTheme.manrope(
                fontSize: 13,
                color: GlassTheme.textSecondary,
                height: 1.5,
              ),
              children: [
                const TextSpan(text: 'Exposure level: '),
                TextSpan(
                  text: finance.riskLevel == '--'
                      ? 'Balanced'
                      : finance.riskLevel,
                  style: GlassTheme.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const TextSpan(text: '. Liquidity ratio '),
                TextSpan(
                  text: finance.liquidityRatio,
                  style: GlassTheme.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: GlassTheme.primary,
                  ),
                ),
                const TextSpan(text: ' · debt/assets '),
                TextSpan(
                  text: finance.debtAssetRatio,
                  style: GlassTheme.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: GlassTheme.secondary,
                  ),
                ),
                const TextSpan(text: '.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NightPulseFireProject extends StatelessWidget {
  final FinanceModuleData finance;
  const _NightPulseFireProject({required this.finance});

  @override
  Widget build(BuildContext context) {
    final pct = finance.financialFreedomProgress.clamp(0.0, 1.0);
    final pctInt = (pct * 100).round();
    final monthlyBurn = finance.netWorth > 0
        ? finance.netWorth * (1 - finance.savingsRate) / 120
        : 0.0;
    final yieldFlux =
        finance.yearlyChange != 0 ? finance.yearlyChange : finance.todayChange;
    final gap = finance.netWorth > 0
        ? finance.netWorth * (1 - pct).clamp(0.0, 1.0)
        : 0.0;

    return GestureDetector(
      onTap: () => context.push('/finance/goals'),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: GlassTheme.glassPanel(radius: 20),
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
                        'FIRE PROJECT',
                        style: GlassTheme.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        finance.isGrowthMode
                            ? 'Growth mode · compounding engaged'
                            : 'Preservation mode · capital shield',
                        style: GlassTheme.manrope(
                          fontSize: 11,
                          color: GlassTheme.textSecondary,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(99),
                    border:
                        Border.all(color: const Color(0x22FFFFFF), width: 1),
                  ),
                  child: Text(
                    '$pctInt%',
                    style: GlassTheme.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: GlassTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _NpStat(
                    label: 'BURN RATE',
                    value: '${_compactUsd(monthlyBurn)}/mo',
                    accent: Colors.white,
                  ),
                ),
                Expanded(
                  child: _NpStat(
                    label: 'YIELD FLUX',
                    value: '${yieldFlux.toStringAsFixed(2)}%',
                    accent: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _NpStat(
                    label: 'GAP TO EXIT',
                    value: _compactUsd(gap),
                    accent: GlassTheme.primary,
                  ),
                ),
                Expanded(
                  child: _NpStat(
                    label: 'SAVINGS RATE',
                    value:
                        '${(finance.savingsRate * 100).toStringAsFixed(0)}%',
                    accent: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NpStat extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;
  const _NpStat(
      {required this.label, required this.value, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GlassTheme.manrope(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: GlassTheme.textSecondary,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GlassTheme.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: accent,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}

class _NightPulseAssetClusters extends StatelessWidget {
  final FinanceModuleData finance;
  const _NightPulseAssetClusters({required this.finance});

  @override
  Widget build(BuildContext context) {
    final allocation = finance.assetAllocation.entries
        .where((e) => e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final palette = <Color>[
      GlassTheme.primary,
      GlassTheme.secondary,
      const Color(0xFFFFB3B5),
      const Color(0xFF8DD7FF),
      const Color(0xFFFFD166),
      const Color(0xFF353535),
    ];

    return GestureDetector(
      onTap: () => context.push('/finance/portfolio'),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: GlassTheme.glassPanel(radius: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: GlassTheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'ASSET CLUSTERS',
                  style: GlassTheme.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: GlassTheme.textSecondary,
                    letterSpacing: 2.0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 180,
              child: Center(
                child: SizedBox(
                  width: 180,
                  height: 180,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(180, 180),
                        painter: _NeonDonutPainter(
                          segments: allocation.isEmpty
                              ? [1.0]
                              : allocation.map((e) => e.value).toList(),
                          colors: allocation.isEmpty
                              ? [GlassTheme.primary.withValues(alpha: 0.2)]
                              : [
                                  for (int i = 0; i < allocation.length; i++)
                                    palette[i % palette.length]
                                ],
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${allocation.length}',
                            style: GlassTheme.manrope(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'TIERS',
                            style: GlassTheme.manrope(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: GlassTheme.textSecondary,
                              letterSpacing: 2.0,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (allocation.isEmpty)
              Text(
                'No allocation data yet. Log your first asset to seed the matrix.',
                style: GlassTheme.manrope(
                  fontSize: 12,
                  color: GlassTheme.textSecondary,
                ),
              )
            else
              for (int i = 0; i < allocation.length; i++) ...[
                _AssetRowDark(
                  label: allocation[i].key.toUpperCase(),
                  percent: allocation[i].value,
                  color: palette[i % palette.length],
                ),
                if (i != allocation.length - 1) const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }
}

class _AssetRowDark extends StatelessWidget {
  final String label;
  final double percent;
  final Color color;
  const _AssetRowDark(
      {required this.label, required this.percent, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: GlassTheme.manrope(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: GlassTheme.textSecondary,
              letterSpacing: 1.5,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          '${(percent * 100).toStringAsFixed(0)}%',
          style: GlassTheme.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _NeonDonutPainter extends CustomPainter {
  final List<double> segments;
  final List<Color> colors;
  _NeonDonutPainter({required this.segments, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 8;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final bg = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16;
    canvas.drawCircle(center, radius, bg);

    final total = segments.fold<double>(0.0, (a, b) => a + b);
    if (total <= 0) return;
    double start = -math.pi / 2;
    for (int i = 0; i < segments.length; i++) {
      final sweep = (segments[i] / total) * 2 * math.pi;
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..strokeCap = StrokeCap.butt
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3);
      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _NeonDonutPainter oldDelegate) =>
      oldDelegate.segments != segments || oldDelegate.colors != colors;
}

class _NightPulseHealthNodes extends StatelessWidget {
  final FinanceModuleData finance;
  const _NightPulseHealthNodes({required this.finance});

  @override
  Widget build(BuildContext context) {
    final indicators = finance.healthIndicators.entries.take(4).toList();
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: GlassTheme.glassPanel(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'HEALTH NODES',
                style: GlassTheme.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.textSecondary,
                  letterSpacing: 2.0,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF353535),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  'LIVE',
                  style: GlassTheme.manrope(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: GlassTheme.primary,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (indicators.isEmpty)
            Text(
              'No health nodes reporting yet.',
              style: GlassTheme.manrope(
                fontSize: 12,
                color: GlassTheme.textSecondary,
              ),
            )
          else
            for (int i = 0; i < indicators.length; i++) ...[
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i.isEven
                          ? GlassTheme.primary
                          : GlassTheme.secondary,
                      boxShadow: [
                        BoxShadow(
                          color: (i.isEven
                                  ? GlassTheme.primary
                                  : GlassTheme.secondary)
                              .withValues(alpha: 0.6),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      indicators[i].key.toUpperCase(),
                      style: GlassTheme.manrope(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.textSecondary,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  Text(
                    indicators[i].value,
                    style: GlassTheme.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              if (i != indicators.length - 1) const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }
}

class _NightPulseStreamHistory extends StatelessWidget {
  final FinanceModuleData finance;
  const _NightPulseStreamHistory({required this.finance});

  @override
  Widget build(BuildContext context) {
    final holdings = finance.topHoldings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'TOP HOLDINGS',
              style: GlassTheme.manrope(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
            GestureDetector(
              onTap: () => context.push('/finance/portfolio'),
              child: Text(
                'ARCHIVE_ACCESS',
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.primary,
                  letterSpacing: 2.0,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (holdings.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: GlassTheme.glassPanel(radius: 14),
            child: Text(
              'No holdings logged yet. Add your first position to begin streaming.',
              style: GlassTheme.manrope(
                fontSize: 12,
                color: GlassTheme.textSecondary,
              ),
            ),
          )
        else
          for (int i = 0; i < holdings.length; i++) ...[
            _HoldingRowDark(
              index: i + 1,
              holding: holdings[i],
            ),
            if (i != holdings.length - 1) const SizedBox(height: 8),
          ],
      ],
    );
  }
}

class _HoldingRowDark extends StatelessWidget {
  final int index;
  final TopHolding holding;
  const _HoldingRowDark({required this.index, required this.holding});

  @override
  Widget build(BuildContext context) {
    final positive = holding.plPercent >= 0;
    final accent = positive ? GlassTheme.primary : const Color(0xFFFFB3B5);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0x661F1F1F),
        borderRadius: BorderRadius.circular(14),
        border: const Border(
          left: BorderSide(color: GlassTheme.primary, width: 3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF353535),
            ),
            alignment: Alignment.center,
            child: Icon(_iconForAsset(holding.name),
                color: GlassTheme.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  holding.name.toUpperCase(),
                  style: GlassTheme.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'NODE_${index.toString().padLeft(2, '0')} · POSITION',
                  style: GlassTheme.manrope(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: GlassTheme.textSecondary,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _compactUsd(holding.price),
                style: GlassTheme.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: accent,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${positive ? '+' : ''}${holding.plPercent.toStringAsFixed(2)}%',
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.textSecondary,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NightPulseAiInsight extends StatelessWidget {
  final String message;
  final VoidCallback onTap;
  const _NightPulseAiInsight({required this.message, required this.onTap});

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
                    'AI SIGNAL',
                    style: GlassTheme.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: GlassTheme.primary,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    style: GlassTheme.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.35,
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
//  LUMINA  —  light Finance Dashboard
// ─────────────────────────────────────────────────────────────────────────────
class _LuminaFinance extends StatelessWidget {
  final FinanceModuleData finance;
  const _LuminaFinance({required this.finance});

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
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: _LuminaHero(finance: finance),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: _LuminaFireEngine(finance: finance),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: _LuminaRiskMotor(finance: finance),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: _LuminaCashVelocity(finance: finance),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: _LuminaPortfolioMix(finance: finance),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: _LuminaTopHoldings(finance: finance),
          ),
        ),
        if (finance.aiSuggestions.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: _LuminaAiTips(suggestions: finance.aiSuggestions),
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
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => context.pop(),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: GlassTheme.lightCard,
                      ),
                      child: const Icon(
                        Icons.payments,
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
              ),
              Row(
                children: [
                  _LuminaNavPill(
                      label: 'Finance',
                      active: true,
                      onTap: () {}),
                  const SizedBox(width: 14),
                  _LuminaNavPill(
                      label: 'Portfolio',
                      active: false,
                      onTap: () => context.push('/finance/portfolio')),
                ],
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

class _LuminaNavPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _LuminaNavPill(
      {required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label.toUpperCase(),
        style: GlassTheme.manrope(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: active
              ? GlassTheme.lightPrimary
              : GlassTheme.lightOnSurfaceVariant,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _LuminaHero extends StatelessWidget {
  final FinanceModuleData finance;
  const _LuminaHero({required this.finance});

  @override
  Widget build(BuildContext context) {
    final change = finance.todayChange;
    final positive = change >= 0;
    final history = finance.netWorthHistory;
    final bars = history.length >= 8
        ? history.sublist(history.length - 8)
        : history;
    final maxV = bars.isEmpty
        ? 1.0
        : bars.fold<double>(0.1, (a, b) => b > a ? b : a);
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(
            color: GlassTheme.lightPrimary.withValues(alpha: 0.08),
            blurRadius: 64,
            offset: const Offset(0, 32),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TOTAL NET WORTH',
            style: GlassTheme.manrope(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: GlassTheme.lightOnSurfaceVariant,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '\$',
                  style: GlassTheme.manrope(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: GlassTheme.lightPrimary,
                    height: 1.1,
                  ),
                ),
                Text(
                  _fullUsd(finance.netWorth).replaceAll('\$', ''),
                  style: GlassTheme.manrope(
                    fontSize: 56,
                    fontWeight: FontWeight.w900,
                    color: GlassTheme.lightOnSurface,
                    letterSpacing: -2.0,
                    height: 1.0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: positive
                      ? GlassTheme.lightSecondary.withValues(alpha: 0.15)
                      : GlassTheme.lightTertiary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      positive ? Icons.trending_up : Icons.trending_down,
                      color: positive
                          ? GlassTheme.lightSecondary
                          : GlassTheme.lightTertiary,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${positive ? '+' : ''}${change.toStringAsFixed(1)}%',
                      style: GlassTheme.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: positive
                            ? GlassTheme.lightSecondary
                            : GlassTheme.lightTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  'from last cycle',
                  style: GlassTheme.manrope(
                    fontSize: 12,
                    color: GlassTheme.lightOnSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.5),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Portfolio Growth',
                      style: GlassTheme.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.lightOnSurface,
                      ),
                    ),
                    Text(
                      'LIVE PULSE',
                      style: GlassTheme.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: GlassTheme.lightPrimary,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 90,
                  child: bars.isEmpty
                      ? Center(
                          child: Text(
                            'No history yet',
                            style: GlassTheme.manrope(
                              fontSize: 11,
                              color: GlassTheme.lightOnSurfaceVariant,
                            ),
                          ),
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: List.generate(bars.length, (i) {
                            final h = (bars[i] / maxV).clamp(0.1, 1.0);
                            final isPeak = i == bars.length - 1;
                            final color = isPeak
                                ? GlassTheme.lightPrimary
                                : GlassTheme.lightPrimary.withValues(
                                    alpha: (0.25 + (i / bars.length) * 0.55)
                                        .clamp(0.0, 1.0),
                                  );
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 3),
                                child: Container(
                                  height: 90 * h,
                                  decoration: BoxDecoration(
                                    color: color,
                                    borderRadius:
                                        BorderRadius.circular(99),
                                    boxShadow: isPeak
                                        ? [
                                            BoxShadow(
                                              color: GlassTheme.lightPrimary
                                                  .withValues(alpha: 0.4),
                                              blurRadius: 15,
                                            ),
                                          ]
                                        : null,
                                  ),
                                ),
                              ),
                            );
                          }),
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

class _LuminaCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  const _LuminaCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(24),
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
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
      child: child,
    );
    if (onTap == null) return card;
    return GestureDetector(onTap: onTap, child: card);
  }
}

class _LuminaFireEngine extends StatelessWidget {
  final FinanceModuleData finance;
  const _LuminaFireEngine({required this.finance});

  @override
  Widget build(BuildContext context) {
    final pct = finance.financialFreedomProgress.clamp(0.0, 1.0);
    final gap = finance.netWorth > 0
        ? finance.netWorth * (1 - pct).clamp(0.0, 1.0)
        : 0.0;
    return _LuminaCard(
      onTap: () => context.push('/finance/goals'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'FIRE Retirement Engine',
            style: GlassTheme.manrope(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: GlassTheme.lightOnSurface,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Predicting independence from current liquid flow & asset velocity.',
            style: GlassTheme.manrope(
              fontSize: 12,
              color: GlassTheme.lightOnSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SAVINGS RATE',
                      style: GlassTheme.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.lightOnSurfaceVariant,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(finance.savingsRate * 100).toStringAsFixed(0)}%',
                      style: GlassTheme.manrope(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: GlassTheme.lightTertiary,
                        letterSpacing: -1.5,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'GAP TO FREEDOM',
                      style: GlassTheme.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: GlassTheme.lightOnSurfaceVariant,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _compactUsd(gap),
                      style: GlassTheme.manrope(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: GlassTheme.lightOnSurface,
                        letterSpacing: -1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'PROGRESS TO FREEDOM',
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.lightOnSurfaceVariant,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                '${(pct * 100).toStringAsFixed(1)}%',
                style: GlassTheme.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.lightPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: Container(
              height: 12,
              color: GlassTheme.lightCard,
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: pct.clamp(0.02, 1.0),
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          GlassTheme.lightPrimary,
                          Color(0xFFC683FF),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LuminaRiskMotor extends StatelessWidget {
  final FinanceModuleData finance;
  const _LuminaRiskMotor({required this.finance});

  @override
  Widget build(BuildContext context) {
    double pct;
    String label;
    switch (finance.riskLevel.toLowerCase()) {
      case 'low':
      case 'conservative':
        pct = 0.25;
        label = 'LOW';
        break;
      case 'high':
      case 'aggressive':
        pct = 0.85;
        label = 'HIGH';
        break;
      case 'medium':
      case 'moderate':
        pct = 0.55;
        label = 'MED';
        break;
      default:
        pct = 0.4;
        label = finance.riskLevel == '--' ? 'BAL' : finance.riskLevel;
    }
    return _LuminaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Risk Motor',
                    style: GlassTheme.manrope(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: GlassTheme.lightOnSurface,
                    ),
                  ),
                  Text(
                    'Real-time portfolio volatility',
                    style: GlassTheme.manrope(
                      fontSize: 11,
                      color: GlassTheme.lightOnSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: GlassTheme.lightTertiary.withValues(alpha: 0.1),
                ),
                child: const Icon(Icons.speed,
                    color: GlassTheme.lightTertiary),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Center(
            child: SizedBox(
              width: 160,
              height: 160,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 160,
                    height: 160,
                    child: CircularProgressIndicator(
                      value: pct,
                      strokeWidth: 12,
                      strokeCap: StrokeCap.round,
                      backgroundColor: GlassTheme.lightCard,
                      valueColor: const AlwaysStoppedAnimation(
                          GlassTheme.lightTertiary),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: GlassTheme.manrope(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: GlassTheme.lightOnSurface,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'STABILITY',
                        style: GlassTheme.manrope(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: GlassTheme.lightOnSurfaceVariant,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: List.generate(4, (i) {
              final active = i / 4 < pct;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: active
                          ? GlassTheme.lightSecondary
                          : GlassTheme.lightCard,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _LuminaCashVelocity extends StatelessWidget {
  final FinanceModuleData finance;
  const _LuminaCashVelocity({required this.finance});

  @override
  Widget build(BuildContext context) {
    final income = finance.netWorth * finance.savingsRate.clamp(0.0, 1.0) / 12;
    final expense = finance.netWorth * (1 - finance.savingsRate) / 120;
    final total = income + expense;
    final incomePct = total > 0 ? income / total : 0.5;
    final expensePct = total > 0 ? expense / total : 0.5;
    return _LuminaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CASH VELOCITY',
            style: GlassTheme.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: GlassTheme.lightOnSurfaceVariant,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          _CashRow(
            label: 'Monthly Income',
            value: '+${_compactUsd(income)}',
            pct: incomePct,
            color: GlassTheme.lightSecondary,
          ),
          const SizedBox(height: 18),
          _CashRow(
            label: 'Monthly Expenses',
            value: '-${_compactUsd(expense)}',
            pct: expensePct,
            color: GlassTheme.lightTertiary,
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'LIQUIDITY RATIO',
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.lightOnSurfaceVariant,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                finance.liquidityRatio,
                style: GlassTheme.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.lightPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'DEBT / ASSETS',
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.lightOnSurfaceVariant,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                finance.debtAssetRatio,
                style: GlassTheme.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.lightTertiary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CashRow extends StatelessWidget {
  final String label;
  final String value;
  final double pct;
  final Color color;
  const _CashRow({
    required this.label,
    required this.value,
    required this.pct,
    required this.color,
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
              value,
              style: GlassTheme.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: Container(
            height: 8,
            color: GlassTheme.lightCard,
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: pct.clamp(0.02, 1.0),
                child: Container(color: color),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LuminaPortfolioMix extends StatelessWidget {
  final FinanceModuleData finance;
  const _LuminaPortfolioMix({required this.finance});

  @override
  Widget build(BuildContext context) {
    final allocation = finance.assetAllocation.entries
        .where((e) => e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final palette = <Color>[
      GlassTheme.lightPrimary,
      GlassTheme.lightSecondary,
      GlassTheme.lightTertiary,
      const Color(0xFFFF9800),
      const Color(0xFF0091EA),
      GlassTheme.lightOnSurfaceVariant,
    ];

    return _LuminaCard(
      onTap: () => context.push('/finance/portfolio'),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'PORTFOLIO MIX',
                style: GlassTheme.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.lightOnSurfaceVariant,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                'VIEW ALL',
                style: GlassTheme.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.lightPrimary,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (allocation.isEmpty)
            Text(
              'No allocation yet. Add your first asset to begin.',
              style: GlassTheme.manrope(
                fontSize: 12,
                color: GlassTheme.lightOnSurfaceVariant,
              ),
            )
          else ...[
            // Stacked bar preview
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: SizedBox(
                height: 14,
                child: Row(
                  children: [
                    for (int i = 0; i < allocation.length; i++)
                      Expanded(
                        flex: (allocation[i].value * 1000).round().clamp(1, 1000),
                        child: Container(color: palette[i % palette.length]),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            for (int i = 0; i < allocation.length; i++) ...[
              _AssetRowLight(
                icon: _iconForAsset(allocation[i].key),
                label: allocation[i].key,
                percent: allocation[i].value,
                amount: finance.netWorth * allocation[i].value,
                color: palette[i % palette.length],
              ),
              if (i != allocation.length - 1) const SizedBox(height: 12),
            ],
          ],
        ],
      ),
    );
  }
}

class _AssetRowLight extends StatelessWidget {
  final IconData icon;
  final String label;
  final double percent;
  final double amount;
  final Color color;
  const _AssetRowLight({
    required this.icon,
    required this.label,
    required this.percent,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GlassTheme.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.lightOnSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '${(percent * 100).toStringAsFixed(1)}% of portfolio',
                style: GlassTheme.manrope(
                  fontSize: 11,
                  color: GlassTheme.lightOnSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Text(
          _compactUsd(amount),
          style: GlassTheme.manrope(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            color: GlassTheme.lightOnSurface,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

class _LuminaTopHoldings extends StatelessWidget {
  final FinanceModuleData finance;
  const _LuminaTopHoldings({required this.finance});

  @override
  Widget build(BuildContext context) {
    final holdings = finance.topHoldings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Top Holdings',
              style: GlassTheme.manrope(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: GlassTheme.lightOnSurface,
                letterSpacing: -0.5,
              ),
            ),
            GestureDetector(
              onTap: () => context.push('/finance/portfolio'),
              child: Row(
                children: [
                  Text(
                    'VIEW ALL',
                    style: GlassTheme.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: GlassTheme.lightPrimary,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward,
                      size: 14, color: GlassTheme.lightPrimary),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (holdings.isEmpty)
          _LuminaCard(
            child: Text(
              'No holdings logged yet.',
              style: GlassTheme.manrope(
                fontSize: 12,
                color: GlassTheme.lightOnSurfaceVariant,
              ),
            ),
          )
        else
          for (int i = 0; i < holdings.length; i++) ...[
            _HoldingRowLight(holding: holdings[i]),
            if (i != holdings.length - 1) const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _HoldingRowLight extends StatelessWidget {
  final TopHolding holding;
  const _HoldingRowLight({required this.holding});

  @override
  Widget build(BuildContext context) {
    final positive = holding.plPercent >= 0;
    final color = positive
        ? GlassTheme.lightSecondary
        : GlassTheme.lightTertiary;
    return _LuminaCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: GlassTheme.lightPrimary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(_iconForAsset(holding.name),
                color: GlassTheme.lightPrimary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  holding.name,
                  style: GlassTheme.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: GlassTheme.lightOnSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Position value',
                  style: GlassTheme.manrope(
                    fontSize: 11,
                    color: GlassTheme.lightOnSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _compactUsd(holding.price),
                style: GlassTheme.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.lightOnSurface,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${positive ? '+' : ''}${holding.plPercent.toStringAsFixed(2)}%',
                  style: GlassTheme.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LuminaAiTips extends StatelessWidget {
  final List<String> suggestions;
  const _LuminaAiTips({required this.suggestions});

  @override
  Widget build(BuildContext context) {
    return _LuminaCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: GlassTheme.lightPrimary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.auto_awesome,
                    color: GlassTheme.lightPrimary, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'AI Signals',
                style: GlassTheme.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: GlassTheme.lightOnSurface,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (int i = 0; i < suggestions.length && i < 3; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: GlassTheme.lightPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    suggestions[i],
                    style: GlassTheme.manrope(
                      fontSize: 13,
                      color: GlassTheme.lightOnSurface,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
            if (i != (suggestions.length - 1).clamp(0, 2))
              const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
