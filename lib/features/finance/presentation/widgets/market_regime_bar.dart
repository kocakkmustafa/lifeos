import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/domain/services/finance_projection_service.dart';
import 'package:lifeos/features/finance/providers/finance_advanced_providers.dart';

/// Slim horizontal market regime status strip at top of dashboard.
class MarketRegimeBar extends ConsumerWidget {
  const MarketRegimeBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final regimeAsync = ref.watch(marketRegimeProvider);

    return regimeAsync.when(
      data: (regime) {
        final config = _regimeConfig(regime);
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: config.color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: config.color.withValues(alpha: 0.15)),
          ),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: config.color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: config.color.withValues(alpha: 0.5),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'MARKET REGIME',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.35),
                  fontSize: 8,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                config.label,
                style: TextStyle(
                  color: config.color,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                config.description,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3),
                  fontSize: 9,
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  _RegimeConfig _regimeConfig(MarketRegime regime) {
    switch (regime) {
      case MarketRegime.expansion:
        return const _RegimeConfig(
          color: Color(0xFF6B8E5A),
          label: 'Expansion',
          description: 'Risk-On',
        );
      case MarketRegime.stress:
        return const _RegimeConfig(
          color: Color(0xFFA84A3A),
          label: 'Stress',
          description: 'Risk-Off',
        );
      case MarketRegime.neutral:
        return const _RegimeConfig(
          color: Color(0xFFB88A3E),
          label: 'Neutral',
          description: 'Balanced',
        );
    }
  }
}

class _RegimeConfig {
  final Color color;
  final String label;
  final String description;
  const _RegimeConfig({
    required this.color,
    required this.label,
    required this.description,
  });
}
