import 'dart:ui';
import 'package:flutter/material.dart';

class RiskMeterWidget extends StatelessWidget {
  final double riskScore; // 0-100
  final bool isAdvanced; // Premium Toggle

  const RiskMeterWidget(
      {super.key, required this.riskScore, this.isAdvanced = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D24).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 0, sigmaY: 0),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(isAdvanced ? 'Advanced Risk Engine' : 'Risk Meter',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.white)),
                    _RiskLabel(score: riskScore),
                  ],
                ),
                const SizedBox(height: 16),
                Stack(
                  children: [
                    Container(
                      height: 12,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF6B8E5A),
                            Color(0xFFB88A3E),
                            Color(0xFFA84A3A)
                          ],
                          stops: [0.3, 0.6, 1.0],
                        ),
                      ),
                    ),
                    AnimatedAlign(
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.easeOutBack,
                      alignment: Alignment(
                          (riskScore / 50) - 1, 0), // Maps 0..100 to -1..1
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 4,
                                offset: const Offset(0, 2)),
                          ],
                          border:
                              Border.all(color: const Color(0xFF8A887F), width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Low',
                        style: TextStyle(fontSize: 10, color: Color(0xFF8A887F))),
                    Text('Moderate',
                        style: TextStyle(fontSize: 10, color: Color(0xFF8A887F))),
                    Text('High',
                        style: TextStyle(fontSize: 10, color: Color(0xFF8A887F))),
                  ],
                ),
                if (isAdvanced) ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _Riskmetric('Volatility', 'Low'),
                      _Riskmetric('Beta', '0.85'),
                      _Riskmetric('Concentration', 'High'),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Riskmetric extends StatelessWidget {
  final String label;
  final String value;
  const _Riskmetric(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 10, color: Color(0xFF8A887F))),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: Colors.white)),
      ],
    );
  }
}

class _RiskLabel extends StatelessWidget {
  final double score;

  const _RiskLabel({required this.score});

  @override
  Widget build(BuildContext context) {
    String label;
    Color color;

    if (score < 30) {
      label = 'Conservative';
      color = const Color(0xFF6B8E5A);
    } else if (score < 60) {
      label = 'Moderate';
      color = const Color(0xFFC86B3C);
    } else {
      label = 'Aggressive';
      color = const Color(0xFFA84A3A);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style:
            TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}
