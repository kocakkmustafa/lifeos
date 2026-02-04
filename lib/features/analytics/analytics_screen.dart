import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/domain/category_models.dart';
import '../../core/services/category_providers.dart';
import 'presentation/analytics_provider.dart';
import 'presentation/widgets/analytics_chart.dart';
import 'presentation/widgets/category_analytics_card.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(analyticsProvider);
    final trackers = ref.watch(trackersProvider);
    final range = ref.watch(analyticsRangeProvider);
    final scale = ref.watch(chartScaleProvider);

    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress Analytics'),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _rangePicker(context, ref, range),
          const SizedBox(height: 12),

          _sectionTitle('Overall'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(range.label,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      )),
                  const SizedBox(height: 10),
                  _scaleToggle(ref, scale),
                  const SizedBox(height: 10),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: AnalyticsChartWithLabels(
                      key: ValueKey(scale),
                      series: state.normalizedSeries,
                      lineColor: scheme.primary,
                      gridColor: scheme.outlineVariant.withOpacity(0.35),
                      maxY: 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'All-in-one (normalized 0-1)',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 10),
                  AnalyticsStackedChartWithLabels(
                    series: state.stackedSeries,
                    colors: trackers.isEmpty
                        ? [scheme.primary]
                        : trackers.map((c) => _parseColor(c.colorHex)).toList(),
                    gridColor: scheme.outlineVariant.withOpacity(0.35),
                    maxY: state.stackedMaxY,
                    categoryTitles: trackers.map((c) => c.title).toList(),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Per-category trends',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._categoryTrendCharts(
                    ref: ref,
                    categories: trackers,
                    scheme: scheme,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _miniStat(
                          title: 'Avg / day',
                          value:
                              '${state.avgScore.toStringAsFixed(2)} / ${state.maxScorePerDay}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _miniStat(
                          title: 'Total score',
                          value: '${state.totalScore}',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          _sectionTitle('By Tracker'),
          const SizedBox(height: 8),
          ...trackers.map((category) {
            final catState = ref.watch(categoryAnalyticsProvider(category.id));
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CategoryAnalyticsCard(
                categoryKey: category.id,
                categoryTitle: category.title,
                rangeDays: range.days,
                rangeLabel: range.label,
                dataPoints: catState.dataPoints,
                chartSeries: catState.chartSeries,
                maxValue: catState.maxValue,
                scheme: scheme,
                colorHex: category.colorHex,
                iconCodePoint: category.iconCodePoint,
                iconFontFamily: category.iconFontFamily,
              ),
            );
          }),

          const SizedBox(height: 2),

          _sectionTitle('Consistency'),
          const SizedBox(height: 8),
          Row(
            children: _builtInSummaryCards(trackers, state, range),
          ),

          const SizedBox(height: 14),

          _sectionTitle('Best streaks (in range)'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _streakChip('Workout', state.bestWorkoutStreak),
                  _streakChip('Diet', state.bestDietStreak),
                  _streakChip('Finance', state.bestFinanceStreak),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          _sectionTitle('Last 4 weeks'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: state.last4Weeks.map((w) {
                  final overall = (w.avgScore / state.maxScorePerDay).clamp(0.0, 1.0);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(w.label, style: const TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: LinearProgressIndicator(value: overall),
                            ),
                            const SizedBox(width: 10),
                            Text('${w.avgScore.toStringAsFixed(2)}/${state.maxScorePerDay}',
                                style: const TextStyle(fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _rateRow('Workout', w.workoutRate),
                        const SizedBox(height: 6),
                        _rateRow('Diet', w.dietRate),
                        const SizedBox(height: 6),
                        _rateRow('Finance', w.financeRate),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          const SizedBox(height: 14),

          _sectionTitle('Insight'),
          const SizedBox(height: 8),
          _infoCard(
            context,
            title: 'Weakness pattern',
            lines: [
              'Zero-score days: ${state.zeroScoreDays} / $range',
              if (state.weakestWeekdays.isNotEmpty)
                'Most common weak weekdays: ${_weekdays(state.weakestWeekdays)}',
            ],
          ),

          const SizedBox(height: 18),
          if (trackers.isNotEmpty) ...[
            _sectionTitle('Plans (overview)'),
            const SizedBox(height: 8),
            _plansOverview(context, trackers),
            const SizedBox(height: 18),
          ],
          _sectionTitle('Recent (last 10)'),
          const SizedBox(height: 8),
          ...state.series.reversed.take(10).map((d) {
            return Card(
              child: ListTile(
                dense: true,
                title: Text(d.dateKey),
                subtitle: Text('Score: ${d.score}/${state.maxScorePerDay}'),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
    );
  }

  Widget _scaleToggle(WidgetRef ref, ChartScale scale) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SegmentedButton<ChartScale>(
        segments: const [
          ButtonSegment(value: ChartScale.day, label: Text('Day')),
          ButtonSegment(value: ChartScale.week, label: Text('Week')),
          ButtonSegment(value: ChartScale.month, label: Text('Month')),
        ],
        selected: {scale},
        onSelectionChanged: (value) {
          ref.read(chartScaleProvider.notifier).setScale(value.first);
        },
      ),
    );
  }

  Widget _rangePicker(BuildContext context, WidgetRef ref, AnalyticsRange range) {
    bool isDays(int days) =>
        range.label == 'Last $days days' && range.days == days;
    return Row(
      children: [
        _pill(
          label: '7d',
          selected: isDays(7),
          onTap: () => ref.read(analyticsRangeProvider.notifier).setDays(7),
        ),
        const SizedBox(width: 8),
        _pill(
          label: '30d',
          selected: isDays(30),
          onTap: () => ref.read(analyticsRangeProvider.notifier).setDays(30),
        ),
        const SizedBox(width: 8),
        _pill(
          label: '90d',
          selected: isDays(90),
          onTap: () => ref.read(analyticsRangeProvider.notifier).setDays(90),
        ),
        const SizedBox(width: 8),
        _pill(
          label: 'Custom',
          selected: !isDays(7) && !isDays(30) && !isDays(90),
          onTap: () => _pickCustomRange(context, ref, range),
        ),
      ],
    );
  }

  Widget _pill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Chip(
        label: Text(label),
        backgroundColor: selected ? null : Colors.grey.shade200,
      ),
    );
  }

  Future<void> _pickCustomRange(
    BuildContext context,
    WidgetRef ref,
    AnalyticsRange current,
  ) async {
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(start: current.start, end: current.end),
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    ref.read(analyticsRangeProvider.notifier).setCustom(picked);
  }

  Widget _miniStat({required String title, required String value}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.withOpacity(0.08),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required double percent,
    required IconData icon,
    Color? color,
  }) {
    final pct = (percent * 100).round();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(value: percent.clamp(0.0, 1.0)),
            const SizedBox(height: 8),
            Text('$value  •  $pct%',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _streakChip(String label, int days) {
    return Chip(
      label: Text('$label: ${days}d'),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _rateRow(String label, double rate) {
    final pct = (rate * 100).round();
    return Row(
      children: [
        SizedBox(width: 70, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
        Expanded(child: LinearProgressIndicator(value: rate.clamp(0.0, 1.0))),
        const SizedBox(width: 8),
        Text('$pct%'),
      ],
    );
  }

  Widget _infoCard(
    BuildContext context, {
    required String title,
    required List<String> lines,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: scheme.primaryContainer.withOpacity(0.35),
        border: Border.all(color: scheme.outlineVariant.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          ...lines.map((l) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(l),
              )),
        ],
      ),
    );
  }

  static String _weekdays(List<int> wds) {
    String name(int wd) => switch (wd) {
          1 => 'Mon',
          2 => 'Tue',
          3 => 'Wed',
          4 => 'Thu',
          5 => 'Fri',
          6 => 'Sat',
          _ => 'Sun',
        };
    return wds.map(name).join(', ');
  }

  Widget _plansOverview(BuildContext context, List<Category> categories) {
    return Consumer(builder: (context, ref, _) {
      final plans = ref.watch(categoryPlansProvider);
      if (plans.isEmpty) {
        return const Text('No plans yet.');
      }

      final byCategory = <String, Category>{for (final c in categories) c.id: c};
      final grouped = <PlanCadence, List<CategoryPlan>>{};
      for (final p in plans) {
        grouped.putIfAbsent(p.cadence, () => []).add(p);
      }

      Widget cadenceSection(PlanCadence cadence, String title) {
        final items = grouped[cadence] ?? const [];
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            ...items.take(3).map((plan) {
              final cat = byCategory[plan.categoryId];
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    if (cat != null)
                      CircleAvatar(
                        radius: 10,
                        backgroundColor: _parseColor(cat.colorHex),
                        child: Icon(
                          IconData(cat.iconCodePoint, fontFamily: cat.iconFontFamily),
                          size: 12,
                          color: Colors.white,
                        ),
                      )
                    else
                      const CircleAvatar(radius: 10),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${cat?.title ?? 'Category'} • ${plan.title}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      }

      return Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              cadenceSection(PlanCadence.daily, 'Daily'),
              cadenceSection(PlanCadence.weekly, 'Weekly'),
              cadenceSection(PlanCadence.monthly, 'Monthly'),
              cadenceSection(PlanCadence.yearly, 'Yearly'),
            ],
          ),
        ),
      );
    });
  }

  List<Widget> _categoryTrendCharts({
    required WidgetRef ref,
    required List<Category> categories,
    required ColorScheme scheme,
  }) {
    if (categories.isEmpty) {
      return [
        Text(
          'No categories yet.',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      ];
    }

    final charts = <Widget>[];
    for (int i = 0; i < categories.length; i++) {
      final category = categories[i];
      final catState = ref.watch(categoryAnalyticsProvider(category.id));
      final chartSeries = catState.chartSeries;
      final maxValue = catState.maxValue;

      charts.add(Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 10,
                backgroundColor: _parseColor(category.colorHex),
                child: Icon(
                  IconData(
                    category.iconCodePoint,
                    fontFamily: category.iconFontFamily,
                  ),
                  size: 12,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                category.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnalyticsChartWithLabels(
            series: chartSeries,
            lineColor: _parseColor(category.colorHex),
            gridColor: scheme.outlineVariant.withOpacity(0.35),
            maxY: maxValue,
          ),
        ],
      ));

      if (i < categories.length - 1) {
        charts.add(const SizedBox(height: 12));
      }
    }

    return charts;
  }

  List<Widget> _builtInSummaryCards(
    List<Category> categories,
    AnalyticsState state,
    AnalyticsRange range,
  ) {
    Category? byTitle(String title) {
      for (final c in categories) {
        if (c.title.toLowerCase() == title.toLowerCase()) return c;
      }
      return null;
    }

    final workout = byTitle('Workout');
    final diet = byTitle('Diet');
    final finance = byTitle('Finance');

    final cards = <Widget>[
      Expanded(
        child: _statCard(
                  title: 'Workout',
          value: '${state.workoutDays}/${range.days}',
          percent: state.workoutDays / range.days,
          icon: workout == null
              ? Icons.fitness_center
              : IconData(workout.iconCodePoint, fontFamily: workout.iconFontFamily),
          color: workout == null ? null : _parseColor(workout.colorHex),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: _statCard(
          title: 'Diet',
          value: '${state.dietDays}/${range.days}',
          percent: state.dietDays / range.days,
          icon: diet == null
              ? Icons.restaurant
              : IconData(diet.iconCodePoint, fontFamily: diet.iconFontFamily),
          color: diet == null ? null : _parseColor(diet.colorHex),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: _statCard(
          title: 'Finance',
          value: '${state.financeDays}/${range.days}',
          percent: state.financeDays / range.days,
          icon: finance == null
              ? Icons.account_balance_wallet
              : IconData(finance.iconCodePoint, fontFamily: finance.iconFontFamily),
          color: finance == null ? null : _parseColor(finance.colorHex),
        ),
      ),
    ];
    return cards;
  }

  static Color _parseColor(String hex) {
    final normalized = hex.replaceAll('#', '');
    final value = int.parse('FF$normalized', radix: 16);
    return Color(value);
  }
}
