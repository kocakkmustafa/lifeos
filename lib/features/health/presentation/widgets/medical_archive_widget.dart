import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/exports/health_models.dart';
import 'package:lifeos/features/health/domain/services/inflammation_watch_service.dart';
import 'package:lifeos/features/health/domain/services/risk_trajectory_service.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

/// Biology & Medical Archive dashboard widget.
class MedicalArchiveWidget extends ConsumerWidget {
  const MedicalArchiveWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bloodAsync = ref.watch(bloodTestsProvider);
    final docsAsync = ref.watch(medicalDocumentsProvider);
    final inflammationAsync = ref.watch(inflammationTrendProvider);

    return GlassHealthCard(
      onTap: () => Navigator.of(context).pushNamed('/health/connect'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassCardHeader(
            title: 'Biology & Medical Archive',
            icon: Icons.biotech_rounded,
            accentColor: Color(0xFFC86B3C),
            trailing:
                Icon(Icons.chevron_right, color: Colors.white24, size: 20),
          ),
          const SizedBox(height: 12),

          // Blood test summary
          bloodAsync.when(
            data: (tests) {
              if (tests.isEmpty) {
                return const _EmptyState(
                    message: 'No blood tests recorded', icon: Icons.science);
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recent Blood Work',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 11,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  ...tests.take(3).map((test) => _BloodTestRow(test: test)),
                ],
              );
            },
            loading: () =>
                const LinearProgressIndicator(color: Color(0xFFC86B3C)),
            error: (_, __) =>
                const Text('Error', style: TextStyle(color: Color(0xFFA84A3A))),
          ),
          const SizedBox(height: 10),

          // Inflammation Watch
          inflammationAsync.when(
            data: (trend) => _InflammationWatchSection(trend: trend),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 10),

          // Document vault summary
          docsAsync.when(
            data: (docs) => _DocumentVaultBar(count: docs.length),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          const SizedBox(height: 10),
          // Quick categories
          const Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _CategoryChip(label: 'CBC', icon: Icons.bloodtype),
              _CategoryChip(label: 'Lipid', icon: Icons.favorite),
              _CategoryChip(label: 'Thyroid', icon: Icons.thermostat),
              _CategoryChip(label: 'Vitamins', icon: Icons.wb_sunny),
              _CategoryChip(label: 'Liver', icon: Icons.local_hospital),
              _CategoryChip(label: 'Kidney', icon: Icons.water_drop),
            ],
          ),
        ],
      ),
    );
  }
}

class _BloodTestRow extends StatelessWidget {
  final BloodTestRecord test;
  const _BloodTestRow({required this.test});

  @override
  Widget build(BuildContext context) {
    final abnormal = test.abnormalCount;
    final color = abnormal == 0 ? const Color(0xFF6B8E5A) : const Color(0xFFB88A3E);

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.12)),
        ),
        child: Row(
          children: [
            Icon(
              abnormal == 0 ? Icons.check_circle : Icons.warning_rounded,
              color: color,
              size: 14,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    test.category.name.toUpperCase(),
                    style: const TextStyle(
                        color: Color(0xFF5C5A53),
                        fontSize: 11,
                        fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${test.markers.length} markers${abnormal > 0 ? " ($abnormal flagged)" : " - all normal"}',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.4),
                        fontSize: 10),
                  ),
                ],
              ),
            ),
            Text(
              '${test.date.day}/${test.date.month}/${test.date.year}',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3), fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentVaultBar extends StatelessWidget {
  final int count;
  const _DocumentVaultBar({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.folder_special, color: Color(0xFFB88A3E), size: 16),
          const SizedBox(width: 8),
          Text(
            'Document Vault: $count files',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6), fontSize: 11),
          ),
          const Spacer(),
          Icon(Icons.lock,
              color: const Color(0xFF6B8E5A).withValues(alpha: 0.5), size: 14),
          const SizedBox(width: 4),
          Text('Encrypted',
              style: TextStyle(
                  color: const Color(0xFF6B8E5A).withValues(alpha: 0.5),
                  fontSize: 9)),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  const _CategoryChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFFC86B3C), size: 12),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(color: Color(0xFF8A887F), fontSize: 10)),
        ],
      ),
    );
  }
}

class _InflammationWatchSection extends StatelessWidget {
  final InflammationTrend trend;
  const _InflammationWatchSection({required this.trend});

  @override
  Widget build(BuildContext context) {
    if (trend.crpValues.isEmpty) return const SizedBox.shrink();

    final color = trend.spikeDetected
        ? const Color(0xFFA84A3A)
        : trend.trendDirection == TrendDirection.worsening
            ? const Color(0xFFB88A3E)
            : const Color(0xFF6B8E5A);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                trend.spikeDetected
                    ? Icons.local_fire_department
                    : Icons.science,
                color: color,
                size: 14,
              ),
              const SizedBox(width: 6),
              Text('Inflammation Watch',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
              const Spacer(),
              if (trend.latestCRP != null)
                Text(
                  'CRP: ${trend.latestCRP!.toStringAsFixed(1)} mg/L',
                  style: TextStyle(
                      color: color, fontSize: 10, fontWeight: FontWeight.w600),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            trend.interpretation,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5), fontSize: 9),
          ),
          if (trend.possibleCorrelations.isNotEmpty) ...[
            const SizedBox(height: 3),
            ...trend.possibleCorrelations.map((c) => Text(
                  c,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.35),
                      fontSize: 8,
                      fontStyle: FontStyle.italic),
                )),
          ],
          const SizedBox(height: 3),
          Text(
            trend.disclaimer,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.18),
                fontSize: 7,
                fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  final IconData icon;
  const _EmptyState({required this.message, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Icon(icon, color: Colors.white24, size: 28),
          const SizedBox(height: 4),
          Text(message,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3), fontSize: 12)),
        ],
      ),
    );
  }
}
