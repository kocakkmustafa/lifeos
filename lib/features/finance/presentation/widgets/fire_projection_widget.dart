import 'dart:ui';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lifeos/features/finance/domain/entities/fire_projection.dart';

class FireProjectionWidget extends StatefulWidget {
  final FireProjection projection;

  const FireProjectionWidget({super.key, required this.projection});

  @override
  State<FireProjectionWidget> createState() => _FireProjectionWidgetState();
}

class _FireProjectionWidgetState extends State<FireProjectionWidget> {
  double _returnRate = 6.0; // Moderate default
  late int _yearsToFreedom;

  @override
  void initState() {
    super.initState();
    _yearsToFreedom = widget.projection.yearsToFreedom;
  }

  void _updateProjection(double rate) {
    setState(() {
      _returnRate = rate;
      // Mock logic: Higher return = fewer years
      // Base is 6%. If 8%, reduce years by 2. If 4%, increase by 3.
      if (rate >= 8) {
        _yearsToFreedom = (widget.projection.yearsToFreedom * 0.8).round();
      } else if (rate <= 4) {
        _yearsToFreedom = (widget.projection.yearsToFreedom * 1.3).round();
      } else {
        _yearsToFreedom = widget.projection.yearsToFreedom;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('FIRE PROJECTION',
                            style: TextStyle(
                                color: Color(0xFFC86B3C),
                                fontSize: 10,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.timer,
                                color: Colors.white, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              '$_yearsToFreedom Years',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 8),
                            const Text('to Freedom',
                                style: TextStyle(
                                    color: Color(0xFF8A887F), fontSize: 14)),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      width: 50,
                      height: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: const Color(0xFFC86B3C).withValues(alpha: 0.5),
                            width: 3),
                      ),
                      child: Text(
                        '${widget.projection.percentComplete.toStringAsFixed(0)}%',
                        style: const TextStyle(
                            color: Color(0xFFC86B3C),
                            fontWeight: FontWeight.bold,
                            fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Projected Growth',
                    style: TextStyle(color: Color(0xFF8A887F), fontSize: 12)),
                const SizedBox(height: 16),
                SizedBox(
                  height: 150,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (value) =>
                            const FlLine(color: Colors.white10, strokeWidth: 1),
                      ),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              // Display year every 5 years roughly
                              if (value % 5 == 0) {
                                return Text(value.toInt().toString(),
                                    style: const TextStyle(
                                        color: Color(0xFF8A887F), fontSize: 10));
                              }
                              return const SizedBox.shrink();
                            },
                            interval: 1,
                          ),
                        ),
                        leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: widget.projection.projectionCurve
                              .map((p) => FlSpot(p.year.toDouble(),
                                  p.projectedValue * (_returnRate / 6.0)))
                              .toList(), // Adjust curve height mock
                          isCurved: true,
                          color: const Color(0xFFC86B3C),
                          barWidth: 3,
                          belowBarData: BarAreaData(
                            show: true,
                            color: const Color(0xFFC86B3C).withValues(alpha: 0.1),
                          ),
                          dotData: const FlDotData(show: false),
                        ),
                        // Target Line
                        LineChartBarData(
                          spots: [
                            FlSpot(
                                widget.projection.projectionCurve.first.year
                                    .toDouble(),
                                widget.projection.requiredPortfolio),
                            FlSpot(
                                widget.projection.projectionCurve.last.year
                                    .toDouble(),
                                widget.projection.requiredPortfolio)
                          ],
                          isCurved: false,
                          color: Colors.white24,
                          barWidth: 1,
                          dashArray: [5, 5],
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                      minY: 0,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Required Monthly',
                            style:
                                TextStyle(color: Color(0xFF8A887F), fontSize: 10)),
                        const SizedBox(height: 2),
                        Text(
                            '\$${widget.projection.requiredMonthlyInvestment.toStringAsFixed(0)}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Target Portfolio',
                            style:
                                TextStyle(color: Color(0xFF8A887F), fontSize: 10)),
                        const SizedBox(height: 2),
                        Text(
                            '\$${(widget.projection.requiredPortfolio / 1000000).toStringAsFixed(1)}M',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('SCENARIO PREDICTION',
                    style: TextStyle(
                        color: Color(0xFF8A887F),
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
                Slider(
                  value: _returnRate,
                  min: 4,
                  max: 8,
                  divisions: 2,
                  activeColor: const Color(0xFFC86B3C),
                  inactiveColor: Colors.white10,
                  label: '${_returnRate.toInt()}% Return',
                  onChanged: (val) => _updateProjection(val),
                ),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Conservative (4%)',
                        style: TextStyle(color: Color(0xFF8A887F), fontSize: 10)),
                    Text('Moderate (6%)',
                        style: TextStyle(color: Color(0xFF8A887F), fontSize: 10)),
                    Text('Aggressive (8%)',
                        style: TextStyle(color: Color(0xFF8A887F), fontSize: 10)),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
