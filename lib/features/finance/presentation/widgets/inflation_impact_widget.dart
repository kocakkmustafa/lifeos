import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/services/finance_projection_service.dart';
import '../../providers/finance_advanced_providers.dart';

/// Inflation Impact Visualizer — shows real value erosion over time.
class InflationImpactWidget extends ConsumerWidget {
  const InflationImpactWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final years = ref.watch(inflationYearsSliderProvider);
    final inflationRate = ref.watch(fireInflationRateProvider);
    const nominalValue = 100000.0;
    final realValue = FinanceProjectionService.inflationErodedValue(
        nominalValue, inflationRate, years);
    final lossPercent = (1 - realValue / nominalValue) * 100;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14161A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'INFLATION IMPACT',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),

          // Value comparison
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Today's Value",
                        style: TextStyle(color: Colors.white38, fontSize: 10)),
                    const SizedBox(height: 3),
                    Text(
                      '\$${_formatNumber(nominalValue)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward,
                  color: Colors.white.withValues(alpha: 0.15), size: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Real value in $years years',
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 10)),
                    const SizedBox(height: 3),
                    Text(
                      '\$${_formatNumber(realValue)}',
                      style: TextStyle(
                        color: lossPercent > 30
                            ? Colors.redAccent
                            : Colors.orangeAccent,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Erosion bar
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: (realValue / nominalValue).clamp(0.0, 1.0),
              backgroundColor: Colors.redAccent.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.greenAccent.withValues(alpha: 0.6)),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Purchasing power loss: ${lossPercent.toStringAsFixed(1)}%',
            style: TextStyle(
              color: Colors.redAccent.withValues(alpha: 0.6),
              fontSize: 9,
            ),
          ),
          const SizedBox(height: 12),

          // Year slider
          Row(
            children: [
              const Text('1y',
                  style: TextStyle(color: Colors.white24, fontSize: 9)),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 2,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 6),
                    overlayShape:
                        const RoundSliderOverlayShape(overlayRadius: 12),
                  ),
                  child: Slider(
                    value: years.toDouble(),
                    min: 1,
                    max: 40,
                    divisions: 39,
                    activeColor: Colors.pinkAccent,
                    inactiveColor: Colors.white.withValues(alpha: 0.06),
                    onChanged: (v) => ref
                        .read(inflationYearsSliderProvider.notifier)
                        .state = v.round(),
                  ),
                ),
              ),
              const Text('40y',
                  style: TextStyle(color: Colors.white24, fontSize: 9)),
            ],
          ),
          Center(
            child: Text(
              'Simulating ${(inflationRate * 100).toStringAsFixed(0)}% annual inflation over $years years',
              style: TextStyle(
                color: Colors.pinkAccent.withValues(alpha: 0.5),
                fontSize: 9,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatNumber(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) {
      return v.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    }
    return v.toStringAsFixed(0);
  }
}
