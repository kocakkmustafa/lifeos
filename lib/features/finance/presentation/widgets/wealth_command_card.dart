import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/asset.dart';

class WealthCommandCard extends StatefulWidget {
  final double netWorth;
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E), // Dark background
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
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
                      const Text('Total Net Worth', style: TextStyle(color: Colors.grey, fontSize: 13)),
                      const SizedBox(height: 4),
                      Text(
                        '\$${widget.netWorth.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}',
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
                          _ChangeIndicator(percent: widget.dailyChangePercent, label: 'Today'),
                          const SizedBox(width: 16),
                          _ChangeIndicator(percent: widget.monthlyChangePercent, label: 'MoM'),
                          const SizedBox(width: 16),
                          _ChangeIndicator(percent: widget.ytdChangePercent, label: 'YTD'),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _StatRow(label: 'Assets', value: widget.totalAssets, color: Colors.greenAccent),
                      const SizedBox(height: 8),
                      _StatRow(label: 'Liabilities', value: widget.totalLiabilities, color: Colors.redAccent),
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
                            const Icon(Icons.pie_chart, color: Colors.white24, size: 16),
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
                            onTap: () => setState(() => _selectedTimeframe = tf),
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Text(
                                tf,
                                style: TextStyle(
                                  color: isSelected ? Colors.blueAccent : Colors.white38,
                                  fontSize: 10,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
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
                                    : [const FlSpot(0, 0), const FlSpot(1, 1), const FlSpot(2, 0.5), const FlSpot(3, 1.5), const FlSpot(4, 2)], 
                                isCurved: true,
                                color: Colors.blueAccent,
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
    );
  }

  List<PieChartSectionData> _generatePieSections() {
    if (widget.allocation.isEmpty) {
        return [PieChartSectionData(color: Colors.grey, value: 100, radius: 10, showTitle: false)];
    }
    
    // Assign colors to asset types
    final colors = {
        AssetType.stock: Colors.blue,
        AssetType.crypto: Colors.orange,
        AssetType.etf: Colors.purple,
        AssetType.cash: Colors.green,
        AssetType.realEstate: Colors.brown,
        AssetType.gold: Colors.amber,
        AssetType.other: Colors.grey,
    };

    return widget.allocation.entries.map((entry) {
      return PieChartSectionData(
        color: colors[entry.key] ?? Colors.grey,
        value: entry.value,
        radius: 12,
        showTitle: false,
      );
    }).toList();
  }
}

class _ChangeIndicator extends StatelessWidget {
  final double percent;
  final String label;

  const _ChangeIndicator({required this.percent, required this.label});

  @override
  Widget build(BuildContext context) {
    final isPositive = percent >= 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${isPositive ? '+' : ''}${percent.toStringAsFixed(1)}%',
          style: TextStyle(
            color: isPositive ? Colors.greenAccent : Colors.redAccent,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white38, fontSize: 10),
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final double value;
  final Color? color;

  const _StatRow({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
           width: 3, height: 12, 
           decoration: BoxDecoration(color: color ?? Colors.white, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const Spacer(),
        Text(
          '\$${(value / 1000).toStringAsFixed(1)}k',
          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
