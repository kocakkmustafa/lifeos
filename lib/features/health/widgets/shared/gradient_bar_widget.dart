import 'package:flutter/material.dart';

class GradientBarWidget extends StatelessWidget {
  final String label;
  final String valueLabel;
  final double value; // 0.0 to 10.0
  final List<Color> gradientColors;
  final IconData icon;

  const GradientBarWidget({
    super.key,
    required this.label,
    required this.valueLabel,
    required this.value,
    this.gradientColors = const [Color(0xFF6B8E5A), Color(0xFFB88A3E), Color(0xFFA84A3A)],
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    // value is 0-10, normalize to 0-1
    final normalized = (value / 10).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: const Color(0xFF5C5A53)),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14),
                ),
              ],
            ),
            Text(
              valueLabel,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 12,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            color: const Color(0xFFE2DFD7),
          ),
          child: Stack(
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  return Container(
                    width: constraints.maxWidth,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      gradient: LinearGradient(colors: gradientColors),
                    ),
                  );
                },
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  // Cover the right side to reveal gradient
                  return Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      width: constraints.maxWidth * (1 - normalized),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE2DFD7),
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(6),
                          bottomRight: Radius.circular(6),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
