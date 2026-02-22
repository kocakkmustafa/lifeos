import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../home/domain/models/strategic_models.dart';
import '../../../../home/presentation/widgets/glass_container.dart';

class FutureProjectionCard extends StatefulWidget {
  final List<FutureProjection> projections;

  const FutureProjectionCard({super.key, required this.projections});

  @override
  State<FutureProjectionCard> createState() => _FutureProjectionCardState();
}

class _FutureProjectionCardState extends State<FutureProjectionCard> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: widget.projections.length, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentIndex = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.projections.isEmpty) return const SizedBox.shrink();
    
    final currentProjection = widget.projections[_currentIndex];

    return GlassContainer(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Header ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'FUTURE PROJECTION SIMULATOR',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 10,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(Icons.timeline, color: Colors.white.withValues(alpha: 0.2), size: 16),
              ],
            ),
          ),
          
          // ─── Tabs ────────────────────────────────────────────────
          TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            dividerColor: Colors.transparent,
            indicatorColor: Colors.purpleAccent,
            indicatorSize: TabBarIndicatorSize.label,
            labelColor: Colors.purpleAccent,
            unselectedLabelColor: Colors.white38,
            labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            tabs: widget.projections.map((p) => Tab(text: p.scenarioName)).toList(),
          ),
          const SizedBox(height: 16),

          // ─── Metrics ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMetric('Net Worth', '\$${(currentProjection.projectedNetWorth/1000).toStringAsFixed(0)}k', Colors.blueAccent),
                _buildMetric('Body Fat', '${currentProjection.projectedBodyFat}%', Colors.greenAccent),
                _buildMetric('LifeOS Index', '${currentProjection.projectedLifeScore.round()}', Colors.purpleAccent),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ─── Chart ───────────────────────────────────────────────
          SizedBox(
            height: 180,
            child: Padding(
              padding: const EdgeInsets.only(right: 24, left: 12),
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => Colors.black87,
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          return LineTooltipItem(
                            spot.y.toStringAsFixed(0),
                            TextStyle(color: spot.bar.color, fontWeight: FontWeight.bold),
                          );
                        }).toList();
                      },
                    ),
                  ),
                  lineBarsData: _buildChartData(currentProjection),
                ),
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOut,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildMetric(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: 9,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: 'Courier',
          ),
        ),
      ],
    );
  }

  List<LineChartBarData> _buildChartData(FutureProjection projection) {
    // We will normalize data to 0-100 scale for visualization overlap
    // Real implementation would need better scaling logic
    
    // Net Worth (Blue)
    final nwPoints = projection.series['Net Worth'] ?? [];
    final netWorthBar = _createLineBar(nwPoints, Colors.blueAccent);

    // Life Score (Purple)
    final lsPoints = projection.series['Life Score'] ?? [];
    final lifeScoreBar = _createLineBar(lsPoints.map((e) => e * 1.5).toList(), Colors.purpleAccent); // Scaling hack for visual overlap

    return [netWorthBar, lifeScoreBar];
  }

  LineChartBarData _createLineBar(List<double> points, Color color) {
    return LineChartBarData(
      spots: points.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
      isCurved: true,
      color: color,
      barWidth: 3,
      isStrokeCapRound: true,
      dotData: FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        color: color.withValues(alpha: 0.1),
      ),
    );
  }
}
