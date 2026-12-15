import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/features/monthly/monthly_summary_providers.dart';
import 'package:lifeos/features/monthly/presentation/monthly_provider.dart';
import 'package:lifeos/core/utils/icon_resolver.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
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

    final ls = LifeStrings.of(context);
    final title = l10n.monthlyTitle(
      state.year,
      state.month.toString().padLeft(2, '0'),
    );
    return LifeScreenScaffold(
      title: title,
      showBack: true,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: l10n.monthlyPrevTooltip,
            onPressed: () => ref.read(monthCursorProvider.notifier).prev(),
            constraints: const BoxConstraints(
              minWidth: kLifeTouchTarget,
              minHeight: kLifeTouchTarget,
            ),
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            tooltip: l10n.monthlyNextTooltip,
            onPressed: () => ref.read(monthCursorProvider.notifier).next(),
            constraints: const BoxConstraints(
              minWidth: kLifeTouchTarget,
              minHeight: kLifeTouchTarget,
            ),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _totalsCard(
            context,
            l10n,
            state,
            // D5 (LIFE-130): en iyi seri yalnız tercih açıkken görünür.
            showStreak:
                ref.watch(streakPreferencesProvider).value?.enabled ?? false,
          ),
          const SizedBox(height: 14),
          // v2 L-070: özet motorunun aylık kolu buraya bağlandı.
          _MonthlyEngineSummary(
            month: '${state.year}-${state.month.toString().padLeft(2, '0')}',
          ),
          _weekHeader(context, l10n),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: .8,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
            ),
            itemCount: rows * 7,
            itemBuilder: (context, index) {
              final dayIndex = index - startOffset;
              if (dayIndex < 0 || dayIndex >= state.days.length) {
                return const SizedBox.shrink();
              }
              return _dayCell(context, state.days[dayIndex], state);
            },
          ),
          const SizedBox(height: 14),
          // Gün düzeltme artık sohbette (eski gün-düzenleme formu kalktı).
          LifeChatLink(label: ls.chatFix),
        ],
      ),
    );
  }

  Widget _totalsCard(
    BuildContext context,
    AppLocalizations l10n,
    MonthState state, {
    required bool showStreak,
  }) {
    return LifeCard(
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
                      style: LifeType.body(
                        context,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (showStreak)
                    Text(
                      l10n.monthlyBestStreak(c.bestStreak),
                      style: LifeType.numInline(context),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _weekHeader(BuildContext context, AppLocalizations l10n) {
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
                child: Text(l, style: LifeType.numCaption(context)),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _dayCell(BuildContext context, MonthDay day, MonthState state) {
    final l10n = AppLocalizations.of(context)!;
    final dayNum = day.date.day;
    final completedCount = day.completedByCategoryId.values
        .where((v) => v)
        .length;
    final total = day.completedByCategoryId.length;

    final p = LifePalette.of(context);
    return Semantics(
      label: '$dayNum, ${l10n.monthlyDayDone(completedCount, total)}',
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: day.hasData
              ? p.accent.withValues(alpha: .10 + .14 * day.score.clamp(0, 3))
              : p.glassCard,
          border: Border.all(color: p.line),
        ),
        padding: const EdgeInsets.all(4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$dayNum',
              style: LifeType.numCaption(
                context,
              ).copyWith(fontWeight: FontWeight.w700, color: p.inkPrimary),
            ),
            const Spacer(),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '$completedCount/$total',
                style: LifeType.numCaption(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _parseColor(String hex) {
    final normalized = hex.replaceAll('#', '');
    final value = int.parse('FF$normalized', radix: 16);
    return Color(value);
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

        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: LifeCard(
            title: l10n.monthlySummarySection,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++)
                  LifeRow(
                    title: rows[i].$1,
                    value: rows[i].$2,
                    divider: i < rows.length - 1,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
