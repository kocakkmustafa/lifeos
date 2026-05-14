import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/providers/finance_advanced_providers.dart';

/// Cash Drag + Runway indicator widget.
class CashflowEfficiencyWidget extends ConsumerWidget {
  const CashflowEfficiencyWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final effAsync = ref.watch(cashflowEfficiencyProvider);

    return effAsync.when(
      data: (eff) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF14161A),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            // Cash Drag
            Expanded(
              child: _MetricBox(
                icon: Icons.hourglass_empty,
                label: 'Cash Drag',
                value: '${eff.cashDragPercent.toStringAsFixed(2)}%',
                subtitle: 'Annual opportunity cost',
                color: eff.cashDragPercent > 1
                    ? const Color(0xFFC86B3C)
                    : const Color(0xFF6B8E5A),
              ),
            ),
            const SizedBox(width: 10),
            // Runway
            Expanded(
              child: _MetricBox(
                icon: Icons.flight_takeoff,
                label: 'Runway',
                value: '${eff.runwayMonths.toStringAsFixed(1)} mo',
                subtitle: 'Liquid / Monthly expenses',
                color: eff.runwayMonths >= 6
                    ? const Color(0xFF6B8E5A)
                    : eff.runwayMonths >= 3
                        ? const Color(0xFFB88A3E)
                        : const Color(0xFFA84A3A),
              ),
            ),
          ],
        ),
      ),
      loading: () => const SizedBox(height: 60),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _MetricBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final Color color;

  const _MetricBox({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 6),
              Expanded(
                child: Text(label,
                    style: const TextStyle(color: Color(0xFF8A887F), fontSize: 9),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 2),
          Text(subtitle,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.24), fontSize: 8)),
        ],
      ),
    );
  }
}
