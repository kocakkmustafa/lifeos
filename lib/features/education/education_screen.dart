import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      BuildContext context, Map<String, int> byDay) {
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
  List<Widget> _todayTimeline() => _emptyPill(
        AppLocalizations.of(context)!.educationEmptyToday,
        Icons.today_outlined,
      );

  /// 1 — Kurslar: aktif kurslar + ilerleme.
  List<Widget> _coursesList() => _emptyPill(
        AppLocalizations.of(context)!.educationEmptyCourses,
        Icons.school_outlined,
      );

  /// 2 — Kitaplar: aktif okuma listesi.
  List<Widget> _booksList() => _emptyPill(
        AppLocalizations.of(context)!.educationEmptyBooks,
        Icons.menu_book_outlined,
      );

  /// 3 — Pomodoro: bugünkü ve haftalık seans özeti.
  List<Widget> _pomodoroList() => _emptyPill(
        AppLocalizations.of(context)!.educationEmptyPomodoro,
        Icons.timer_outlined,
      );

  /// 4 — Plan: haftalık ders planı.
  List<Widget> _planList() => _emptyPill(
        AppLocalizations.of(context)!.educationEmptyPlan,
        Icons.event_note_outlined,
      );

  /// 5 — Değerlendirme: bu hafta ROI ve flow durumu.
  List<Widget> _reviewList() => _emptyPill(
        AppLocalizations.of(context)!.educationEmptyReview,
        Icons.fact_check_outlined,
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
        Text(AppLocalizations.of(context)!.educationSectionQuickAdd,
            style: LifeType.sectionLabel(context)),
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
        Text(AppLocalizations.of(context)!.educationSectionStudyTemplates,
            style: LifeType.sectionLabel(context)),
        const SizedBox(height: 8),
        HubSheetRow(
          icon: Icons.timer,
          title:
              AppLocalizations.of(context)!.educationHubPomodoroVariantsTitle,
          subtitle:
              AppLocalizations.of(context)!.educationHubPomodoroVariantsSub,
          route: '/templates/library/pomodoro',
        ),
        HubSheetRow(
          icon: Icons.psychology_alt,
          title: AppLocalizations.of(context)!
              .educationHubStudyTechniquesTitle,
          subtitle:
              AppLocalizations.of(context)!.educationHubStudyTechniquesSub,
          route: '/templates/library/study',
        ),

        const SizedBox(height: LifeTokens.space5),
        Text(AppLocalizations.of(context)!.educationSectionAdvancedTools,
            style: LifeType.sectionLabel(context)),
        const SizedBox(height: 8),
        HubSheetRow(
          icon: Icons.event_note,
          title: AppLocalizations.of(context)!.educationHubWeeklyPlanningTitle,
          subtitle:
              AppLocalizations.of(context)!.educationHubWeeklyPlanningSub,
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
          title: AppLocalizations.of(context)!
              .educationHubRoutineTemplatesTitle,
          subtitle: AppLocalizations.of(context)!
              .educationHubRoutineTemplatesSub,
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
    // Gerçek veri: Pomodoro'nun ve AI kaydının yazdığı StudyDailyLogs.
    final byDay = ref.watch(studyHeatmapProvider).value ?? const <String, int>{};
    final weekDays = _weekDays(context, byDay);
    final weekMinutes = _weekMinutes(byDay);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppLocalizations.of(context)!.educationHeroThisWeek, style: LifeType.sectionLabel(context)),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
                AppLocalizations.of(context)!.unitHoursMinutesShort(
                    '${weekMinutes ~/ 60}', '${weekMinutes % 60}'),
                style: LifeType.hero(context).copyWith(fontSize: 32)),
            const SizedBox(width: 10),
            Text(
              AppLocalizations.of(context)!.educationHeroStudyLabel,
              style: LifeType.aiVoice(context).copyWith(
                  fontSize: 18, color: LifeTokens.inkTertiary),
            ),
          ],
        ),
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
}

class _DayPill extends StatelessWidget {
  final String day;
  final String value;
  final bool active;
  const _DayPill(
      {required this.day, required this.value, required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: active ? LifeTokens.inkPrimary : LifeTokens.bgPrimary,
        border: Border.all(
          color: active ? LifeTokens.inkPrimary : LifeTokens.line,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            day,
            style: LifeType.numCaption(context).copyWith(
              fontSize: 11,
              color: active ? LifeTokens.bgPrimary : LifeTokens.inkSecondary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: LifeType.numCaption(context).copyWith(
              fontSize: 11,
              color: active ? LifeTokens.bgPrimary : LifeTokens.inkTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
