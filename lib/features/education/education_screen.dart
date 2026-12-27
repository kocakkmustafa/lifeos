import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/education/widgets/study_record_open.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_egitim.dart';
import 'package:lifeos/shared/design/life_strings_egitim_a.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/education` — Gümüş Erik Eğitim ve İş ana ekranı (tuval Egitim1).
///
/// Ekran gösterir, sohbet yazar: ders/görev/kurs ekleme formu yok. Bu ekran
/// Drift `study_daily_logs` + `courses` tablolarını okur (studyHeatmapProvider,
/// todayStudyLogsProvider, coursesListProvider); sohbetin `education_log`
/// türü aynı tabloya yazdığı için "Sohbette çalışma kaydı ekle" dürüsttür.
class EducationScreen extends ConsumerWidget {
  const EducationScreen({super.key});

  static const EdgeInsets _padding = EdgeInsets.fromLTRB(20, 16, 20, 32);

  /// Son 7 gün (bugünle biter), eskiden yeniye.
  static List<DateTime> _last7(DateTime now) => [
    for (var i = 6; i >= 0; i--) DateTime(now.year, now.month, now.day - i),
  ];

  /// Bu haftanın (Pzt–Paz) gerçek toplam çalışma dakikası.
  static int _weekMinutes(Map<String, int> byDay, DateTime now) {
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    var total = 0;
    for (var i = 0; i < 7; i++) {
      final day = DateTime(monday.year, monday.month, monday.day + i);
      final m = byDay[StudyLogService.dayKey(day)] ?? 0;
      if (m > 0) total += m;
    }
    return total;
  }

  static String _weekdayLabel(AppLocalizations l10n, int weekday) =>
      switch (weekday) {
        DateTime.monday => l10n.monthlyWeekdayMon,
        DateTime.tuesday => l10n.monthlyWeekdayTue,
        DateTime.wednesday => l10n.monthlyWeekdayWed,
        DateTime.thursday => l10n.monthlyWeekdayThu,
        DateTime.friday => l10n.monthlyWeekdayFri,
        DateTime.saturday => l10n.monthlyWeekdaySat,
        _ => l10n.monthlyWeekdaySun,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    return LifeScreenScaffold(
      title: s.eduTitle,
      child: ListView(
        padding: _padding,
        children: [
          _Hero(),
          const SizedBox(height: LifeTokens.space4),
          _TodayCard(),
          const SizedBox(height: LifeTokens.space4),
          LifeChatLink(label: s.studyChatAdd),
          const SizedBox(height: LifeTokens.space4),
          const _ToolLinks(),
        ],
      ),
    );
  }
}

/// Sağ değer: büyük yazıda sarılır (LifeRow'un `value`'su esnek değildir).
Widget _eduValue(BuildContext context, String value) => Flexible(
  child: Text(
    value,
    textAlign: TextAlign.end,
    style: LifeType.numInline(context).copyWith(fontWeight: FontWeight.w600),
  ),
);

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    return LifeCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text, style: LifeType.caption(context)),
            if (onRetry != null) ...[
              const SizedBox(height: 8),
              LifeChip(label: s.eduRetry, onTap: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}

class _Hero extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(studyHeatmapProvider);
    return async.when(
      skipLoadingOnRefresh: false,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => _Message(
        text: s.eduLoadError,
        onRetry: () => ref.invalidate(studyHeatmapProvider),
      ),
      data: (byDay) {
        final now = DateTime.now();
        final week = EducationScreen._weekMinutes(byDay, now);
        final days = EducationScreen._last7(now);
        final values = [
          for (final d in days)
            (byDay[StudyLogService.dayKey(d)] ?? 0).clamp(0, 100000).toDouble(),
        ];
        final labels = [
          for (final d in days) EducationScreen._weekdayLabel(l10n, d.weekday),
        ];
        final anyStudy = values.any((v) => v > 0);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LifeHeroCard(
              label: s.eduWeekLabel,
              value: s.eduDuration(week),
              caption: anyStudy ? null : s.eduWeekHint,
            ),
            if (anyStudy) ...[
              const SizedBox(height: LifeTokens.space3),
              LifeCard(
                child: LifeColumnChart(
                  values: values,
                  labels: labels,
                  semanticLabel:
                      '${s.eduWeekChartLabel}: '
                      '${[for (var i = 0; i < values.length; i++) '${labels[i]} ${s.eduDuration(values[i])}'].join(', ')}',
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _TodayCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final logs = ref.watch(todayStudyLogsProvider);
    final courses = ref.watch(coursesListProvider);
    if (logs.isLoading || courses.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (logs.hasError || courses.hasError) {
      return _Message(
        text: s.eduLoadError,
        onRetry: () {
          ref.invalidate(todayStudyLogsProvider);
          ref.invalidate(coursesListProvider);
        },
      );
    }
    final rows = logs.requireValue;
    if (rows.isEmpty) return _Message(text: s.eduTodayEmpty);
    final names = {for (final c in courses.requireValue) c.id: c.name};
    final total = rows.fold<int>(
      0,
      (sum, r) => r.minutesStudied > 0 ? sum + r.minutesStudied : sum,
    );
    return LifeCard(
      title: s.eduTodayTitle,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++)
            LifeRow(
              key: ValueKey('education-study-${rows[i].id}'),
              title: names[rows[i].courseId] ?? rows[i].courseId,
              trailing: _eduValue(
                context,
                s.eduDuration(rows[i].minutesStudied),
              ),
              divider: i < rows.length - 1,
              onTap: () => openStudyLog(
                context,
                id: rows[i].id,
                minutes: rows[i].minutesStudied,
                course: names[rows[i].courseId],
              ),
            ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              s.eduTodayTotal(s.eduDuration(total)),
              style: LifeType.caption(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolLinks extends StatelessWidget {
  const _ToolLinks();

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final items = <(String, String)>[
      (s.eduNavCourses, '/education/courses'),
      (s.eduNavBooks, '/education/books'),
      (s.eduNavFocus, '/education/pomodoro'),
      (s.eduNavPlan, '/education/weekly-plan'),
      (s.eduNavReview, '/education/weekly-review'),
      (s.eduNavRoutines, '/education/routines'),
      (s.eduNavPrograms, '/programs'),
      (s.eduNavHistory, '/education/history'),
      (s.eduNavAnalytics, '/education/analytics'),
    ];
    return LifeCard(
      title: s.eduMoreTitle,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            LifeRow(
              title: items[i].$1,
              divider: i < items.length - 1,
              onTap: () => context.push(items[i].$2),
            ),
        ],
      ),
    );
  }
}
