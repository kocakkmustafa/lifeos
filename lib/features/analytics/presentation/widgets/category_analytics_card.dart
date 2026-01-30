import 'package:flutter/material.dart';

import '../analytics_provider.dart';
import 'analytics_chart.dart';

class CategoryAnalyticsCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final entries = dataPoints
        .where((p) =>
            p.value != 0 ||
            (p.note != null && p.note!.isNotEmpty) ||
            (p.source != null && p.source!.isNotEmpty))
        .toList()
        .reversed
        .toList();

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
                    IconData(
                      iconCodePoint ?? Icons.category.codePoint,
                      fontFamily: iconFontFamily ?? 'MaterialIcons',
                    ),
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  categoryTitle,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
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
              gridColor: scheme.outlineVariant.withOpacity(0.35),
              maxY: maxValue,
            ),
            const SizedBox(height: 12),
            _tableHeader(context),
            const SizedBox(height: 6),
            if (entries.isEmpty)
              Text(
                'No entries in this range',
                style: TextStyle(color: scheme.onSurfaceVariant),
              )
            else
              ...entries.map((entry) => _entryRow(context, entry)),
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
