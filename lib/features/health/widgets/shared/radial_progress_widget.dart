import 'package:flutter/material.dart';

class RadialProgressWidget extends StatelessWidget {
  final double value; // 0.0 to 1.0
  final Color color;
  final String label;
  final String subLabel;
  final IconData icon;
  final double size;

  const RadialProgressWidget({
    super.key,
    required this.value,
    required this.color,
    required this.label,
    required this.subLabel,
    required this.icon,
    this.size = 100,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background Ring
              CircularProgressIndicator(
                value: 1.0,
                valueColor: AlwaysStoppedAnimation(color.withValues(alpha: 0.1)),
                strokeWidth: 8,
                strokeCap: StrokeCap.round,
              ),
              // Progress Ring
              CircularProgressIndicator(
                value: value.clamp(0.0, 1.0),
                valueColor: AlwaysStoppedAnimation(color),
                strokeWidth: 8,
                strokeCap: StrokeCap.round,
              ),
              // Center Content
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: color, size: size * 0.3),
                    const SizedBox(height: 4),
                    Text(
                      '${(value * 100).toInt()}%',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: size * 0.18,
                        color: const Color(0xFF1F1E1B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        Text(
          subLabel,
          style: const TextStyle(color: Color(0xFF8A887F), fontSize: 11),
        ),
      ],
    );
  }
}
