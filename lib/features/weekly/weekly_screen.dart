import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/weekly/presentation/weekly_provider.dart';
import 'package:lifeos/core/utils/date_keys.dart';
import 'package:lifeos/core/utils/icon_resolver.dart';

class WeeklyScreen extends ConsumerWidget {
  const WeeklyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(weeklySummaryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Summary'),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Last 7 days', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          ...summary.categories.map((category) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _stat(
                    category.category.title,
                    category.count,
                    category.bestStreak,
                    colorHex: category.category.colorHex,
                    iconCodePoint: category.category.iconCodePoint,
                    iconFontFamily: category.category.iconFontFamily,
                  ),
                  _bar(
                    category.valuesNewestToOldest,
                    colorHex: category.category.colorHex,
                  ),
                ],
              )),
          const SizedBox(height: 20),
          Card(
            color: Colors.amberAccent,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '📉 Weakest focus this week: ${summary.weakestLabel}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Daily breakdown',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...summary.days.map((d) => Card(
                child: ListTile(
                  title: Text(_formatDateLabel(d.dateKey)),
                  subtitle: Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    children: summary.categories
                        .map((c) => _badge(
                              c.category.title,
                              d.completedByCategoryId[c.category.id] ?? false,
                              d.valueByCategoryId[c.category.id] ?? 0.0,
                              c.category.unit,
                              c.category.colorHex,
                            ))
                        .toList(),
                  ),
                  onTap: () => _openEdit(context, d.dateKey),
                  onLongPress: () => _openEdit(context, d.dateKey),
                ),
              )),
        ],
      ),
    );
  }

  Widget _stat(
    String label,
    int count,
    int bestStreak, {
    required String colorHex,
    required int iconCodePoint,
    required String iconFontFamily,
  }) {
    final _ = iconFontFamily;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: _parseColor(colorHex),
            child: Icon(
              iconFromCodePoint(iconCodePoint),
              size: 14,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$label: $count / 7  •  best streak: $bestStreak',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  // values: newest -> oldest
  Widget _bar(List<bool> valuesNewestToOldest, {required String colorHex}) {
    final valuesOldestToNewest = valuesNewestToOldest.reversed.toList();

    return Row(
      children: valuesOldestToNewest
          .map((v) => Expanded(
                child: Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                  height: 10,
                  decoration: BoxDecoration(
                    color: v ? _parseColor(colorHex) : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _badge(
    String label,
    bool ok,
    double value,
    String unit,
    String colorHex,
  ) {
    final valueLabel = _formatValue(value, unit, ok);
    return Chip(
      label: Text('$label: $valueLabel ${ok ? "✅" : "—"}'),
      backgroundColor: ok ? _parseColor(colorHex).withValues(alpha: 0.2) : null,
    );
  }

  void _openEdit(BuildContext context, String dateKey) {
    context.push('/log/edit?date=$dateKey');
  }

  Color _parseColor(String hex) {
    final normalized = hex.replaceAll('#', '');
    final value = int.parse('FF$normalized', radix: 16);
    return Color(value);
  }

  String _formatDateLabel(String dateKey) {
    final dt = dateFromKey(dateKey);
    final dayNames = {
      1: 'Pazartesi',
      2: 'Salı',
      3: 'Çarşamba',
      4: 'Perşembe',
      5: 'Cuma',
      6: 'Cumartesi',
      7: 'Pazar',
    };
    String two(int v) => v.toString().padLeft(2, '0');
    final date = '${two(dt.day)}.${two(dt.month)}.${dt.year}';
    final name = dayNames[dt.weekday] ?? '';
    return '$date ($name)';
  }

  String _formatValue(double value, String unit, bool ok) {
    if (!ok && value == 0) return '—';
    final display = value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(2);
    return unit.isEmpty ? display : '$display $unit';
  }
}
