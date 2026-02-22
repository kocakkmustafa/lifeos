import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/life_provider.dart';
import 'widgets/radar_hexagon_widget.dart';
import 'models/life_models.dart';
import 'screens/freedom_simulator_screen.dart';
import 'screens/lifestyle_activities_screen.dart';

class LifeDashboardScreen extends ConsumerWidget {
  const LifeDashboardScreen({super.key});

  static const _bgColor = Color(0xFF0F1115);
  static const _surfaceColor = Color(0xFF1A1D24);
  static const _accent = Color(0xFFA159D7);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(lifeProvider);

    if (state.isLoading) {
      return Scaffold(
        backgroundColor: _bgColor,
        body: const Center(child: CircularProgressIndicator(color: _accent)),
      );
    }

    // Compute mock radar axes from existing metrics
    final radarAxes = {
      'Health': state.energyBalance.value.clamp(0.0, 10.0),
      'Finance': state.freedomScore.value.clamp(0.0, 10.0),
      'Education': state.growthIndex.value.clamp(0.0, 10.0),
      'Mindset': state.alignmentScore.value.clamp(0.0, 10.0),
      'Growth': state.growthIndex.value.clamp(0.0, 10.0),
      'Discipline': state.disciplineIndex.value.clamp(0.0, 10.0),
    };

    // Life score (simplified composite)
    final lifeScore = (
      state.lifeSatisfaction.value * 10 +
      state.freedomScore.value * 10 +
      state.growthIndex.value * 10 +
      state.alignmentScore.value * 10 +
      state.disciplineIndex.value * 10
    ) / 5;

    return Scaffold(
      backgroundColor: _bgColor,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ──────────────────────────────────────────────
          SliverAppBar(
            backgroundColor: _bgColor,
            floating: true,
            title: const Text('Life Command Center',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            actions: [
              IconButton(
                icon: const Icon(Icons.tune, color: Colors.white54),
                tooltip: 'Update Life Setup',
                onPressed: () => Navigator.pushNamed(context, '/onboarding/life'),
              ),
              IconButton(
                icon: const Icon(Icons.movie_filter_outlined, color: Colors.white54),
                tooltip: 'Lifestyle Hub',
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const LifestyleActivitiesScreen())),
              ),
            ],
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── SECTION 1: Life Score Header ────────────────────
                _buildLifeScoreHeader(lifeScore, state.lifeSatisfaction.trend),
                const SizedBox(height: 24),

                // ── SECTION 2: Radar Hexagon ────────────────────────
                _buildRadarSection(radarAxes),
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
                _buildAlignmentStrip(),
                const SizedBox(height: 24),

                // ── SECTION 8: Strategic Message ────────────────────
                _buildStrategicMessage(radarAxes),
                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ── SECTION 1: Life Score Header ────────────────────────────────────

  Widget _buildLifeScoreHeader(double score, double weeklyDelta) {
    final formattedScore = score.clamp(0, 100).toStringAsFixed(1);
    final deltaSign = weeklyDelta >= 0 ? '+' : '';
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_accent.withValues(alpha: 0.25), _surfaceColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accent.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(formattedScore,
              style: const TextStyle(
                  color: Colors.white, fontSize: 56, fontWeight: FontWeight.w800, height: 1)),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Life Score',
                  style: TextStyle(color: Colors.white54, fontSize: 14)),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: weeklyDelta >= 0
                      ? Colors.green.withValues(alpha: 0.15)
                      : Colors.red.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$deltaSign${weeklyDelta.toStringAsFixed(1)}',
                  style: TextStyle(
                    color: weeklyDelta >= 0 ? Colors.greenAccent : Colors.redAccent,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _getMotivationalSubtitle(score),
            style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 13),
          ),
        ],
      ),
    );
  }

  String _getMotivationalSubtitle(double score) {
    if (score >= 80) return 'Operating at peak. Stay relentless.';
    if (score >= 60) return 'Strong foundation. Push for mastery.';
    if (score >= 40) return 'Building momentum. Stay consistent.';
    return 'Plant the seeds. Every day counts.';
  }

  // ── SECTION 2: Radar Hexagon ────────────────────────────────────────

  Widget _buildRadarSection(Map<String, double> axes) {
    return _GlassCard(
      child: Column(
        children: [
          const Text('Life Balance', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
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
          Row(
            children: [
              Icon(Icons.track_changes, color: _accent, size: 18),
              const SizedBox(width: 8),
              const Text('This Year Focus',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            vision?.desiredLifestyle ?? 'Complete your Life onboarding to set your vision.',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: 0.35,
              backgroundColor: _surfaceColor,
              color: _accent,
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 4),
          const Align(
            alignment: Alignment.centerRight,
            child: Text('35% aligned', style: TextStyle(color: Colors.white38, fontSize: 11)),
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
            const Text('Active Projects', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Text('No projects yet. Add goals during onboarding.', style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      );
    }

    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Active Projects', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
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
                    backgroundColor: _surfaceColor,
                    color: _accent,
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                      Text('${(p.progress * 100).toInt()}% complete',
                          style: const TextStyle(color: Colors.white38, fontSize: 12)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white24, size: 18),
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
            color: isUp ? Colors.greenAccent : Colors.redAccent,
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Momentum', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  isUp ? 'Momentum building. Keep pushing.' : 'Stability slipping. Refocus.',
                  style: TextStyle(color: isUp ? Colors.greenAccent.withValues(alpha: 0.7) : Colors.redAccent.withValues(alpha: 0.7), fontSize: 13),
                ),
              ],
            ),
          ),
          Text(
            '${alignment.trend >= 0 ? "+" : ""}${alignment.trend.toStringAsFixed(1)}',
            style: TextStyle(
              color: isUp ? Colors.greenAccent : Colors.redAccent,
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
      _InsightData('Health', Icons.favorite, state.energyBalance.value, Colors.redAccent),
      _InsightData('Finance', Icons.account_balance_wallet, state.freedomScore.value, Colors.greenAccent),
      _InsightData('Education', Icons.school, state.growthIndex.value, Colors.blueAccent),
      _InsightData('Discipline', Icons.bolt, state.disciplineIndex.value, Colors.orangeAccent),
    ];

    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Module Pulse', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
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
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
        Text(data.label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
      ],
    );
  }

  // ── SECTION 7: Daily Alignment Strip ────────────────────────────────

  Widget _buildAlignmentStrip() {
    // Mock 14-day alignment data
    final days = List.generate(14, (i) => (50 + (i * 5) % 30 + (i.isEven ? 20 : 0)).toDouble());

    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('14-Day Alignment', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Row(
            children: days.map((score) {
              final aligned = score >= 70;
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  height: 8,
                  decoration: BoxDecoration(
                    color: aligned ? _accent : const Color(0xFF2A2D35),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('14d ago', style: TextStyle(color: Colors.grey.shade700, fontSize: 10)),
              Text('Today', style: TextStyle(color: Colors.grey.shade700, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  // ── SECTION 8: Strategic Message ────────────────────────────────────

  Widget _buildStrategicMessage(Map<String, double> axes) {
    // Find weakest axis
    String weakest = 'Health';
    double weakestVal = 10;
    String strongest = 'Health';
    double strongestVal = 0;
    for (final e in axes.entries) {
      if (e.value < weakestVal) {
        weakestVal = e.value;
        weakest = e.key;
      }
      if (e.value > strongestVal) {
        strongestVal = e.value;
        strongest = e.key;
      }
    }

    final message = '$weakest progress lags behind $strongest. Consider rebalancing effort.';

    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Row(
        children: [
          Icon(Icons.lightbulb_outline, color: _accent.withValues(alpha: 0.7), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(message, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13)),
          ),
        ],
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D24),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: child,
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
