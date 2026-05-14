import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/providers/finance_viewmodels_provider.dart';
import 'package:lifeos/features/finance/providers/finance_advanced_providers.dart';

/// Inflation Impact Visualizer — shows real value erosion over time.
class InflationImpactWidget extends ConsumerWidget {
  const InflationImpactWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.watch(inflationImpactVMProvider);
    final years = ref.watch(inflationYearsSliderProvider);
    final inflationRate = ref.watch(fireInflationRateProvider);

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
              color: Color(0xFF8A887F),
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
                        style: TextStyle(color: Color(0xFF8A887F), fontSize: 10)),
                    const SizedBox(height: 3),
                    Text(
                      '\$${vm.nominalValueStr}',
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
                            color: Color(0xFF8A887F), fontSize: 10)),
                    const SizedBox(height: 3),
                    Text(
                      '\$${vm.realValueStr}',
                      style: TextStyle(
                        color: vm.isHighLoss
                            ? const Color(0xFFA84A3A)
                            : const Color(0xFFC86B3C),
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
              value: vm.progress,
              backgroundColor: const Color(0xFFA84A3A).withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(
                  const Color(0xFF6B8E5A).withValues(alpha: 0.6)),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Purchasing power loss: ${vm.lossPercentStr}%',
            style: TextStyle(
              color: const Color(0xFFA84A3A).withValues(alpha: 0.6),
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
                    activeColor: const Color(0xFFC86B3C),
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
                color: const Color(0xFFC86B3C).withValues(alpha: 0.5),
                fontSize: 9,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
