import 'package:flutter/material.dart';

/// Liquidity Stress Indicator — months of expense coverage.
class LiquidityStressWidget extends StatelessWidget {
  final double liquidityMonths;

  const LiquidityStressWidget({super.key, required this.liquidityMonths});

  @override
  Widget build(BuildContext context) {
    final Color color;
    final String label;
    final IconData icon;

    if (liquidityMonths >= 6) {
      color = const Color(0xFF6B8E5A);
      label = 'Healthy';
      icon = Icons.shield_outlined;
    } else if (liquidityMonths >= 3) {
      color = const Color(0xFFB88A3E);
      label = 'Caution';
      icon = Icons.warning_amber_rounded;
    } else {
      color = const Color(0xFFA84A3A);
      label = 'Critical';
      icon = Icons.error_outline;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('LIQUIDITY BUFFER',
                        style: TextStyle(
                          color: Color(0xFF8A887F),
                          fontSize: 9,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w600,
                        )),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(label,
                          style: TextStyle(
                              color: color,
                              fontSize: 9,
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${liquidityMonths.toStringAsFixed(1)} months of expenses covered',
                  style: TextStyle(
                      color: color, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                // Progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: (liquidityMonths / 12).clamp(0, 1),
                    backgroundColor: Colors.white.withValues(alpha: 0.06),
                    valueColor: AlwaysStoppedAnimation(color),
                    minHeight: 4,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('0',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.16),
                            fontSize: 7)),
                    Text('<3 mo',
                        style: TextStyle(
                            color: const Color(0xFFA84A3A).withValues(alpha: 0.5),
                            fontSize: 7)),
                    Text('3-6 mo',
                        style: TextStyle(
                            color: const Color(0xFFB88A3E).withValues(alpha: 0.5),
                            fontSize: 7)),
                    Text('6+ mo',
                        style: TextStyle(
                            color: const Color(0xFF6B8E5A).withValues(alpha: 0.5),
                            fontSize: 7)),
                    Text('12',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.16),
                            fontSize: 7)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
