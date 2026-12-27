// LIFE-UI-06 — E8 Geçmiş (Gümüş Erik).
// Okuduğu veri: studyHeatmapProvider (Drift study_daily_logs). Çalışma kaydı
// sohbetten yazılabildiği için bağlantı "Sohbette çalışma kaydı ekle" der.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/widgets/study_record_open.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_egitim.dart';
import 'package:lifeos/shared/design/life_strings_egitim_a.dart';
import 'package:lifeos/shared/design/life_strings_egitim_b.dart';
import 'package:lifeos/shared/design/tokens.dart';

class EducationHistoryScreen extends ConsumerWidget {
  const EducationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final async = ref.watch(studyHeatmapProvider);
    return LifeScreenScaffold(
      title: s.eduHistoryTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          async.when(
            skipLoadingOnRefresh: false,
            loading: () => const SizedBox(
              height: 120,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
            error: (_, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.eduLoadError, style: LifeType.body(context)),
                const SizedBox(height: 8),
                LifeChip(
                  label: s.eduRetry,
                  onTap: () => ref.invalidate(studyHeatmapProvider),
                ),
              ],
            ),
            data: (byDay) {
              if (byDay.values.every((m) => m <= 0)) {
                return LifeCard(
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      s.eduHistoryEmpty,
                      style: LifeType.body(context),
                    ),
                  ),
                );
              }
              return _content(context, s, byDay);
            },
          ),
          const SizedBox(height: LifeTokens.space4),
          LifeChatLink(label: s.studyChatAdd),
        ],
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

  Widget _content(BuildContext context, LifeStrings s, Map<String, int> byDay) {
    final locale = Localizations.localeOf(context).toString();
    final today = DateTime.now();
    final days = <DateTime>[
      // DST güvenliği: takvim aritmetiği.
      for (var i = 89; i >= 0; i--)
        DateTime(today.year, today.month, today.day - i),
    ];
    final minutesOf = {
      for (final d in days) d: byDay[StudyLogService.dayKey(d)] ?? 0,
    };
    final maxMinutes = minutesOf.values.fold<int>(0, (m, v) => v > m ? v : m);
    final activeDays = minutesOf.values.where((v) => v > 0).length;
    final topDay = days.firstWhere((d) => minutesOf[d] == maxMinutes);
    final summary = s.eduHistoryHeatSummary(
      activeDays,
      '${DateFormat('d MMM', locale).format(topDay)} · ${s.eduDuration(maxMinutes)}',
    );

    final startOfThisWeek = DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - 1),
    );
    final weekLabels = [
      s.eduHistoryThisWeek,
      s.eduHistoryLastWeek,
      s.eduHistory2Weeks,
      s.eduHistory3Weeks,
    ];
    final weeks = <Widget>[];
    for (var w = 0; w < weekLabels.length; w++) {
      final start = DateTime(
        startOfThisWeek.year,
        startOfThisWeek.month,
        startOfThisWeek.day - 7 * w,
      );
      var total = 0;
      for (var d = 0; d < 7; d++) {
        total +=
            byDay[StudyLogService.dayKey(
              DateTime(start.year, start.month, start.day + d),
            )] ??
            0;
      }
      weeks.add(
        LifeRow(
          title: weekLabels[w],
          subtitle: MediaQuery.textScalerOf(context).scale(15) / 15 > 1.4
              ? s.eduDuration(total)
              : null,
          value: MediaQuery.textScalerOf(context).scale(15) / 15 > 1.4
              ? null
              : s.eduDuration(total),
          divider: w < weekLabels.length - 1,
          onTap: total <= 0
              ? null
              : () => openStudyDays(
                  context,
                  start,
                  DateTime(start.year, start.month, start.day + 6),
                ),
        ),
      );
    }

    final recent = [
      for (final d in days.reversed)
        if ((minutesOf[d] ?? 0) > 0) d,
    ].take(10).toList();
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    String dayName(DateTime d) {
      if (d == DateTime(today.year, today.month, today.day)) {
        return s.eduHistoryToday;
      }
      if (d == yesterday) return s.eduHistoryYesterday;
      return DateFormat('d MMM', locale).format(d);
    }

    final p = LifePalette.of(context);
    final large = MediaQuery.textScalerOf(context).scale(15) / 15 > 1.4;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(context, s.eduHistoryHeatmap),
        LifeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.eduHistoryLast90, style: LifeType.caption(context)),
              const SizedBox(height: 12),
              Semantics(
                container: true,
                image: true,
                label: summary,
                child: ExcludeSemantics(
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final d in days)
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: p.accent.withValues(
                              alpha: (minutesOf[d] ?? 0) <= 0
                                  ? .08
                                  : .25 +
                                        (minutesOf[d]! / maxMinutes).clamp(
                                              0.0,
                                              1.0,
                                            ) *
                                            .75,
                            ),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(summary, style: LifeType.caption(context)),
            ],
          ),
        ),
        const SizedBox(height: LifeTokens.space4),
        _label(context, s.eduHistoryRecentWeeks),
        LifeCard(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: weeks),
        ),
        const SizedBox(height: LifeTokens.space4),
        _label(context, s.eduHistoryRecentDays),
        LifeCard(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              for (var i = 0; i < recent.length; i++)
                LifeRow(
                  title: dayName(recent[i]),
                  subtitle: large
                      ? s.eduDuration(minutesOf[recent[i]] ?? 0)
                      : null,
                  value: large
                      ? null
                      : s.eduDuration(minutesOf[recent[i]] ?? 0),
                  divider: i < recent.length - 1,
                  onTap: () => openStudyDays(context, recent[i], recent[i]),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
