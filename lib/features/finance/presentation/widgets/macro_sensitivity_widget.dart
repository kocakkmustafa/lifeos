import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/domain/services/finance_projection_service.dart';
import 'package:lifeos/features/finance/providers/finance_advanced_providers.dart';

/// Macro Sensitivity Panel — interest rate, inflation, equity & crypto beta.
class MacroSensitivityWidget extends ConsumerWidget {
  const MacroSensitivityWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final macroAsync = ref.watch(macroSensitivityProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14161A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: macroAsync.when(
        data: (macro) => _buildContent(macro),
        loading: () => const SizedBox(
          height: 100,
          child: Center(
            child: CircularProgressIndicator(
                color: Color(0xFFE2DFD7), strokeWidth: 2),
          ),
        ),
        error: (e, _) => Text('Error: $e',
            style: const TextStyle(color: Color(0xFFA84A3A), fontSize: 10)),
      ),
    );
  }

  Widget _buildContent(MacroSensitivity macro) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'MACRO SENSITIVITY',
          style: TextStyle(
            color: Color(0xFF8A887F),
            fontSize: 10,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _SensBar(
                label: 'Interest Rate',
                value: macro.interestRateSens,
                icon: Icons.account_balance,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SensBar(
                label: 'Inflation',
                value: macro.inflationSens,
                icon: Icons.local_fire_department,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _SensBar(
                label: 'Equity Beta',
                value: macro.equityBeta,
                icon: Icons.show_chart,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SensBar(
                label: 'Crypto Beta',
                value: macro.cryptoBeta,
                icon: Icons.currency_bitcoin,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(Icons.public, color: Color(0xFF5A6B8E), size: 14),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _interpretation(macro),
                  style: const TextStyle(color: Color(0xFF8A887F), fontSize: 10),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _interpretation(MacroSensitivity m) {
    final parts = <String>[];
    if (m.interestRateSens < -0.2) {
      parts.add('sensitive to rate hikes');
    }
    if (m.inflationSens > 0.3) {
      parts.add('inflation-hedged');
    } else if (m.inflationSens < -0.1) {
      parts.add('inflation-vulnerable');
    }
    if (m.cryptoBeta > 0.5) {
      parts.add('high crypto exposure');
    }
    if (parts.isEmpty) return 'Portfolio has balanced macro exposure.';
    return 'Portfolio is ${parts.join(', ')}.';
  }
}

class _SensBar extends StatelessWidget {
  final String label;
  final double value;
  final IconData icon;

  const _SensBar({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final absVal = value.abs();
    final Color color;
    if (absVal > 0.5) {
      color = const Color(0xFFA84A3A);
    } else if (absVal > 0.2) {
      color = const Color(0xFFC86B3C);
    } else {
      color = const Color(0xFF6B8E5A);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 12),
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
          Text(
            '${value >= 0 ? '+' : ''}${value.toStringAsFixed(2)}',
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: (absVal / 1.0).clamp(0, 1),
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              valueColor: AlwaysStoppedAnimation(color.withValues(alpha: 0.5)),
              minHeight: 3,
            ),
          ),
        ],
      ),
    );
  }
}
