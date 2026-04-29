import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/utils/date_keys.dart';

String buildAnalyticsCsv({
  required DateTime start,
  required DateTime end,
  required List<Category> categories,
  required List<CategoryEntry> entries,
}) {
  final startDate = DateTime(start.year, start.month, start.day);
  final endDate = DateTime(end.year, end.month, end.day);
  final dateRange = _buildDateRange(startDate, endDate);
  final byDateKey = <String, List<CategoryEntry>>{};
  for (final entry in entries) {
    final key = dateKeyFromDate(entry.entryDate);
    byDateKey.putIfAbsent(key, () => []).add(entry);
  }
  final categoryById = {for (final c in categories) c.id: c};
  final headers = [
    'date',
    ...categories.map((c) => _escape(c.title)),
    'total_score',
  ];
  final rows = <String>[];
  rows.add(headers.join(','));
  for (final dt in dateRange) {
    final key = dateKeyFromDate(dt);
    final dayEntries = byDateKey[key] ?? const [];
    final valuesByCategory = _aggregateByCategory(dayEntries, categoryById);
    final totalScore =
        valuesByCategory.values.where((v) => v > 0).length.toString();
    final values = categories.map((c) {
      final v = valuesByCategory[c.id] ?? 0.0;
      return _formatNumber(v);
    }).toList();
    rows.add([key, ...values, totalScore].map(_escape).join(','));
  }
  return rows.join('\n');
}

List<DateTime> _buildDateRange(DateTime start, DateTime end) {
  final days = <DateTime>[];
  var cursor = DateTime(start.year, start.month, start.day);
  final last = DateTime(end.year, end.month, end.day);
  while (!cursor.isAfter(last)) {
    days.add(cursor);
    cursor = cursor.add(const Duration(days: 1));
  }
  return days;
}

Map<String, double> _aggregateByCategory(
  List<CategoryEntry> entries,
  Map<String, Category> categoryById,
) {
  final grouped = <String, List<CategoryEntry>>{};
  for (final entry in entries) {
    grouped.putIfAbsent(entry.categoryId, () => []).add(entry);
  }
  final out = <String, double>{};
  for (final item in grouped.entries) {
    final category = categoryById[item.key];
    if (category == null) continue;
    final values = item.value;
    switch (category.valueType) {
      case CategoryValueType.numeric:
        out[item.key] = values.fold<double>(
          0.0,
          (sum, e) => sum + (e.valueNum ?? e.value),
        );
        break;
      case CategoryValueType.scale:
        final nums = values.map((e) => e.valueNum ?? e.value).toList();
        out[item.key] =
            nums.isEmpty ? 0.0 : nums.reduce((a, b) => a + b) / nums.length;
        break;
      case CategoryValueType.boolean:
        out[item.key] = values
            .where((e) => e.valueBool == true || e.value > 0)
            .length
            .toDouble();
        break;
      case CategoryValueType.text:
        out[item.key] = values
            .where((e) => (e.valueText ?? '').isNotEmpty)
            .length
            .toDouble();
        break;
    }
  }
  return out;
}

String _formatNumber(double value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value.toStringAsFixed(2);
}

String _escape(String value) {
  final needsQuotes =
      value.contains(',') || value.contains('"') || value.contains('\n');
  if (!needsQuotes) return value;
  final escaped = value.replaceAll('"', '""');
  return '"$escaped"';
}
