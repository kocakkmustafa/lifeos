import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';
import 'package:lifeos/features/home/presentation/widgets/strategic_grid_card.dart';

class LifeCenterCard extends StatelessWidget {
  final LifeModuleData data;

  const LifeCenterCard({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return StrategicGridCard(
      title: 'Life Center',
      icon: Icons.track_changes,
      primaryKpi: '',
      kpiLabel: '',
      secondaryStats: const [],
      miniChart: _buildCollapsedContent(),
      expandedContent: _buildExpandedContent(),
      onNavigate: () => context.go('/life-center'),
    );
  }

  // ─────────────────────────── COLLAPSED ───────────────────────────────────────

  Widget _buildCollapsedContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Row 1: Life Score (left) + Radar (right)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // LEFT: Life Score + Short-term Goal
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Life Score
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${data.lifeScore}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w200,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 3),
                        child: Text('/100',
                            style:
                                TextStyle(color: Colors.white24, fontSize: 13)),
                      ),
                      const SizedBox(width: 8),
                      // 7D trend
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Row(
                          children: [
                            Icon(
                              data.lifeScoreTrend >= 0
                                  ? Icons.trending_up
                                  : Icons.trending_down,
                              color: data.lifeScoreTrend >= 0
                                  ? Colors.greenAccent
                                  : Colors.redAccent,
                              size: 14,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '${data.lifeScoreTrend >= 0 ? "+" : ""}${data.lifeScoreTrend.toStringAsFixed(1)}',
                              style: TextStyle(
                                color: data.lifeScoreTrend >= 0
                                    ? Colors.greenAccent
                                    : Colors.redAccent,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Text('Life Score',
                      style: TextStyle(color: Colors.white38, fontSize: 10)),

                  const SizedBox(height: 14),

                  // Short-term Goal Progress
                  if (data.shortTermGoalTitle.isNotEmpty) ...[
                    Text(
                      data.shortTermGoalTitle,
                      style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w500),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Stack(
                            children: [
                              Container(
                                height: 5,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(2.5),
                                ),
                              ),
                              FractionallySizedBox(
                                widthFactor:
                                    data.shortTermGoalProgress.clamp(0.0, 1.0),
                                child: Container(
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: Colors.purpleAccent,
                                    borderRadius: BorderRadius.circular(2.5),
                                    boxShadow: [
                                      BoxShadow(
                                          color: Colors.purpleAccent
                                              .withValues(alpha: 0.5),
                                          blurRadius: 6),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${(data.shortTermGoalProgress * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                              color: Colors.purpleAccent,
                              fontSize: 11,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(width: 8),

            // RIGHT: Mini Radar
            Expanded(
              flex: 4,
              child: SizedBox(
                height: 100,
                child: _buildMiniRadar(data.subRadarData),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ─────────────────────────── EXPANDED ────────────────────────────────────────

  Widget _buildExpandedContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Long-term Goals
        const Text('Long-term Goals',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13)),
        const SizedBox(height: 10),
        ...data.longTermGoals.map((g) => _buildGoalBlock(g)),

        const SizedBox(height: 16),

        // 2. Coaching Sentence
        if (data.coachingSentence.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.purpleAccent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: Colors.purpleAccent.withValues(alpha: 0.2)),
            ),
            child: Text(
              data.coachingSentence,
              style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  height: 1.4),
            ),
          ),
      ],
    );
  }

  Widget _buildGoalBlock(LongTermGoal goal) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.purpleAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(goal.horizon,
                    style: const TextStyle(
                        color: Colors.purpleAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  goal.title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${(goal.progress * 100).toStringAsFixed(0)}%',
                style: const TextStyle(color: Colors.white38, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Stack(
            children: [
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              FractionallySizedBox(
                widthFactor: goal.progress.clamp(0.0, 1.0),
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.purpleAccent,
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.purpleAccent.withValues(alpha: 0.5),
                          blurRadius: 6,
                          spreadRadius: 0),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            goal.summary,
            style: const TextStyle(color: Colors.white30, fontSize: 10),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ─────────────────────────── HELPERS ─────────────────────────────────────────

  Widget _buildMiniRadar(StrategicRadarData radar) {
    return RadarChart(
      RadarChartData(
        radarTouchData: RadarTouchData(enabled: false),
        dataSets: [
          RadarDataSet(
            fillColor: Colors.purpleAccent.withValues(alpha: 0.2),
            borderColor: Colors.purpleAccent.withValues(alpha: 0.7),
            entryRadius: 0,
            borderWidth: 1.5,
            dataEntries: [
              RadarEntry(value: radar.freedom),
              RadarEntry(value: radar.discipline),
              RadarEntry(value: radar.growth),
              RadarEntry(value: radar.energy),
              RadarEntry(value: radar.alignment),
              RadarEntry(value: radar.satisfaction),
            ],
          ),
        ],
        radarBackgroundColor: Colors.transparent,
        borderData: FlBorderData(show: false),
        radarBorderData: const BorderSide(color: Colors.transparent),
        titlePositionPercentageOffset: 0.15,
        titleTextStyle: const TextStyle(color: Colors.white24, fontSize: 8),
        getTitle: (index, angle) {
          const titles = ['Free', 'Disc', 'Grow', 'Enrg', 'Algn', 'Sat'];
          return RadarChartTitle(text: titles[index]);
        },
        tickCount: 1,
        ticksTextStyle: const TextStyle(fontSize: 0),
        gridBorderData:
            BorderSide(color: Colors.white.withValues(alpha: 0.08), width: 1),
      ),
    );
  }
}
