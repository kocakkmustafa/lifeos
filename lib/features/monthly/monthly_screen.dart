import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/monthly/monthly_summary_providers.dart';
import 'package:lifeos/features/monthly/presentation/monthly_provider.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/utils/icon_resolver.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

class MonthlyScreen extends ConsumerWidget {
  const MonthlyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(monthlyProvider);

    final firstDay = DateTime(state.year, state.month, 1);
    final startOffset = (firstDay.weekday + 6) % 7; // Monday=0
    final totalCells = startOffset + state.days.length;
    final rows = (totalCells / 7).ceil();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.monthlyTitle(state.year, state.month.toString().padLeft(2, '0')),
        ),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
        actions: [
          IconButton(
            tooltip: l10n.monthlyPrevTooltip,
            onPressed: () => ref.read(monthCursorProvider.notifier).prev(),
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            tooltip: l10n.monthlyNextTooltip,
            onPressed: () => ref.read(monthCursorProvider.notifier).next(),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _totalsCard(l10n, state),
            const SizedBox(height: 12),
            // v2 L-070: özet motorunun aylık kolu buraya bağlandı. Önceden
            // `MonthlySummaries` tablosuna yazılıyor ama lib içinde HİÇ
            // okunmuyordu — paywall'da paralı satılan "Aylık özet" satırının
            // arkasındaki hesap kimsenin görmediği bir tabloya gidiyordu.
            _MonthlyEngineSummary(
              month: '${state.year}-${state.month.toString().padLeft(2, '0')}',
            ),
            _weekHeader(l10n),
            const SizedBox(height: 8),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  childAspectRatio: 1.15,
                ),
                itemCount: rows * 7,
                itemBuilder: (context, index) {
                  final dayIndex = index - startOffset;
                  if (dayIndex < 0 || dayIndex >= state.days.length) {
                    return const SizedBox.shrink();
                  }
                  final day = state.days[dayIndex];
                  return _dayCell(context, day, state);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _totalsCard(AppLocalizations l10n, MonthState state) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            ...state.categories.map(
              (c) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: _parseColor(c.category.colorHex),
                      child: Icon(
                        iconFromCodePoint(c.category.iconCodePoint),
                        size: 14,
                        color: LifePalette.contrastingInk(
                          _parseColor(c.category.colorHex),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${c.category.title}: ${c.count}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      l10n.monthlyBestStreak(c.bestStreak),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _weekHeader(AppLocalizations l10n) {
    final labels = [
      l10n.monthlyWeekdayMon,
      l10n.monthlyWeekdayTue,
      l10n.monthlyWeekdayWed,
      l10n.monthlyWeekdayThu,
      l10n.monthlyWeekdayFri,
      l10n.monthlyWeekdaySat,
      l10n.monthlyWeekdaySun,
    ];
    return Row(
      children: labels
          .map(
            (l) => Expanded(
              child: Center(
                child: Text(
                  l,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Color _heatColor(BuildContext context, MonthDay day) {
    if (!day.hasData) return Colors.transparent;

    final base = Theme.of(context).colorScheme.primary;
    final opacity = switch (day.score) {
      0 => 0.10,
      1 => 0.22,
      2 => 0.36,
      _ => 0.52,
    };
    return base.withValues(alpha: opacity);
  }

  Widget _dayCell(BuildContext context, MonthDay day, MonthState state) {
    final l10n = AppLocalizations.of(context)!;
    final dayNum = day.date.day;
    final completedCount = day.completedByCategoryId.values
        .where((v) => v)
        .length;
    final total = day.completedByCategoryId.length;
    final completedColors = day.completedByCategoryId.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    return InkWell(
      onTap: () => _openEdit(context, day.key),
      child: Card(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: _heatColor(context, day),
          ),
          padding: const EdgeInsets.all(6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$dayNum',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                l10n.monthlyDayDone(completedCount, total),
                style: const TextStyle(fontSize: 10),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 2,
                children: completedColors.take(4).map((id) {
                  final cat = _categoryById(state, id);
                  if (cat == null) return const SizedBox.shrink();
                  return Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _parseColor(cat.colorHex),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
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

  Category? _categoryById(MonthState state, String id) {
    for (final c in state.categories) {
      if (c.category.id == id) return c.category;
    }
    return null;
  }
}

/// Özet motorunun aylık metrikleri. Verisi olmayan satır ÇİZİLMEZ; hiç veri
/// yoksa bölüm hiç açılmaz (boş bir kart "veri yok"tan başka bir şey iddia
/// etmesin).
class _MonthlyEngineSummary extends ConsumerWidget {
  const _MonthlyEngineSummary({required this.month});
  final String month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(monthlySummaryProvider(month));

    return async.maybeWhen(
      orElse: () => const SizedBox.shrink(),
      data: (summary) {
        if (!monthlySummaryHasData(summary)) return const SizedBox.shrink();
        final m = summary!.metrics;
        num n(String k) => m[k] as num? ?? 0;

        final rows = <(String, String)>[
          if (n('health_sleep_avg') > 0)
            (
              l10n.weeklyMetricSleep,
              l10n.weeklyValueHours(n('health_sleep_avg').toStringAsFixed(1)),
            ),
          if (n('health_water_sum') > 0)
            (
              l10n.weeklyMetricWater,
              l10n.weeklyValueLiters(
                (n('health_water_sum') / 1000).toStringAsFixed(1),
              ),
            ),
          if (n('study_minutes_sum') > 0)
            (
              l10n.weeklyMetricFocus,
              l10n.unitHoursMinutesShort(
                '${n('study_minutes_sum') ~/ 60}',
                '${n('study_minutes_sum').toInt() % 60}',
              ),
            ),
          if (n('routines_completed') > 0)
            (
              l10n.weeklyMetricRoutines,
              l10n.weeklyValuePercent(
                (n('routines_completion_rate') * 100).round(),
              ),
            ),
          if (n('habits_completed') > 0)
            (
              l10n.weeklyMetricHabits,
              l10n.weeklyValueCompletions(n('habits_completed').toInt()),
            ),
        ];
        if (rows.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                l10n.monthlySummarySection,
                style: LifeType.sectionLabel(context),
              ),
            ),
            const SizedBox(height: 6),
            for (final r in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(r.$1, style: LifeType.body(context)),
                    Text(
                      r.$2,
                      style: LifeType.numCaption(
                        context,
                      ).copyWith(color: LifePalette.of(context).inkPrimary),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
          ],
        );
      },
    );
  }
}
