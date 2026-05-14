import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/utils/icon_resolver.dart';
import 'package:lifeos/features/analytics/presentation/analytics_provider.dart';
import 'package:lifeos/features/analytics/presentation/widgets/analytics_chart.dart';

class CategoryAnalyticsCard extends ConsumerWidget {
  final String categoryKey;
  final String categoryTitle;
  final int rangeDays;
  final String? rangeLabel;
  final List<CategoryDataPoint> dataPoints;
  final List<ChartPoint> chartSeries;
  final double maxValue;
  final ColorScheme scheme;
  final String? colorHex;
  final int? iconCodePoint;
  final String? iconFontFamily;

  const CategoryAnalyticsCard({
    super.key,
    required this.categoryKey,
    required this.categoryTitle,
    required this.rangeDays,
    this.rangeLabel,
    required this.dataPoints,
    required this.chartSeries,
    required this.maxValue,
    required this.scheme,
    this.colorHex,
    this.iconCodePoint,
    this.iconFontFamily,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expanded =
        ref.watch(analyticsExpandedTrackersProvider).contains(categoryKey);
    final total = dataPoints.fold<double>(0.0, (sum, p) => sum + p.value);
    final avg = dataPoints.isEmpty ? 0.0 : total / dataPoints.length;
    final last7 = dataPoints.length <= 7
        ? dataPoints
        : dataPoints.sublist(dataPoints.length - 7);
    final last7Avg = last7.isEmpty
        ? 0.0
        : last7.fold<double>(0.0, (s, p) => s + p.value) / last7.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: _parseColor(colorHex ?? '#5B8DEF'),
                  child: Icon(
                    iconFromCodePoint(
                        iconCodePoint ?? Icons.category.codePoint),
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  categoryTitle,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              rangeLabel ?? 'Last $rangeDays days',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            AnalyticsChartWithLabels(
              series: chartSeries,
              lineColor: scheme.primary,
              gridColor: scheme.outlineVariant.withValues(alpha: 0.35),
              maxY: maxValue,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _statTile('Total', _formatValue(total))),
                const SizedBox(width: 8),
                Expanded(child: _statTile('Avg', _formatValue(avg))),
                const SizedBox(width: 8),
                Expanded(child: _statTile('Last 7d', _formatValue(last7Avg))),
              ],
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () => ref
                  .read(analyticsExpandedTrackersProvider.notifier)
                  .toggle(categoryKey),
              child: Row(
                children: [
                  const Text(
                    'Last 7 days',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  Icon(expanded ? Icons.expand_less : Icons.expand_more),
                ],
              ),
            ),
            if (expanded) ...[
              const SizedBox(height: 8),
              _tableHeader(context),
              const SizedBox(height: 6),
              if (last7.isEmpty)
                Text(
                  'No entries in this range',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                )
              else
                ...last7.reversed.map((entry) => _entryRow(context, entry)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _tableHeader(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.labelMedium;
    return Row(
      children: [
        Expanded(flex: 3, child: Text('Date', style: labelStyle)),
        Expanded(flex: 2, child: Text('Value', style: labelStyle)),
        Expanded(flex: 5, child: Text('Note / Source', style: labelStyle)),
      ],
    );
  }

  Widget _statTile(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: const Color(0xFF8A887F).withValues(alpha: 0.08),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _entryRow(BuildContext context, CategoryDataPoint entry) {
    final note = entry.note?.trim();
    final source = entry.source?.trim();
    final noteText = [
      if (note != null && note.isNotEmpty) note,
      if (source != null && source.isNotEmpty) 'Source: $source',
    ].join(' • ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(_formatDate(entry.date)),
          ),
          Expanded(
            flex: 2,
            child: Text(_formatValue(entry.value)),
          ),
          Expanded(
            flex: 5,
            child: Text(noteText.isEmpty ? '—' : noteText),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime dt) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)}';
  }

  static String _formatValue(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }

  static Color _parseColor(String hex) {
    final normalized = hex.replaceAll('#', '');
    final value = int.parse('FF$normalized', radix: 16);
    return Color(value);
  }
}
