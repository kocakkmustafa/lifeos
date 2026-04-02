import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

import 'package:lifeos/features/life/providers/life_provider.dart';
import 'package:lifeos/features/life/providers/life_dashboard_provider.dart';
import 'package:lifeos/features/life/widgets/radar_hexagon_widget.dart';
import 'package:lifeos/features/life/models/life_models.dart';
import 'package:lifeos/features/life/screens/lifestyle_activities_screen.dart';
import 'package:lifeos/shared/widgets/ai_micro_tip.dart';
import 'package:lifeos/shared/widgets/module_empty_state.dart';

class LifeDashboardScreen extends ConsumerWidget {
  const LifeDashboardScreen({super.key});

  static const _accent = GlassTheme.lifeColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(lifeProvider);
    final vm = ref.watch(lifeDashboardVMProvider);

    if (state.isLoading) {
      return const Scaffold(
        backgroundColor: GlassTheme.bgPrimary,
        body: Center(child: CircularProgressIndicator(color: _accent)),
      );
    }

    final isEmpty = state.visions.isEmpty && state.projects.isEmpty;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: MarbleBackground(
        child: isEmpty
            ? SafeArea(
                child: ModuleEmptyState(
                  icon: Icons.spa_outlined,
                  title: 'Ya\u015fam panonuz bo\u015f',
                  subtitle: 'Vizyonunuzu ve projelerinizi belirleyerek hayat\u0131n\u0131z\u0131 y\u00f6netmeye ba\u015flay\u0131n.',
                  ctaLabel: 'Kurulumu Ba\u015flat',
                  accentColor: GlassTheme.lifeColor,
                  onCtaTap: () => Navigator.pushNamed(context, '/onboarding/life'),
                ),
              )
            : CustomScrollView(
          slivers: [
            // ── App Bar ──────────────────────────────────────────────
            SliverAppBar(
              backgroundColor: Colors.transparent,
              floating: true,
              title: const Text('Life Command Center',
                  style: TextStyle(
                      color: GlassTheme.textPrimary, fontWeight: FontWeight.bold)),
              actions: [
                IconButton(
                  icon: const Icon(Icons.tune, color: GlassTheme.textSecondary),
                  tooltip: 'Update Life Setup',
                  onPressed: () =>
                      Navigator.pushNamed(context, '/onboarding/life'),
                ),
                IconButton(
                  icon: const Icon(Icons.movie_filter_outlined,
                      color: GlassTheme.textSecondary),
                  tooltip: 'Lifestyle Hub',
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const LifestyleActivitiesScreen())),
                ),
              ],
            ),

            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // ── AI Micro Tip ─────────────────────────────────
                  const AiMicroTip(
                    message: 'Haftal\u0131k hedeflerinin %60\'\u0131n\u0131 tamamlad\u0131n. Biraz daha gayret!',
                    module: 'life',
                  ),
                  const SizedBox(height: 16),

                  // ── SECTION 1: Life Score Header ────────────────────
                  _buildLifeScoreHeader(
                      vm.formattedLifeScore,
                      vm.weeklyDelta,
                      vm.deltaSign,
                      vm.formattedWeeklyDelta,
                      vm.motivationalSubtitle),
                  const SizedBox(height: 24),

                  // ── SECTION 2: Radar Hexagon ────────────────────────
                  _buildRadarSection(vm.radarAxes),
                  const SizedBox(height: 24),

                  // ── SECTION 3: Current Focus ────────────────────────
                  _buildCurrentFocus(state.visions.firstOrNull),
                  const SizedBox(height: 24),

                  // ── SECTION 4: Long Term Stack ──────────────────────
                  _buildLongTermStack(state.projects),
                  const SizedBox(height: 24),

                  // ── SECTION 5: Momentum Analytics ───────────────────
                  _buildMomentum(state.alignmentScore),
                  const SizedBox(height: 24),

                  // ── SECTION 6: Cross-Module Insights ────────────────
                  _buildCrossModuleInsights(state),
                  const SizedBox(height: 24),

                  // ── SECTION 7: Daily Alignment Strip ────────────────
                  _buildAlignmentStrip(vm.alignmentHistory),
                  const SizedBox(height: 24),

                  // ── SECTION 8: Strategic Message ────────────────────
                  _buildStrategicMessage(vm.strategicMessage),
                  const SizedBox(height: 40),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── SECTION 1: Life Score Header ────────────────────────────────────

  Widget _buildLifeScoreHeader(String formattedScore, double weeklyDelta,
      String deltaSign, String formattedDelta, String subtitle) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _accent.withValues(alpha: 0.25),
            GlassTheme.bgSecondary.withValues(alpha: 0.6)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accent.withValues(alpha: 0.2)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(formattedScore,
                    style: const TextStyle(
                        color: GlassTheme.textPrimary,
                        fontSize: 56,
                        fontWeight: FontWeight.w800,
                        height: 1)),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Life Score',
                        style: TextStyle(color: GlassTheme.textSecondary, fontSize: 14)),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: weeklyDelta >= 0
                            ? Colors.green.withValues(alpha: 0.15)
                            : Colors.red.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$deltaSign$formattedDelta',
                        style: TextStyle(
                          color: weeklyDelta >= 0
                              ? GlassTheme.success
                              : GlassTheme.error,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: const TextStyle(
                      color: GlassTheme.textTertiary, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }



  // ── SECTION 2: Radar Hexagon ────────────────────────────────────────

  Widget _buildRadarSection(Map<String, double> axes) {
    return _GlassCard(
      child: Column(
        children: [
          const Text('Life Balance',
              style: TextStyle(
                  color: GlassTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          Center(child: RadarHexagonWidget(axes: axes, size: 240)),
        ],
      ),
    );
  }

  // ── SECTION 3: Current Focus ────────────────────────────────────────

  Widget _buildCurrentFocus(LifeVision? vision) {
    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.track_changes, color: _accent, size: 18),
              SizedBox(width: 8),
              Text('This Year Focus',
                  style: TextStyle(
                      color: GlassTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            vision?.desiredLifestyle ??
                'Complete your Life onboarding to set your vision.',
            style: const TextStyle(color: GlassTheme.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: const LinearProgressIndicator(
              value: 0.35,
              backgroundColor: GlassTheme.bgTertiary,
              color: _accent,
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 4),
          const Align(
            alignment: Alignment.centerRight,
            child: Text('35% aligned',
                style: TextStyle(color: GlassTheme.textTertiary, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  // ── SECTION 4: Long Term Stack ──────────────────────────────────────

  Widget _buildLongTermStack(List<LifeProject> projects) {
    if (projects.isEmpty) {
      return _GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Active Projects',
                style: TextStyle(
                    color: GlassTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            const Text('No projects yet. Add goals during onboarding.',
                style: TextStyle(color: GlassTheme.textTertiary)),
          ],
        ),
      );
    }

    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Active Projects',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...projects.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 36,
                      height: 36,
                      child: CircularProgressIndicator(
                        value: p.progress,
                        backgroundColor: GlassTheme.bgTertiary,
                        color: _accent,
                        strokeWidth: 3,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.title,
                              style: const TextStyle(
                                  color: GlassTheme.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14)),
                          Text('${(p.progress * 100).toInt()}% complete',
                              style: const TextStyle(
                                  color: GlassTheme.textTertiary, fontSize: 12)),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right,
                        color: GlassTheme.textTertiary.withValues(alpha: 0.5), size: 18),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  // ── SECTION 5: Momentum Analytics ───────────────────────────────────

  Widget _buildMomentum(LifeMetric alignment) {
    final isUp = alignment.trend >= 0;
    return _GlassCard(
      child: Row(
        children: [
          Icon(
            isUp ? Icons.trending_up : Icons.trending_down,
            color: isUp ? GlassTheme.success : GlassTheme.error,
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Momentum',
                    style: TextStyle(
                        color: GlassTheme.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  isUp
                      ? 'Momentum building. Keep pushing.'
                      : 'Stability slipping. Refocus.',
                  style: TextStyle(
                      color: isUp
                          ? GlassTheme.success.withValues(alpha: 0.7)
                          : GlassTheme.error.withValues(alpha: 0.7),
                      fontSize: 13),
                ),
              ],
            ),
          ),
          Text(
            '${alignment.trend >= 0 ? "+" : ""}${alignment.trend.toStringAsFixed(1)}',
            style: TextStyle(
              color: isUp ? GlassTheme.success : GlassTheme.error,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ── SECTION 6: Cross-Module Insights ────────────────────────────────

  Widget _buildCrossModuleInsights(LifeState state) {
    final insights = [
      _InsightData('Health', Icons.favorite, state.energyBalance.value,
          GlassTheme.healthColor),
      _InsightData('Finance', Icons.account_balance_wallet,
          state.freedomScore.value, GlassTheme.financeColor),
      _InsightData('Education', Icons.school, state.growthIndex.value,
          GlassTheme.educationColor),
      _InsightData('Discipline', Icons.bolt, state.disciplineIndex.value,
          GlassTheme.warning),
    ];

    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Module Pulse',
              style: TextStyle(
                  color: GlassTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: insights.map((i) => _buildInsightTile(i)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightTile(_InsightData data) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: data.color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(data.icon, color: data.color, size: 20),
        ),
        const SizedBox(height: 6),
        Text(data.value.toStringAsFixed(1),
            style: const TextStyle(
                color: GlassTheme.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 14)),
        Text(data.label,
            style: const TextStyle(color: GlassTheme.textTertiary, fontSize: 10)),
      ],
    );
  }

  // ── SECTION 7: Daily Alignment Strip ────────────────────────────────

  Widget _buildAlignmentStrip(List<double> alignmentHistory) {
    if (alignmentHistory.isEmpty) return const SizedBox.shrink();

    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('14-Day Alignment',
              style: TextStyle(
                  color: GlassTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Row(
            children: alignmentHistory.map((score) {
              final aligned = score >= 70;
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  height: 8,
                  decoration: BoxDecoration(
                    color: aligned ? _accent : GlassTheme.bgElevated,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 6),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('14d ago',
                  style: TextStyle(color: GlassTheme.textTertiary, fontSize: 10)),
              Text('Today',
                  style: TextStyle(color: GlassTheme.textTertiary, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  // ── SECTION 8: Strategic Message ────────────────────────────────────

  Widget _buildStrategicMessage(String message) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _accent.withValues(alpha: 0.08),
            Colors.transparent,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _accent.withValues(alpha: 0.15)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(Icons.lightbulb_outline,
                    color: _accent.withValues(alpha: 0.7), size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(message,
                      style: const TextStyle(
                          color: GlassTheme.textSecondary,
                          fontSize: 13)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Glass Card helper ─────────────────────────────────────────────────

class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: GlassTheme.cardDecoration(radius: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: child,
          ),
        ),
      ),
    );
  }
}

// Helper
class _InsightData {
  final String label;
  final IconData icon;
  final double value;
  final Color color;
  const _InsightData(this.label, this.icon, this.value, this.color);
}
