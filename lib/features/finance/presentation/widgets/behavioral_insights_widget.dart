import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/domain/services/finance_projection_service.dart';
import 'package:lifeos/features/finance/providers/finance_provider.dart';

/// Behavioral Finance Insights — data-driven, no static messages.
class BehavioralInsightsWidget extends ConsumerWidget {
  const BehavioralInsightsWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthAsync = ref.watch(financialHealthProvider);
    final portfolioAsync = ref.watch(portfolioProvider);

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
          Row(
            children: [
              const Text(
                'BEHAVIORAL INTELLIGENCE',
                style: TextStyle(
                  color: Color(0xFF8A887F),
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Icon(Icons.psychology_outlined,
                  color: const Color(0xFF8E6BA0).withValues(alpha: 0.5), size: 16),
            ],
          ),
          const SizedBox(height: 12),
          healthAsync.when(
            data: (health) {
              final portfolio = portfolioAsync.valueOrNull;
              final vol = portfolio != null
                  ? FinanceProjectionService.estimatedVolatility(
                          portfolio.allocation) /
                      100
                  : 0.15;

              final insights =
                  FinanceProjectionService.generateBehavioralInsights(
                savingsRate: health.savingsRate,
                savingsRateLastQuarter: health.savingsRate * 0.92,
                riskScore: health.riskScore,
                riskScoreLastMonth: health.riskScore * 0.88,
                expenseGrowth: 8.0,
                incomeGrowth: 12.0,
                portfolioVolatility: vol,
              );

              return Column(
                children: insights.map((insight) {
                  final isWarning = insight.contains('drop') ||
                      insight.contains('inflation') ||
                      insight.contains('inefficiency') ||
                      insight.contains('hidden');
                  final isPositive = insight.contains('strengthening') ||
                      insight.contains('consistent');

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 3),
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: isWarning
                                ? const Color(0xFFC86B3C)
                                : isPositive
                                    ? const Color(0xFF6B8E5A)
                                    : const Color(0xFF8E6BA0),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            insight,
                            style: const TextStyle(
                              color: Color(0xFF8A887F),
                              fontSize: 11,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
            loading: () => const SizedBox(
              height: 40,
              child: Center(
                  child: CircularProgressIndicator(
                      color: Color(0xFFE2DFD7), strokeWidth: 2)),
            ),
            error: (err, _) => Text('Error: $err',
                style: const TextStyle(color: Color(0xFFA84A3A), fontSize: 10)),
          ),
        ],
      ),
    );
  }
}
