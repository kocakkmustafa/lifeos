import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';

import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/education/widgets/course_row.dart';

import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/hub_sheet.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// `/education` — Claude Design V2 (REFACTORED).
///
/// Pill nav sayfa değiştirmez — alt liste değişir. Kurslar/Kitaplar
/// içeride listelenir, Pomodoro/Plan/Değerlendirme için de detay
/// liste gösterilir. Tüm şablon + araç hub'ları tek "+ Görev / Şablon"
/// bottom sheet'in arkasında.
class EducationScreen extends ConsumerStatefulWidget {
  const EducationScreen({super.key});

  @override
  ConsumerState<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends ConsumerState<EducationScreen> {
  int _pill = 0;

  /// Display-only nav labels; selection is index-driven (`_pill`), so these
  /// are localized at build time without affecting any state comparison.
  List<String> _pillLabels(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return [
      l10n.educationPillToday,
      l10n.educationPillCourses,
      l10n.educationPillBooks,
      l10n.educationPillPomodoro,
      l10n.educationPillPlan,
      l10n.educationPillReview,
    ];
  }

  /// v2 L12.2 — hafta şeridi GERÇEK çalışma loglarından gelir.
  ///
  /// Eskiden yedi gün de sabit '—' idi ve hero "BU HAFTA 0 sa 0 dk" yazıyordu.
  /// Bu bir boş durum DEĞİL, YANLIŞ SAYIYDI: kullanıcı Pomodoro'yla saatlerce
  /// çalışıp kurs eklemiş olsa bile hub'da sıfır görüyordu (kardeş ekranlar
  /// `/education/history` ve `/analytics` doğru veriyi gösteriyordu).
  List<(String, String, bool)> _weekDays(
    BuildContext context,
    Map<String, int> byDay,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final labels = [
      l10n.monthlyWeekdayMon,
      l10n.monthlyWeekdayTue,
      l10n.monthlyWeekdayWed,
      l10n.monthlyWeekdayThu,
      l10n.monthlyWeekdayFri,
      l10n.monthlyWeekdaySat,
      l10n.monthlyWeekdaySun,
    ];
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    return [
      for (var i = 0; i < 7; i++)
        () {
          final day = DateTime(monday.year, monday.month, monday.day + i);
          final mins = byDay[StudyLogService.dayKey(day)] ?? 0;
          return (labels[i], mins > 0 ? '$mins' : '—', mins > 0);
        }(),
    ];
  }

  /// Bu haftanın (Pzt–Paz) gerçek toplam çalışma dakikası.
  int _weekMinutes(Map<String, int> byDay) {
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    var total = 0;
    for (var i = 0; i < 7; i++) {
      final day = DateTime(monday.year, monday.month, monday.day + i);
      total += byDay[StudyLogService.dayKey(day)] ?? 0;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.educationAreaTitle,
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _hero(context),
          const SizedBox(height: LifeTokens.space5),
          AiCard(
            roleTag: AppLocalizations.of(context)!.educationMentorRoleTag,
            body: AppLocalizations.of(context)!.educationMentorEmpty,
          ),
          const SizedBox(height: LifeTokens.space4),
          PillNav(
            items: _pillLabels(context),
            selectedIndex: _pill,
            onChanged: (i) => setState(() => _pill = i),
          ),
          const SizedBox(height: LifeTokens.space4),
          ..._pillContent(context),
          const SizedBox(height: LifeTokens.space4),
          Align(
            alignment: Alignment.centerLeft,
            child: ChipAtom(
              label: AppLocalizations.of(context)!.educationAddTaskTemplateChip,
              accent: true,
              leading: Icons.add,
              onTap: () => _openHubSheet(context),
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════
  // Pill-driven içerik
  // ════════════════════════════════════════════════════════════════════

  List<Widget> _pillContent(BuildContext context) {
    switch (_pill) {
      case 1:
        return _coursesList();
      case 2:
        return _booksList();
      case 3:
        return _pomodoroList();
      case 4:
        return _planList();
      case 5:
        return _reviewList();
      case 0:
      default:
        return _todayTimeline();
    }
  }

  /// Boş-durum yardımcısı — gerçek veri gelene kadar dürüst boş (mock yok).
  List<Widget> _emptyPill(String message, IconData icon) {
    return [
      EmptyState(
        message: message,
        icon: icon,
        cta: AppLocalizations.of(context)!.educationEmptyAddCta,
        onCta: () => _openHubSheet(context),
      ),
    ];
  }

  /// 0 — Bugün: günlük çalışma akışı.
  List<Widget> _todayTimeline() {
    final l10n = AppLocalizations.of(context)!;
    final logs = ref.watch(todayStudyLogsProvider);
    final courses = ref.watch(coursesListProvider);
    return _dataPill(
      logs,
      retry: () => ref.invalidate(todayStudyLogsProvider),
      data: (rows) {
        if (rows.isEmpty) {
          return _emptyPill(l10n.educationEmptyToday, Icons.today_outlined);
        }
        return _dataPill(
          courses,
          retry: () => ref.invalidate(coursesListProvider),
          data: (items) {
            final names = {for (final c in items) c.id: c.name};
            return [
              Text(
                l10n.homeMetricMinutesToday(
                  rows.fold<int>(0, (sum, row) => sum + row.minutesStudied),
                ),
                style: LifeType.sectionLabel(context),
              ),
              for (final row in rows)
                _studyRow(
                  names[row.courseId] ?? row.courseId,
                  _studyDuration(row.minutesStudied),
                  key: ValueKey('education-study-${row.id}'),
                ),
            ];
          },
        );
      },
    );
  }

  /// 1 — Kurslar: the canonical unfiltered list includes books.
  List<Widget> _coursesList() => _courseList();

  /// 2 — Kitaplar: a filtered view of the same persisted courses.
  List<Widget> _booksList() => _courseList(typeFilter: 'book');

  List<Widget> _courseList({String? typeFilter}) {
    final l10n = AppLocalizations.of(context)!;
    return ref
        .watch(coursesListProvider)
        .when(
          loading: () => [
            Center(
              child: CircularProgressIndicator(
                color: LifePalette.of(context).accent,
              ),
            ),
          ],
          error: (_, _) => [
            EmptyState(
              message: l10n.genericError,
              icon: Icons.error_outline,
              cta: l10n.retry,
              onCta: () => ref.invalidate(coursesListProvider),
            ),
          ],
          data: (courses) {
            final visible = typeFilter == null
                ? courses
                : courses.where((course) => course.type == typeFilter).toList();
            if (visible.isEmpty) {
              return _emptyPill(
                typeFilter == 'book'
                    ? l10n.educationEmptyBooks
                    : l10n.educationEmptyCourses,
                typeFilter == 'book'
                    ? Icons.menu_book_outlined
                    : Icons.school_outlined,
              );
            }
            return [
              for (var i = 0; i < visible.length; i++)
                CourseRow(
                  key: ValueKey(visible[i].id),
                  course: visible[i],
                  typeFilter: typeFilter,
                  showTopBorder: i > 0,
                ),
            ];
          },
        );
  }

  /// 3 — Pomodoro: bugünkü ve haftalık seans özeti.
  List<Widget> _pomodoroList() {
    final l10n = AppLocalizations.of(context)!;
    return [
      _studyRoute(
        l10n.educationPomodoroFocusLabel,
        '/education/pomodoro',
        Icons.timer_outlined,
      ),
      const SizedBox(height: LifeTokens.space4),
      Text(
        l10n.educationHistoryStudyHistory,
        style: LifeType.sectionLabel(context),
      ),
      ..._dataPill(
        ref.watch(studyHeatmapProvider),
        retry: () => ref.invalidate(studyHeatmapProvider),
        data: (days) => [
          _studyRow(
            l10n.educationHistoryThisWeek,
            _studyDuration(_weekMinutes(days)),
          ),
        ],
      ),
      const SizedBox(height: LifeTokens.space4),
      _studyRoute(
        l10n.educationHubHistoryTitle,
        '/education/history',
        Icons.history,
      ),
    ];
  }

  /// 4 — Plan: haftalık ders planı.
  List<Widget> _planList() {
    final l10n = AppLocalizations.of(context)!;
    final plan = ref.watch(weeklyStudyPlanProvider);
    final courses = ref.watch(coursesListProvider);
    return [
      ..._dataPill(
        plan,
        retry: () => ref.invalidate(weeklyStudyPlanProvider),
        data: (saved) {
          final entries = saved.entries.where((e) => e.value > 0).toList();
          if (entries.isEmpty) {
            return _emptyPill(l10n.educationEmptyPlan, Icons.event_note);
          }
          return _dataPill(
            courses,
            retry: () => ref.invalidate(coursesListProvider),
            data: (items) {
              final names = {for (final c in items) c.id: c.name};
              return [
                Text(
                  l10n.educationWeeklyPlanGoalLabel,
                  style: LifeType.sectionLabel(context),
                ),
                for (final entry in entries)
                  _studyRow(
                    names[entry.key] ?? entry.key,
                    _studyDuration(entry.value),
                    key: ValueKey('education-plan-${entry.key}'),
                  ),
              ];
            },
          );
        },
      ),
      const SizedBox(height: LifeTokens.space4),
      _studyRoute(
        l10n.educationHubWeeklyPlanningTitle,
        '/education/weekly-plan',
        Icons.event_note,
      ),
    ];
  }

  /// 5 — Değerlendirme: bu hafta ROI ve flow durumu.
  List<Widget> _reviewList() {
    final l10n = AppLocalizations.of(context)!;
    return [
      ..._dataPill(
        ref.watch(weeklyReviewStatsProvider),
        retry: _retryStudyReview,
        data: (stats) => [
          Text(
            l10n.educationWeeklyReviewThisWeek,
            style: LifeType.sectionLabel(context),
          ),
          Text(
            l10n.educationWeeklyReviewStudyTotal(
              _studyDuration(stats.totalMinutes),
            ),
            style: LifeType.body(context),
          ),
          const SizedBox(height: 6),
          Text(
            stats.completion == null
                ? l10n.educationEmptyPlan
                : l10n.educationWeeklyReviewGoalsCompleted(
                    (stats.completion! * 100).toInt(),
                  ),
            style: LifeType.caption(context),
          ),
          for (final subject in stats.subjects)
            _studyRow(
              subject.name,
              subject.ratio == null
                  ? _studyDuration(subject.actualMinutes)
                  : l10n.unitMinutesRange(
                      '${subject.actualMinutes}',
                      '${subject.plannedMinutes}',
                    ),
            ),
        ],
      ),
      const SizedBox(height: LifeTokens.space4),
      _studyRoute(
        l10n.educationHubWeeklyReviewTitle,
        '/education/weekly-review',
        Icons.fact_check_outlined,
      ),
    ];
  }

  void _retryStudyReview() {
    final planFailed = ref.read(weeklyStudyPlanProvider).hasError;
    final coursesFailed = ref.read(coursesListProvider).hasError;
    if (planFailed) ref.invalidate(weeklyStudyPlanProvider);
    if (coursesFailed) ref.invalidate(coursesListProvider);
    ref.invalidate(weeklyReviewStatsProvider);
  }

  List<Widget> _dataPill<T>(
    AsyncValue<T> value, {
    required VoidCallback retry,
    required List<Widget> Function(T) data,
  }) => value.when(
    skipLoadingOnRefresh: false,
    loading: () => [
      Center(
        child: CircularProgressIndicator(color: LifePalette.of(context).accent),
      ),
    ],
    error: (_, _) => [
      EmptyState(
        message: AppLocalizations.of(context)!.genericError,
        icon: Icons.error_outline,
        cta: AppLocalizations.of(context)!.retry,
        onCta: retry,
      ),
    ],
    data: data,
  );

  String _studyDuration(int minutes) {
    final l10n = AppLocalizations.of(context)!;
    return minutes >= 60
        ? l10n.educationPomodoroDurationHoursMinutes(
            minutes ~/ 60,
            minutes % 60,
          )
        : l10n.educationPomodoroDurationMinutes(minutes);
  }

  Widget _studyRow(String label, String value, {Key? key}) => Container(
    key: key,
    padding: const EdgeInsets.symmetric(vertical: 14),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: LifePalette.of(context).line)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: LifeType.body(context).copyWith(fontSize: 14)),
        const SizedBox(height: 4),
        Text(value, style: LifeType.numCaption(context)),
      ],
    ),
  );

  Widget _studyRoute(String label, String route, IconData icon) => Align(
    alignment: Alignment.centerLeft,
    child: ChipAtom(
      label: label,
      leading: icon,
      onTap: () => context.push(route),
    ),
  );

  // ════════════════════════════════════════════════════════════════════
  // Tek buton bottom sheet
  // ════════════════════════════════════════════════════════════════════

  void _openHubSheet(BuildContext context) {
    showHubSheet(
      context,
      title: AppLocalizations.of(context)!.educationHubSheetTitle,
      subtitle: AppLocalizations.of(context)!.educationHubSheetSubtitle,
      children: [
        Text(
          AppLocalizations.of(context)!.educationSectionQuickAdd,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: 8),
        HubSheetRow(
          icon: Icons.task_alt_outlined,
          title: AppLocalizations.of(context)!.educationHubNewTaskTitle,
          subtitle: AppLocalizations.of(context)!.educationHubNewTaskSub,
          route: '/education/courses',
        ),
        HubSheetRow(
          icon: Icons.menu_book_outlined,
          title: AppLocalizations.of(context)!.educationHubNewBookTitle,
          subtitle: AppLocalizations.of(context)!.educationHubNewBookSub,
          route: '/education/books',
        ),

        const SizedBox(height: LifeTokens.space5),
        Text(
          AppLocalizations.of(context)!.educationSectionStudyTemplates,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: 8),
        HubSheetRow(
          icon: Icons.timer,
          title: AppLocalizations.of(
            context,
          )!.educationHubPomodoroVariantsTitle,
          subtitle: AppLocalizations.of(
            context,
          )!.educationHubPomodoroVariantsSub,
          route: '/templates/library/pomodoro',
        ),
        HubSheetRow(
          icon: Icons.psychology_alt,
          title: AppLocalizations.of(context)!.educationHubStudyTechniquesTitle,
          subtitle: AppLocalizations.of(
            context,
          )!.educationHubStudyTechniquesSub,
          route: '/templates/library/study',
        ),

        const SizedBox(height: LifeTokens.space5),
        Text(
          AppLocalizations.of(context)!.educationSectionAdvancedTools,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: 8),
        HubSheetRow(
          icon: Icons.event_note,
          title: AppLocalizations.of(context)!.educationHubWeeklyPlanningTitle,
          subtitle: AppLocalizations.of(context)!.educationHubWeeklyPlanningSub,
          route: '/education/weekly-plan',
        ),
        HubSheetRow(
          icon: Icons.fact_check_outlined,
          title: AppLocalizations.of(context)!.educationHubWeeklyReviewTitle,
          subtitle: AppLocalizations.of(context)!.educationHubWeeklyReviewSub,
          route: '/education/weekly-review',
        ),
        HubSheetRow(
          icon: Icons.repeat,
          title: AppLocalizations.of(
            context,
          )!.educationHubRoutineTemplatesTitle,
          subtitle: AppLocalizations.of(
            context,
          )!.educationHubRoutineTemplatesSub,
          route: '/education/routines',
        ),
        HubSheetRow(
          icon: Icons.insights_outlined,
          title: AppLocalizations.of(context)!.educationAnalyticsAppBar,
          subtitle: AppLocalizations.of(context)!.educationAnalyticsSubtitle,
          route: '/education/analytics',
        ),
        HubSheetRow(
          icon: Icons.history,
          title: AppLocalizations.of(context)!.educationHubHistoryTitle,
          subtitle: AppLocalizations.of(context)!.educationHubHistorySub,
          route: '/education/history',
          isLast: true,
        ),
      ],
    );
  }

  Widget _hero(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ref
        .watch(studyHeatmapProvider)
        .when(
          skipLoadingOnRefresh: false,
          loading: () => Center(
            child: CircularProgressIndicator(
              color: LifePalette.of(context).accent,
            ),
          ),
          error: (_, _) => EmptyState(
            message: l10n.genericError,
            icon: Icons.error_outline,
            cta: l10n.retry,
            onCta: () => ref.invalidate(studyHeatmapProvider),
          ),
          data: (byDay) => _heroData(context, byDay),
        );
  }

  Widget _heroData(BuildContext context, Map<String, int> byDay) {
    final weekDays = _weekDays(context, byDay);
    final weekMinutes = _weekMinutes(byDay);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.educationHeroThisWeek,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: 4),
        _studyTotal(context, weekMinutes),
        const SizedBox(height: 6),
        Text(
          AppLocalizations.of(context)!.educationHeroEmptyHint,
          style: LifeType.caption(context).copyWith(fontSize: 13),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            for (var i = 0; i < weekDays.length; i++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: i == weekDays.length - 1 ? 0 : 6,
                  ),
                  child: _DayPill(
                    day: weekDays[i].$1,
                    value: weekDays[i].$2,
                    active: weekDays[i].$3,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _studyTotal(BuildContext context, int weekMinutes) {
    final l10n = AppLocalizations.of(context)!;
    final total = l10n.unitHoursMinutesShort(
      '${weekMinutes ~/ 60}',
      '${weekMinutes % 60}',
    );
    final label = l10n.educationHeroStudyLabel;
    final totalStyle = LifeType.hero(context).copyWith(fontSize: 32);
    final labelStyle = LifeType.aiVoice(
      context,
    ).copyWith(fontSize: 18, color: LifePalette.of(context).inkTertiary);

    return LayoutBuilder(
      builder: (context, constraints) {
        double textWidth(String value, TextStyle style) {
          final painter = TextPainter(
            text: TextSpan(text: value, style: style),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            locale: Localizations.maybeLocaleOf(context),
            maxLines: 1,
          )..layout();
          final width = painter.width;
          painter.dispose();
          return width;
        }

        final totalText = Text(total, style: totalStyle);
        final labelText = Text(label, style: labelStyle);
        final fits =
            textWidth(total, totalStyle) + 10 + textWidth(label, labelStyle) <=
            constraints.maxWidth;
        if (fits) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [totalText, const SizedBox(width: 10), labelText],
          );
        }
        return Wrap(
          spacing: 10,
          runSpacing: 4,
          children: [totalText, labelText],
        );
      },
    );
  }
}

class _DayPill extends StatelessWidget {
  final String day;
  final String value;
  final bool active;
  const _DayPill({
    required this.day,
    required this.value,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: active
            ? LifePalette.of(context).inkPrimary
            : LifePalette.of(context).bgPrimary,
        border: Border.all(
          color: active
              ? LifePalette.of(context).inkPrimary
              : LifePalette.of(context).line,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            day,
            style: LifeType.numCaption(context).copyWith(
              fontSize: 11,
              color: active
                  ? LifePalette.of(context).bgPrimary
                  : LifePalette.of(context).inkSecondary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: LifeType.numCaption(context).copyWith(
              fontSize: 11,
              color: active
                  ? LifePalette.of(context).bgPrimary
                  : LifePalette.of(context).inkTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
