import 'package:flutter/material.dart';
import '../../domain/models/daily_models.dart';
import '../../../home/presentation/widgets/glass_container.dart';

class TodayFinanceCard extends StatelessWidget {
  final DailyFinanceData data;

  const TodayFinanceCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final isProft = data.todayNetChange >= 0;
    
    return GlassContainer(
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
                    '${isProft ? "+" : ""} ₺${data.todayNetChange.abs().toStringAsFixed(0)}',
                    style: TextStyle(
                      color: isProft ? Colors.greenAccent : Colors.redAccent,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text('Net Change Today', style: TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
              _buildSimpleSparkline(data.intradayTrend, isProft ? Colors.greenAccent : Colors.redAccent),
            ],
          ),
          const SizedBox(height: 20),
          
          Row(
            // childAspectRatio removed as it is not a property of Row. 
            // Layout is handled by Expanded widgets below.
            children: [
              Expanded(child: _buildStatItem('Income', data.todayIncome, Colors.greenAccent)),
              const SizedBox(width: 8),
              Expanded(child: _buildStatItem('Expense', data.todayExpense, Colors.redAccent)),
              const SizedBox(width: 8),
              Expanded(child: _buildStatItem('Savings', data.todaySavings, Colors.blueAccent)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, double value, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
          const SizedBox(height: 2),
          Text(
            '₺${value.toStringAsFixed(0)}',
            style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // Very simple custom sparkline using Row of Containers for now to avoid robust chart deps if not needed
  // Or just a placeholder Icon if keeping it ultra minimal. 
  // Let's make a tiny bar visualizer.
  Widget _buildSimpleSparkline(List<double> values, Color color) {
    if (values.isEmpty) return const SizedBox.shrink();
    final max = values.reduce((curr, next) => curr > next ? curr : next);
    final min = values.reduce((curr, next) => curr < next ? curr : next);
    final range = max - min;
    
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: values.map((v) {
        final height = range == 0 ? 10.0 : ((v - min) / range) * 20 + 5;
        return Container(
          width: 3,
          height: height,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(1.5),
          ),
        );
      }).toList(),
    );
  }
}
