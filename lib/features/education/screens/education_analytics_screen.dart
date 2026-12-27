// LIFE-UI-06 — E8 Eğitim analizi (Gümüş Erik). PremiumFeatureGate rotada kalır.
// Okuduğu veri: educationRangeStatsProvider ve ondan türeyen gün ortalaması
// (Drift study_daily_logs). Çalışma kaydı sohbetten yazılabildiği için
// bağlantı "Sohbette çalışma kaydı ekle" der. İçgörü yalnız hesaplanmış
// veriden türer; veri yoksa gizlenir.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';

import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/routines/domain/routine_frequency_label.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_egitim.dart';
import 'package:lifeos/shared/design/life_strings_egitim_a.dart';
import 'package:lifeos/shared/design/life_strings_egitim_b.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Haftanın günü (Pzt=0 … Paz=6) → son 30 gündeki günlük ortalama dakika.
/// educationRangeStatsProvider'ı izler: sohbet çalışma kaydı yazınca o
/// yenilenince bu da yenilenir.
final educationWeekdayAverageProvider = FutureProvider<List<double>>((
  ref,
) async {
  ref.watch(appDayProvider);
  await ref.watch(educationRangeStatsProvider.future);
  final now = DateTime.now();
  final start = DateTime(
    now.year,
    now.month,
    now.day - (kEducationStatsWindowDays - 1),
  );
  final byDay = await ref
      .watch(studyLogServiceProvider)
      .minutesByDay(start, now);
  final sums = List<double>.filled(7, 0);
  final counts = List<int>.filled(7, 0);
  for (var i = 0; i < kEducationStatsWindowDays; i++) {
    final d = DateTime(start.year, start.month, start.day + i);
    final w = d.weekday - 1;
    counts[w]++;
    sums[w] += (byDay[StudyLogService.dayKey(d)] ?? 0).toDouble();
  }
  return [for (var w = 0; w < 7; w++) counts[w] == 0 ? 0 : sums[w] / counts[w]];
});

class EducationAnalyticsScreen extends ConsumerWidget {
  const EducationAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    final async = ref.watch(educationRangeStatsProvider);
    final showStreak =
        ref.watch(streakPreferencesProvider).value?.enabled ?? false;
    return LifeScreenScaffold(
      title: s.eduAnalyticsTitle,
      showBack: true,
      trailing: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Text(
          LifeType.upperOf(context, s.eduPremiumTag),
          style: LifeType.label(context).copyWith(color: p.accentText),
        ),
      ),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Text(s.eduLoadError, style: LifeType.body(context)),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: LifeChip(
                label: s.eduRetry,
                onTap: () => ref.invalidate(educationRangeStatsProvider),
              ),
            ),
          ],
        ),
        data: (stats) {
          if (stats.isEmpty) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                LifeCard(
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      s.eduAnalyticsEmpty,
                      style: LifeType.body(context),
                    ),
                  ),
                ),
                const SizedBox(height: LifeTokens.space4),
                LifeChatLink(label: s.studyChatAdd),
              ],
            );
          }
          final subjectTotal = stats.byCourse.fold<int>(
            0,
            (a, e) => a + e.minutes,
          );
          final weekday = ref.watch(educationWeekdayAverageProvider).value;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              LifeHeroCard(
                label: s.eduAnalyticsHeroLabel,
                value: s.eduDuration(stats.totalMinutes),
                stats: [
                  // D5 (LIFE-130): seri yalnız tercih açıkken görünür.
                  if (showStreak)
                    LifeHeroStat(
                      s.eduAnalyticsStreak,
                      s.eduDays(stats.streakDays),
                    ),
                  LifeHeroStat(
                    s.eduAnalyticsActiveDays,
                    s.eduDays(stats.activeDays),
                  ),
                ],
              ),
              if (weekday != null) ..._weekdaySection(context, s, weekday),
              if (stats.byCourse.isNotEmpty) ...[
                const SizedBox(height: LifeTokens.space4),
                _label(context, s.eduAnalyticsSubjects),
                LifeCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      for (var i = 0; i < stats.byCourse.length; i++)
                        _SubjectRow(
                          s: s,
                          name: s.eduSessionName(stats.byCourse[i].name),
                          minutes: stats.byCourse[i].minutes,
                          share: subjectTotal <= 0
                              ? 0
                              : stats.byCourse[i].minutes / subjectTotal,
                          divider: i < stats.byCourse.length - 1,
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: LifeTokens.space4),
              LifeChatLink(label: s.studyChatAdd),
            ],
          );
        },
      ),
    );
  }

  Widget _label(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Semantics(
      header: true,
      child: Text(
        LifeType.upperOf(context, text),
        style: LifeType.label(context),
      ),
    ),
  );

  List<Widget> _weekdaySection(
    BuildContext context,
    LifeStrings s,
    List<double> avg,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final labels = WeekdayLabels.all(l10n);
    final values = [for (final v in avg) v.isFinite && v > 0 ? v : 0.0];
    final best = values.indexOf(values.reduce((a, b) => a > b ? a : b));
    final hasBest = values[best] > 0;
    final detail = [
      for (var i = 0; i < 7; i++) '${labels[i]} ${values[i].round()}',
    ].join(', ');
    final locale = Localizations.localeOf(context).toString();
    final dayName = DateFormat.EEEE(
      locale,
    ).format(DateTime(2024, 1, 1 + best)); // 2024-01-01 Pazartesi
    return [
      const SizedBox(height: LifeTokens.space4),
      _label(context, s.eduAnalyticsByWeekday),
      LifeCard(
        child: LifeColumnChart(
          values: values,
          labels: labels,
          highlight: hasBest ? best : null,
          semanticLabel: s.eduAnalyticsChartSummary(detail),
        ),
      ),
      if (hasBest) ...[
        const SizedBox(height: LifeTokens.space3),
        LifeInsightCard(
          tag: s.insightTag,
          text: s.eduAnalyticsBestDay(dayName, values[best].round()),
        ),
      ],
    ];
  }
}

class _SubjectRow extends StatelessWidget {
  final LifeStrings s;
  final String name;
  final int minutes;
  final double share;
  final bool divider;
  const _SubjectRow({
    required this.s,
    required this.name,
    required this.minutes,
    required this.share,
    required this.divider,
  });

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final safe = share.isFinite ? share.clamp(0.0, 1.0) : 0.0;
    return Container(
      constraints: const BoxConstraints(minHeight: LifeRow.minHeight),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: LifeType.body(context)),
          const SizedBox(height: 8),
          LifeBar(value: safe, semanticLabel: eduPercent(safe)),
          const SizedBox(height: 6),
          Text(
            '${s.eduDuration(minutes)} · ${eduPercent(safe)}',
            style: LifeType.numCaption(context),
          ),
        ],
      ),
    );
  }
}
