import 'dart:ui';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lifeos/features/finance/domain/entities/asset.dart';

class WealthCommandCard extends StatefulWidget {
  final double netWorth;
  final String formattedNetWorth;
  final String formattedAssets;
  final String formattedLiabilities;
  final String formattedDailyChange;
  final String formattedMonthlyChange;
  final String formattedYtdChange;
  final double totalAssets;
  final double totalLiabilities;
  final double dailyChangePercent;
  final double monthlyChangePercent;
  final double ytdChangePercent;
  final Map<AssetType, double> allocation;
  final List<FlSpot> historySpots; // For the mini line chart

  const WealthCommandCard({
    super.key,
    required this.netWorth,
    required this.formattedNetWorth,
    required this.formattedAssets,
    required this.formattedLiabilities,
    required this.formattedDailyChange,
    required this.formattedMonthlyChange,
    required this.formattedYtdChange,
    required this.totalAssets,
    required this.totalLiabilities,
    required this.dailyChangePercent,
    required this.monthlyChangePercent,
    required this.ytdChangePercent,
    required this.allocation,
    this.historySpots = const [],
  });

  @override
  State<WealthCommandCard> createState() => _WealthCommandCardState();
}

class _WealthCommandCardState extends State<WealthCommandCard> {
  String _selectedTimeframe = 'ALL';

  @override
  Widget build(BuildContext context) {
    // Glassmorphism / Dark Card Style
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D24).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 0, sigmaY: 0),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Side: Metrics (60%)
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Net Worth',
                            style: TextStyle(color: Color(0xFF8A887F), fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(
                          widget.formattedNetWorth,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -1.0,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _ChangeIndicator(
                                formattedPercent: widget.formattedDailyChange,
                                percent: widget.dailyChangePercent,
                                label: 'Today'),
                            const SizedBox(width: 16),
                            _ChangeIndicator(
                                formattedPercent: widget.formattedMonthlyChange,
                                percent: widget.monthlyChangePercent,
                                label: 'MoM'),
                            const SizedBox(width: 16),
                            _ChangeIndicator(
                                formattedPercent: widget.formattedYtdChange,
                                percent: widget.ytdChangePercent,
                                label: 'YTD'),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _StatRow(
                            label: 'Assets',
                            formattedValue: widget.formattedAssets,
                            color: const Color(0xFF6B8E5A)),
                        const SizedBox(height: 8),
                        _StatRow(
                            label: 'Liabilities',
                            formattedValue: widget.formattedLiabilities,
                            color: const Color(0xFFA84A3A)),
                      ],
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Right Side: Charts (40%)
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: [
                        // Top-Right: Donut
                        SizedBox(
                          height: 80,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              PieChart(
                                PieChartData(
                                  sectionsSpace: 0,
                                  centerSpaceRadius: 25,
                                  sections: _generatePieSections(),
                                  borderData: FlBorderData(show: false),
                                ),
                              ),
                              const Icon(Icons.pie_chart,
                                  color: Colors.white24, size: 16),
                            ],
                          ),
                        ),

                        const Spacer(),

                        // Bottom-Right: Time Toggles
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: ['1Y', '6M', '3M'].map((tf) {
                            final isSelected = _selectedTimeframe == tf;
                            return GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedTimeframe = tf),
                              child: Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: Text(
                                  tf,
                                  style: TextStyle(
                                    color: isSelected
                                        ? const Color(0xFF5A6B8E)
                                        : const Color(0xFF8A887F),
                                    fontSize: 10,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 8),
                        // Bottom-Right: Mini Chart
                        SizedBox(
                          height: 40,
                          child: LineChart(
                            LineChartData(
                              gridData: const FlGridData(show: false),
                              titlesData: const FlTitlesData(show: false),
                              borderData: FlBorderData(show: false),
                              lineBarsData: [
                                LineChartBarData(
                                  spots: widget.historySpots.isNotEmpty
                                      ? widget.historySpots
                                      : [
                                          const FlSpot(0, 0),
                                          const FlSpot(1, 1),
                                          const FlSpot(2, 0.5),
                                          const FlSpot(3, 1.5),
                                          const FlSpot(4, 2)
                                        ],
                                  isCurved: true,
                                  color: const Color(0xFF5A6B8E),
                                  barWidth: 2,
                                  isStrokeCapRound: true,
                                  dotData: const FlDotData(show: false),
                                  belowBarData: BarAreaData(show: false),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<PieChartSectionData> _generatePieSections() {
    if (widget.allocation.isEmpty) {
      return [
        PieChartSectionData(
            color: const Color(0xFF8A887F), value: 100, radius: 10, showTitle: false)
      ];
    }

    // Assign colors to asset types
    final colors = {
      AssetType.stock: const Color(0xFF5A6B8E),
      AssetType.crypto: const Color(0xFFC86B3C),
      AssetType.etf: const Color(0xFF8E6BA0),
      AssetType.cash: const Color(0xFF6B8E5A),
      AssetType.realEstate: const Color(0xFF5C5A53),
      AssetType.gold: const Color(0xFFB88A3E),
      AssetType.other: const Color(0xFF8A887F),
    };

    return widget.allocation.entries.map((entry) {
      return PieChartSectionData(
        color: colors[entry.key] ?? const Color(0xFF8A887F),
        value: entry.value,
        radius: 12,
        showTitle: false,
      );
    }).toList();
  }
}

class _ChangeIndicator extends StatelessWidget {
  final String formattedPercent;
  final double percent; // Still needed for color logic
  final String label;

  const _ChangeIndicator(
      {required this.formattedPercent, required this.percent, required this.label});

  @override
  Widget build(BuildContext context) {
    final isPositive = percent >= 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          formattedPercent,
          style: TextStyle(
            color: isPositive ? const Color(0xFF6B8E5A) : const Color(0xFFA84A3A),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF8A887F), fontSize: 10),
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String formattedValue;
  final Color? color;

  const _StatRow({required this.label, required this.formattedValue, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 12,
          decoration: BoxDecoration(
              color: color ?? Colors.white,
              borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(color: Color(0xFF5C5A53), fontSize: 12)),
        const Spacer(),
        Text(
          formattedValue,
          style: const TextStyle(
              color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
