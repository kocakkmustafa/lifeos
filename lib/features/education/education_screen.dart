import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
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

  static const _weekDays = [
    ('Pzt', '—', false),
    ('Sal', '—', false),
    ('Çar', '—', false),
    ('Per', '—', false),
    ('Cum', '—', false),
    ('Cmt', '—', false),
    ('Paz', '—', false),
  ];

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
            roleTag: 'MENTOR',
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
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LifeTokens.bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: LifeTokens.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(AppLocalizations.of(context)!.educationHubSheetTitle,
                    style: LifeType.h2(context).copyWith(fontSize: 18)),
                const SizedBox(height: 4),
                Text(AppLocalizations.of(context)!.educationHubSheetSubtitle,
                    style: LifeType.caption(context)),
                const SizedBox(height: LifeTokens.space4),

                Text(AppLocalizations.of(context)!.educationSectionQuickAdd,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.task_alt_outlined, AppLocalizations.of(context)!.educationHubNewTaskTitle,
                    AppLocalizations.of(context)!.educationHubNewTaskSub, '/education/courses'),
                _sheetRow(ctx, Icons.menu_book_outlined, AppLocalizations.of(context)!.educationHubNewBookTitle,
                    AppLocalizations.of(context)!.educationHubNewBookSub, '/education/books'),

                const SizedBox(height: LifeTokens.space5),
                Text(AppLocalizations.of(context)!.educationSectionStudyTemplates,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.timer, AppLocalizations.of(context)!.educationHubPomodoroVariantsTitle,
                    AppLocalizations.of(context)!.educationHubPomodoroVariantsSub,
                    '/templates/library/pomodoro'),
                _sheetRow(ctx, Icons.psychology_alt, AppLocalizations.of(context)!.educationHubStudyTechniquesTitle,
                    AppLocalizations.of(context)!.educationHubStudyTechniquesSub,
                    '/templates/library/study'),

                const SizedBox(height: LifeTokens.space5),
                Text(AppLocalizations.of(context)!.educationSectionAdvancedTools,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.event_note, AppLocalizations.of(context)!.educationHubWeeklyPlanningTitle,
                    AppLocalizations.of(context)!.educationHubWeeklyPlanningSub, '/education/weekly-plan'),
                _sheetRow(ctx, Icons.fact_check_outlined,
                    AppLocalizations.of(context)!.educationHubWeeklyReviewTitle,
                    AppLocalizations.of(context)!.educationHubWeeklyReviewSub,
                    '/education/weekly-review'),
                _sheetRow(ctx, Icons.repeat, AppLocalizations.of(context)!.educationHubRoutineTemplatesTitle,
                    AppLocalizations.of(context)!.educationHubRoutineTemplatesSub, '/education/routines'),
                _sheetRow(ctx, Icons.insights_outlined,
                    AppLocalizations.of(context)!.educationAnalyticsAppBar,
                    AppLocalizations.of(context)!.educationAnalyticsSubtitle,
                    '/education/analytics'),
                _sheetRow(ctx, Icons.history, AppLocalizations.of(context)!.educationHubHistoryTitle,
                    AppLocalizations.of(context)!.educationHubHistorySub,
                    '/education/history', isLast: true),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sheetRow(BuildContext context, IconData icon, String title,
      String sub, String route,
      {bool isLast = false}) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
        context.push(route);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isLast ? Colors.transparent : LifeTokens.line,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: LifeTokens.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: LifeType.body(context)
                          .copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(sub, style: LifeType.caption(context)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                color: LifeTokens.inkTertiary, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _hero(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppLocalizations.of(context)!.educationHeroThisWeek, style: LifeType.sectionLabel(context)),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(AppLocalizations.of(context)!.unitHoursMinutesShort('0', '0'),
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
            for (var i = 0; i < _weekDays.length; i++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: i == _weekDays.length - 1 ? 0 : 6,
                  ),
                  child: _DayPill(
                    day: _weekDays[i].$1,
                    value: _weekDays[i].$2,
                    active: _weekDays[i].$3,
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
