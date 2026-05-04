import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/libraries/lab_reference_ranges_library.dart';
import 'package:lifeos/features/health/providers/lab_results_provider.dart';
import 'package:lifeos/features/health/repositories/lab_results_repository.dart';
import 'package:lifeos/ui/screens/health/lab_results/widgets/lab_status_badge.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

/// `/health/labs/marker/:id` — historical trend chart + reference band overlay.
class LabMarkerTrendScreen extends ConsumerWidget {
  final String markerId;
  const LabMarkerTrendScreen({super.key, required this.markerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.lifeos;
    final repo = ref.watch(labResultsRepositoryProvider);
    final history = ref.watch(labMarkerHistoryProvider(markerId));
    final trend = ref.watch(labTrendProvider(markerId));
    final reference = repo.referenceFor(markerId);

    return Scaffold(
      backgroundColor: t.bgPrimary,
      appBar: AppBar(
        backgroundColor: t.bgPrimary,
        elevation: 0,
        title: Text(
          reference?.nameTr ?? markerId,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.s4),
        children: [
          if (reference != null) _ReferenceCard(reference: reference),
          const SizedBox(height: AppSpace.s4),
          if (history.length < 2)
            _SinglePointHint(history: history)
          else ...[
            SectionHeader('Zaman içinde değişim'),
            const SizedBox(height: AppSpace.s2),
            _TrendChart(history: history.reversed.toList(), reference: reference),
            const SizedBox(height: AppSpace.s3),
            _TrendSummary(trend: trend),
          ],
          const SizedBox(height: AppSpace.s4),
          SectionHeader('Geçmiş ölçümler'),
          ...history.map((r) {
            final status = parseLabStatus(r.status);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${r.sampleDate.year}-${_two(r.sampleDate.month)}-${_two(r.sampleDate.day)}',
                      style: AppTypography.mono(
                          size: 12, color: t.inkSecondary),
                    ),
                  ),
                  Text('${_fmt(r.value)} ${r.unit}',
                      style: AppTypography.mono(
                          size: 13,
                          weight: FontWeight.w600,
                          color: t.inkPrimary)),
                  const SizedBox(width: AppSpace.s2),
                  if (status != null)
                    LabStatusBadge(status: status, dense: true),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  static String _two(int v) => v.toString().padLeft(2, '0');
  static String _fmt(double v) {
    if (v == v.roundToDouble()) return v.toStringAsFixed(0);
    return v.toStringAsFixed(2);
  }
}

class _ReferenceCard extends StatelessWidget {
  final LabReferenceRange reference;
  const _ReferenceCard({required this.reference});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Container(
      padding: const EdgeInsets.all(AppSpace.s4),
      decoration: BoxDecoration(
        color: t.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: t.line, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(reference.descriptionTr,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: t.inkSecondary)),
          const SizedBox(height: AppSpace.s3),
          Text('Birim: ${reference.unit}'
              '${reference.siUnit != null ? '  (SI: ${reference.siUnit})' : ''}',
              style: AppTypography.mono(size: 12, color: t.inkTertiary)),
          if (reference.unitConversion != null) ...[
            const SizedBox(height: 2),
            Text(reference.unitConversion!,
                style: AppTypography.mono(size: 11, color: t.inkTertiary)),
          ],
          const SizedBox(height: AppSpace.s3),
          Text('Yorum',
              style: AppTypography.label(color: t.inkTertiary)),
          const SizedBox(height: 4),
          Text(reference.interpretationTr,
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpace.s3),
          Text('Sonraki adımlar',
              style: AppTypography.label(color: t.inkTertiary)),
          const SizedBox(height: 4),
          Text(reference.followUpTr,
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpace.s3),
          Text('Kaynak: ${reference.source}',
              style: AppTypography.mono(size: 10, color: t.inkTertiary)),
        ],
      ),
    );
  }
}

class _TrendChart extends StatelessWidget {
  /// History in oldest → newest order.
  final List history;
  final LabReferenceRange? reference;
  const _TrendChart({required this.history, required this.reference});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final spots = <FlSpot>[
      for (var i = 0; i < history.length; i++)
        FlSpot(i.toDouble(), (history[i].value as double)),
    ];
    final minY = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);
    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    final pad = (maxY - minY) * 0.15;
    final yMin = (minY - pad).clamp(0.0, double.infinity);
    final yMax = maxY + pad;

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          minY: yMin,
          maxY: yMax,
          gridData: FlGridData(
            show: true,
            horizontalInterval: ((yMax - yMin) / 4).clamp(1, double.infinity),
            getDrawingHorizontalLine: (_) =>
                FlLine(color: t.line, strokeWidth: 0.5),
            drawVerticalLine: false,
          ),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                getTitlesWidget: (v, _) => Text(
                  v.toStringAsFixed(0),
                  style:
                      AppTypography.mono(size: 10, color: t.inkTertiary),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (v, _) {
                  final i = v.toInt();
                  if (i < 0 || i >= history.length) return const SizedBox();
                  final d = history[i].sampleDate as DateTime;
                  return Text('${d.month}/${d.day}',
                      style: AppTypography.mono(
                          size: 10, color: t.inkTertiary));
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: false,
              color: AppColors.accent,
              barWidth: 2,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                  radius: 3,
                  color: AppColors.accent,
                  strokeWidth: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendSummary extends StatelessWidget {
  final LabTrend trend;
  const _TrendSummary({required this.trend});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final dirArrow = trend.direction == 'up'
        ? '↑'
        : trend.direction == 'down'
            ? '↓'
            : '→';
    final pct = trend.percentChange.toStringAsFixed(1);
    return Container(
      padding: const EdgeInsets.all(AppSpace.s3),
      decoration: BoxDecoration(
        color: t.bgInset,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Yön',
                    style: AppTypography.label(color: t.inkTertiary)),
                Text(
                  '$dirArrow ${trend.direction == 'flat' ? 'sabit' : trend.direction == 'up' ? 'yükseliyor' : 'düşüyor'}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('İlk → son değişim',
                    style: AppTypography.label(color: t.inkTertiary)),
                Text(
                  '$pct%',
                  style: AppTypography.mono(
                      size: 18,
                      weight: FontWeight.w600,
                      color: t.inkPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SinglePointHint extends StatelessWidget {
  final List history;
  const _SinglePointHint({required this.history});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Container(
      padding: const EdgeInsets.all(AppSpace.s4),
      decoration: BoxDecoration(
        color: t.bgInset,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        history.isEmpty
            ? 'Bu marker için henüz ölçüm yok.'
            : 'Trend grafiği için en az 2 ölçüm gerekli — yeni bir tahlil eklediğinde burada gösterilecek.',
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(color: t.inkSecondary),
      ),
    );
  }
}
