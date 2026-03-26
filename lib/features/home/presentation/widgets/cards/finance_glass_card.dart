import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';
import 'package:lifeos/features/home/presentation/widgets/strategic_grid_card.dart';

class FinanceGlassCard extends StatelessWidget {
  final FinanceModuleData data;

  const FinanceGlassCard({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return StrategicGridCard(
      title: 'Finance',
      icon: Icons.account_balance_wallet,
      primaryKpi: '',
      kpiLabel: '',
      secondaryStats: const [],
      miniChart: _buildCollapsedContent(),
      expandedContent: _buildExpandedContent(),
      onNavigate: () => context.go('/finance'),
    );
  }

  // ─────────────────────────── COLLAPSED ───────────────────────────────────────

  Widget _buildCollapsedContent() {
    return Column(
      children: [
        // Row 1: Portfolio Value (left) + Donut + Holdings (right)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // LEFT: Value + Change Rates
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '\$${_formatNumber(data.netWorth)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w300,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text('Total Portfolio',
                      style: TextStyle(color: Colors.white38, fontSize: 10)),
                  const SizedBox(height: 8),
                  // Change rates row
                  Row(
                    children: [
                      _buildChangeChip('Today', data.todayChange),
                      const SizedBox(width: 8),
                      _buildChangeChip('Mo', data.monthlyChange),
                      const SizedBox(width: 8),
                      _buildChangeChip('YTD', data.yearlyChange),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            // RIGHT: Donut + Holdings
            Expanded(
              flex: 5,
              child: Column(
                children: [
                  // Mini Donut
                  SizedBox(
                    height: 50,
                    width: 50,
                    child: PieChart(
                      PieChartData(
                        sections: _getSections(data.assetAllocation),
                        centerSpaceRadius: 10,
                        sectionsSpace: 2,
                        borderData: FlBorderData(show: false),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Top 5 Holdings
                  ...data.topHoldings.take(5).map((h) => _buildHoldingRow(h)),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Row 2: 4 Mini Metrics
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildMiniMetric(Icons.savings_outlined, 'Savings',
                '${(data.savingsRate * 100).toStringAsFixed(0)}%'),
            _buildMiniMetric(
                Icons.water_drop_outlined, 'Liquidity', data.liquidityRatio),
            _buildMiniMetric(
                Icons.balance_outlined, 'Debt/Asset', data.debtAssetRatio),
            _buildMiniMetric(Icons.shield_outlined, 'Risk', data.riskLevel),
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
        // 1. Portfolio Growth Chart
        const Text('Portfolio Growth',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13)),
        const SizedBox(height: 8),
        SizedBox(
          height: 120,
          child: LineChart(
            LineChartData(
              lineBarsData: [
                LineChartBarData(
                  spots: data.netWorthHistory
                      .asMap()
                      .entries
                      .map((e) => FlSpot(e.key.toDouble(), e.value))
                      .toList(),
                  isCurved: true,
                  color: Colors.greenAccent,
                  barWidth: 2,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                      show: true,
                      color: Colors.greenAccent.withValues(alpha: 0.08)),
                ),
              ],
              titlesData: const FlTitlesData(show: false),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // 2. Financial Health Intelligence
        const Text('Financial Health',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: data.healthIndicators.entries
              .map((e) => _buildHealthChip(e.key, e.value))
              .toList(),
        ),

        const SizedBox(height: 20),

        // 3. AI Suggestions
        const Text('Suggestions',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13)),
        const SizedBox(height: 8),
        ...data.aiSuggestions.map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('\u2022 ',
                      style: TextStyle(color: Colors.white38, fontSize: 12)),
                  Expanded(
                      child: Text(s,
                          style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                              height: 1.3))),
                ],
              ),
            )),
      ],
    );
  }

  // ─────────────────────────── HELPERS ─────────────────────────────────────────

  Widget _buildChangeChip(String label, double value) {
    final isPositive = value >= 0;
    final color = isPositive ? Colors.greenAccent : Colors.redAccent;
    return Column(
      children: [
        Text(
          '${isPositive ? "+" : ""}${value.toStringAsFixed(1)}%',
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(color: Colors.white30, fontSize: 9)),
      ],
    );
  }

  Widget _buildHoldingRow(TopHolding h) {
    final isPositive = h.plPercent >= 0;
    final color = isPositive ? Colors.greenAccent : Colors.redAccent;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6), // Increased spacing
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(h.name,
              style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),

          // Badge style for consistency with Health card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: color.withValues(alpha: 0.3), width: 0.5),
            ),
            child: Text(
              '${isPositive ? "+" : ""}${h.plPercent.toStringAsFixed(1)}%',
              style: TextStyle(
                  color: color, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniMetric(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white30, size: 14),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white30, fontSize: 9)),
      ],
    );
  }

  Widget _buildHealthChip(String label, String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'strong':
      case 'good':
        color = Colors.greenAccent;
        break;
      case 'moderate':
        color = Colors.orangeAccent;
        break;
      case 'low':
        color = Colors.blueAccent;
        break;
      default:
        color = Colors.white38;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 0.5),
      ),
      child: Text(
        '$label: $status',
        style:
            TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600),
      ),
    );
  }

  List<PieChartSectionData> _getSections(Map<String, double> allocation) {
    final colors = [
      Colors.blueAccent,
      Colors.purpleAccent,
      Colors.tealAccent,
      Colors.orangeAccent
    ];
    int i = 0;
    return allocation.entries.map((e) {
      final color = colors[i % colors.length];
      i++;
      return PieChartSectionData(
        color: color.withValues(alpha: 0.8),
        value: e.value,
        radius: 10,
        showTitle: false,
      );
    }).toList();
  }

  String _formatNumber(double value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(2)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
    return value.toStringAsFixed(0);
  }
}
