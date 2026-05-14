import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/analytics/metric_analysis_service.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  List<Map<String, dynamic>> _insights = [];
  String _selectedMetric = 'Calories';
  Map<DateTime, num> _metricHistory = {};
  List<String> _availableMetrics = ['Calories'];

  @override
  void initState() {
    super.initState();
    _loadInsights();
    _loadMetricData();
  }

  void _loadInsights() {
    setState(() {
      _insights = HiveService.readWeeklyInsights();
      // Sort newest first
      _insights.sort((a, b) => (b['startDate'] as String? ?? '')
          .compareTo(a['startDate'] as String? ?? ''));
    });
  }

  void _loadMetricData() {
    final history = MetricAnalysisService.getMetricHistory(30);
    // Extract all unique keys
    final keys = <String>{'Calories'};
    keys.addAll(history.keys);

    // Prepare selected metric data
    // Normalized date key? MetricAnalysisService returns Map<String, Map<DateTime, num>> usually?
    // Wait, getMetricHistory was implemented as: returns Map<String, Map<DateTime, num>>
    // Wait, I implemented:
    //   static Map<String, Map<DateTime, num>> getMetricHistory(int days)
    // So I should just lookup the map.

    // Efficient lookup:
    final fullHistory = MetricAnalysisService.getMetricHistory(
        30); // Map<String, Map<DateTime, num>>

    setState(() {
      _availableMetrics = fullHistory.keys.toList();
      if (!_availableMetrics.contains('Calories')) {
        _availableMetrics.add('Calories');
      }
      if (!_availableMetrics.contains(_selectedMetric) &&
          _availableMetrics.isNotEmpty) {
        _selectedMetric = _availableMetrics.first;
      }

      _metricHistory = fullHistory[_selectedMetric] ?? {};
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Insights'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildMetricSelector(),
          const SizedBox(height: 16),
          _buildDynamicChart(),
          const SizedBox(height: 24),
          const Divider(),
          _buildMonthlyHealthCard(),
          const SizedBox(height: 16),
          const Text(
            'Weekly Summaries',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (_insights.isEmpty)
            const Center(
                child: Text('No weekly summaries yet.',
                    style: TextStyle(color: Color(0xFF8A887F))))
          else
            ..._insights.map(_buildInsightCard),
        ],
      ),
    );
  }

  Widget _buildMetricSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Trend Analysis',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        DropdownButton<String>(
          value: _selectedMetric,
          items: _availableMetrics
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: (v) {
            if (v != null) {
              setState(() => _selectedMetric = v);
              _loadMetricData();
            }
          },
        ),
      ],
    );
  }

  Widget _buildDynamicChart() {
    if (_metricHistory.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('No data for this metric')),
      );
    }

    // Convert map to spots. Sort by date.
    final sortedEntries = _metricHistory.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    // We need to map dates to X axis (0..N).
    // Let's take the last 30 days fixed.
    final now = DateTime.now();
    final spots = <FlSpot>[];

    // Normalize to last 30 days
    for (int i = 29; i >= 0; i--) {
      // Find entry with same day/month/year
      final date = now.subtract(Duration(days: i));
      final match = sortedEntries.firstWhere(
        (e) =>
            e.key.year == date.year &&
            e.key.month == date.month &&
            e.key.day == date.day,
        orElse: () => MapEntry(date, 0),
      );
      spots.add(FlSpot((29 - i).toDouble(), match.value.toDouble()));
    }

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          titlesData: const FlTitlesData(
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: true, reservedSize: 30)),
            bottomTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: true, interval: 5)),
          ),
          borderData: FlBorderData(
              show: true, border: Border.all(color: const Color(0xFF8A887F))),
          minX: 0,
          maxX: 29,
          minY: 0,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: const Color(0xFF5A6B8E),
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(show: spots.length < 10),
              belowBarData: BarAreaData(
                  show: true, color: const Color(0xFF5A6B8E).withValues(alpha: 0.1)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyHealthCard() {
    if (_insights.isEmpty) return const SizedBox.shrink();

    // Aggregate last 4 weeks
    final recent = _insights.take(4);
    final healthNotes = recent
        .map((e) => e['health_note'] as String? ?? '')
        .where((s) => s.isNotEmpty)
        .join(' • ');

    if (healthNotes.isEmpty) return const SizedBox.shrink();

    return Card(
      color: const Color(0xFF6B8E5A),
      margin: const EdgeInsets.symmetric(vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Row(
              children: [
                Icon(Icons.health_and_safety, color: Color(0xFF6B8E5A)),
                SizedBox(width: 8),
                Text('Monthly Health Status',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6B8E5A))),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              healthNotes,
              style: const TextStyle(color: Color(0xFF6B8E5A), height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightCard(Map<String, dynamic> insight) {
    final startDate = insight['startDate'] ?? 'Unknown';
    final mood = insight['mood_score'] ?? '-';
    final activity = insight['top_activity'] ?? 'None';
    final note = insight['health_note'] ?? '';
    final summary = insight['weekly_summary'] ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Week of $startDate',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Color(0xFF8A887F)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5A6B8E),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Mood: $mood',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF5A6B8E),
                            fontSize: 12),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Energy: ${insight['energy_level'] ?? '-'}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFC86B3C),
                            fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (activity != 'None') ...[
              Text('Top Activity: $activity',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
            ],
            if (note.isNotEmpty) ...[
              Text('Health: $note',
                  style: const TextStyle(
                      color: Color(0xFF6B8E5A),
                      fontStyle: FontStyle.italic)),
              const SizedBox(height: 8),
            ],
            const Divider(),
            const SizedBox(height: 4),
            Text(summary),
          ],
        ),
      ),
    );
  }
}
