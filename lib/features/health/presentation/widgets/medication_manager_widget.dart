import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/exports/health_models.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

/// Medication & Supplement Manager dashboard widget.
class MedicationManagerWidget extends ConsumerWidget {
  const MedicationManagerWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medsAsync = ref.watch(medicationsV2Provider);
    return GlassHealthCard(
      onTap: () => context.push('/health/meds'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassCardHeader(
            title: 'Medications & Supplements',
            icon: Icons.medication_rounded,
            accentColor: Color(0xFFC86B3C),
            trailing:
                Icon(Icons.chevron_right, color: Colors.white24, size: 20),
          ),
          const SizedBox(height: 12),
          medsAsync.when(
            data: (meds) {
              final active = meds.where((m) => m.isActive).toList();
              if (active.isEmpty) {
                return const Center(
                  child: Text('No active medications',
                      style: TextStyle(color: Color(0xFF8A887F), fontSize: 12)),
                );
              }
              return Column(
                children: active.map((med) => _MedCard(med: med)).toList(),
              );
            },
            loading: () =>
                const LinearProgressIndicator(color: Color(0xFFC86B3C)),
            error: (_, __) =>
                const Text('Error', style: TextStyle(color: Color(0xFFA84A3A))),
          ),
        ],
      ),
    );
  }
}

class _MedCard extends StatelessWidget {
  final MedicationRecord med;
  const _MedCard({required this.med});

  @override
  Widget build(BuildContext context) {
    final isSupplement = med.category == 'supplement';
    final color = isSupplement ? const Color(0xFF6B8E5A) : const Color(0xFFC86B3C);

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Icon(
            isSupplement ? Icons.spa : Icons.medication,
            color: color,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  med.name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                ),
                Text(
                  med.dosage,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4), fontSize: 10),
                ),
              ],
            ),
          ),
          if (med.effectivenessRating != null) ...[
            ...List.generate(
                5,
                (i) => Icon(
                      i < med.effectivenessRating!
                          ? Icons.star
                          : Icons.star_border,
                      color: const Color(0xFFB88A3E),
                      size: 10,
                    )),
            const SizedBox(width: 6),
          ],
          if (med.isCyclic)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF8E6BA0).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text('CYCLE',
                  style: TextStyle(
                      color: Color(0xFF8E6BA0),
                      fontSize: 8,
                      fontWeight: FontWeight.bold)),
            ),
          if (med.monthlyCost != null) ...[
            const SizedBox(width: 6),
            Text(
              '\$${med.monthlyCost!.toStringAsFixed(0)}/mo',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3), fontSize: 9),
            ),
          ],
        ],
      ),
    );
  }
}
