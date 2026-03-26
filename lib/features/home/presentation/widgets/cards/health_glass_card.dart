import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';
import 'package:lifeos/features/home/presentation/widgets/strategic_grid_card.dart';

class HealthGlassCard extends StatelessWidget {
  final HealthModuleData data;

  const HealthGlassCard({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return StrategicGridCard(
      title: 'Health',
      icon: Icons.favorite,
      primaryKpi: '', // Removed from top
      kpiLabel: '', // Removed from top
      secondaryStats: const [],
      miniChart: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min, // Wrap content
        children: [
          _buildAdherenceBar(
              'Fitness', data.fitnessAdherence, Colors.orangeAccent),
          const SizedBox(height: 12), // Increased spacing
          _buildAdherenceBar('Diet', data.dietAdherence, Colors.greenAccent),
          const SizedBox(height: 12),
          _buildAdherenceBar('Sleep', data.sleepAdherence, Colors.indigoAccent),
          const SizedBox(height: 12),
          _buildAdherenceBar(
              'Stress', data.stressAdherence, Colors.purpleAccent),
          const SizedBox(height: 12),
          _buildAdherenceBar('Meds', data.medAdherence, Colors.redAccent),
        ],
      ),
      expandedContent: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Monthly Consistency Section
          const Text('Monthly Consistency',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          _buildMonthlyRow('Fitness', data.fitnessMonthlyDays,
              data.fitnessStreak, Colors.orangeAccent),
          const SizedBox(height: 12),
          _buildMonthlyRow('Diet', data.dietMonthlyDays, data.dietStreak,
              Colors.greenAccent),
          const SizedBox(height: 12),
          _buildMonthlyRow('Sleep', data.sleepMonthlyDays, data.sleepStreak,
              Colors.indigoAccent),
          const SizedBox(height: 12),
          _buildMonthlyRow('Stress', data.stressMonthlyDays, data.stressStreak,
              Colors.purpleAccent),
          const SizedBox(height: 12),
          _buildMonthlyRow(
              'Meds', data.medMonthlyDays, data.medStreak, Colors.redAccent),

          const SizedBox(height: 24),

          // 2. Momentum Section
          const Text('Momentum',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _buildMomentumText(data.weeklyMomentum),
          const SizedBox(height: 4),
          _buildMomentumText(data.monthlyMomentum),
        ],
      ),
      onNavigate: () => context.go('/health'),
    );
  }

  Widget _buildMonthlyRow(
      String label, int days, int streak, Color labelColor) {
    // 0 streak = Blue (Cold), 30 streak = Red (Hot/Fire)
    final streakColor = _getGradientColor(streak);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. Label
          SizedBox(
            width: 60,
            child: Text(
              label,
              style: const TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w500,
                  fontSize: 13),
            ),
          ),

          const SizedBox(width: 12),

          // 2. Chain Visual -> Connects to Badge
          Expanded(
            child: _buildChainVisual(streak, streakColor),
          ),

          // 3. Streak Badge (Connected)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Text(
              '$streak-day streak',
              style: TextStyle(
                  color:
                      streak.clamp(0, 30) == 0 ? Colors.white38 : Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChainVisual(int streak, Color color) {
    // 10 visual nodes to represent progress 0-30 loosely or just abstract momentum
    // If streak is 0, show cold loose nodes.
    const int totalDots = 8;

    return Row(
      children: [
        // Dots
        ...List.generate(totalDots, (index) {
          // Fill logic: if streak > 0, we fill somewhat proportional to 30?
          // Or just fill all if active? The prompt implies 30 is red.
          // Let's scale 8 dots to 30 days => approx 3.75 days per dot
          final threshold = (index + 1) * 3.75;
          final isFilled = streak >= threshold || (streak > 0 && index == 0);
          // Ensure at least first dot is filled if streak > 0 for visual feedback

          return Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      isFilled ? color : Colors.white.withValues(alpha: 0.05),
                  boxShadow: isFilled
                      ? [
                          BoxShadow(
                              color: color.withValues(alpha: 0.6),
                              blurRadius: 6,
                              spreadRadius: 1)
                        ]
                      : null,
                ),
              ),
              if (index < totalDots - 1)
                Container(
                  width: 8,
                  height: 1,
                  color: isFilled && streak >= ((index + 2) * 3.75)
                      ? color.withValues(alpha: 0.5)
                      : Colors.white.withValues(alpha: 0.05),
                ),
            ],
          );
        }),

        // Connecting Line to Badge
        Expanded(
          child: Container(
            height: 1,
            color: streak > 0
                ? color.withValues(alpha: 0.3)
                : Colors.white.withValues(alpha: 0.05),
          ),
        ),
      ],
    );
  }

  Color _getGradientColor(int streak) {
    // 0 -> Blue
    // 15 -> Purple
    // 30 -> Red
    if (streak <= 0) return Colors.cyanAccent.withValues(alpha: 0.7);

    final t = (streak / 30.0).clamp(0.0, 1.0);

    if (t < 0.5) {
      // 0.0 to 0.5 -> Blue to Purple
      return Color.lerp(Colors.cyanAccent, Colors.purpleAccent, t * 2)!;
    } else {
      // 0.5 to 1.0 -> Purple to Red
      return Color.lerp(Colors.purpleAccent, Colors.redAccent, (t - 0.5) * 2)!;
    }
  }

  Widget _buildMomentumText(String text) {
    return Text(
      text,
      style: const TextStyle(color: Colors.white54, fontSize: 12, height: 1.5),
    );
  }

  Widget _buildAdherenceBar(String label, int value, Color color) {
    return Row(
      children: [
        SizedBox(
          width: 50,
          child: Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 10)),
        ),
        Expanded(
          child: Stack(
            children: [
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              FractionallySizedBox(
                widthFactor: (value / 7).clamp(0.0, 1.0),
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: [
                      BoxShadow(
                          color: color.withValues(alpha: 0.5), blurRadius: 6)
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text('$value/7',
            style: const TextStyle(color: Colors.white30, fontSize: 10)),
      ],
    );
  }
}
