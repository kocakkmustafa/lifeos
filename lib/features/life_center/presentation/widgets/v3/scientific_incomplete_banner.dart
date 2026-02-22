import 'package:flutter/material.dart';

class ScientificIncompleteBanner extends StatelessWidget {
  final double completenessPercentage; // 0.0 - 1.0
  final VoidCallback onTap;

  const ScientificIncompleteBanner({
    super.key,
    required this.completenessPercentage,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (completenessPercentage >= 1.0) return const SizedBox.shrink();

    final percentDisplay = (completenessPercentage * 100).toInt();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 24.0),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.purpleAccent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            CircularProgressIndicator(
              value: completenessPercentage,
              backgroundColor: Colors.white10,
              color: Colors.purpleAccent,
              strokeWidth: 3,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    completenessPercentage == 0 
                      ? 'Scientific profile not calibrated.'
                      : 'Partial scientific calibration ($percentDisplay%).',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Complete calibration for accurate projections.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 16),
          ],
        ),
      ),
    );
  }
}
