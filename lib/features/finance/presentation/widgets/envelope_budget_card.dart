import 'package:flutter/material.dart';

import 'package:lifeos/features/finance/domain/services/budget_engine.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// Displays budget envelopes with visual progress bars.
class EnvelopeBudgetCard extends StatelessWidget {
  final List<EnvelopeState> envelopes;
  final double totalIncome;
  final BudgetEngine engine;

  const EnvelopeBudgetCard({
    super.key,
    required this.envelopes,
    required this.totalIncome,
    this.engine = const BudgetEngine(),
  });

  @override
  Widget build(BuildContext context) {
    final unassigned = engine.calculateUnassigned(
        totalIncome: totalIncome, envelopes: envelopes);

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Budget Envelopes',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  )),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: unassigned.abs() < 0.01
                      ? GlassTheme.accentGreen.withValues(alpha: 0.2)
                      : GlassTheme.accentOrange.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  unassigned.abs() < 0.01
                      ? 'Balanced'
                      : '${unassigned >= 0 ? '+' : ''}${unassigned.toStringAsFixed(0)} unassigned',
                  style: TextStyle(
                    color: unassigned.abs() < 0.01
                        ? GlassTheme.accentGreen
                        : GlassTheme.accentOrange,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...envelopes.map((e) => _EnvelopeRow(envelope: e, engine: engine)),
        ],
      ),
    );
  }
}

class _EnvelopeRow extends StatelessWidget {
  final EnvelopeState envelope;
  final BudgetEngine engine;

  const _EnvelopeRow({required this.envelope, required this.engine});

  @override
  Widget build(BuildContext context) {
    final remaining = engine.envelopeRemaining(envelope);
    final total = envelope.allocatedAmount + envelope.rolloverAmount;
    final progress = total > 0
        ? (envelope.spentAmount / total).clamp(0.0, 1.5)
        : 0.0;
    final isOverBudget = remaining < 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(envelope.name,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 14)),
              ),
              Text(
                '${remaining.toStringAsFixed(0)} left',
                style: TextStyle(
                  color: isOverBudget ? const Color(0xFFA84A3A) : const Color(0xFF5C5A53),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation(
                isOverBudget
                    ? const Color(0xFFA84A3A)
                    : progress > 0.8
                        ? GlassTheme.accentOrange
                        : GlassTheme.accentGreen,
              ),
              minHeight: 6,
            ),
          ),
          if (isOverBudget)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Over budget by ${remaining.abs().toStringAsFixed(0)}',
                style: const TextStyle(
                    color: Color(0xFFA84A3A), fontSize: 10),
              ),
            ),
        ],
      ),
    );
  }
}
