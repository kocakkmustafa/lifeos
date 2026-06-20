import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';
import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/features/life/providers/quarterly_plan_provider.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';
import 'package:lifeos/features/lifecenter/presentation/alignment_suggestion_text.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life-dashboard` — Claude Design V2.
///
/// Hero: vertical alignment scale (dot positioned on a 110px axis) +
/// big "x / 10" score. Pill nav · alignment readout · today rituals ·
/// inline journal. All values bind to real providers.
class LifeDashboardScreen extends ConsumerStatefulWidget {
  const LifeDashboardScreen({super.key});

  @override
  ConsumerState<LifeDashboardScreen> createState() =>
      _LifeDashboardScreenState();
}

class _LifeDashboardScreenState extends ConsumerState<LifeDashboardScreen> {
  int _pill = 0;
  final _journalCtrl = TextEditingController();

  @override
  void dispose() {
    _journalCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(todayDateProvider);
    final l10n = AppLocalizations.of(context)!;
    final suggestion = alignmentSuggestionText(
        l10n, ref.watch(alignmentScoreProvider(date)).suggestion);
    final pills = [
      l10n.lifePillToday,
      l10n.lifePillGoals,
      l10n.lifePillAlignment,
      l10n.lifePillCharacter,
      l10n.lifePillVision,
    ];

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.lifeTopBarHome,
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _hero(context),
          if (suggestion.trim().isNotEmpty) ...[
            const SizedBox(height: LifeTokens.space5),
            AiCard(
              roleTag: AppLocalizations.of(context)!.lifeRoleTagPsychologist,
              body: suggestion,
            ),
          ],
          const SizedBox(height: LifeTokens.space4),
          PillNav(
            items: pills,
            selectedIndex: _pill,
            onChanged: (i) => setState(() => _pill = i),
          ),
          const SizedBox(height: LifeTokens.space4),
          ..._pillContent(context),
          const SizedBox(height: LifeTokens.space4),
          Align(
            alignment: Alignment.centerLeft,
            child: ChipAtom(
              label: AppLocalizations.of(context)!.lifeAddLife,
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
        return _goalsList(context);
      case 2:
        return _alignmentSlider(context);
      case 3:
        return _characterList(context);
      case 4:
        return _visionList(context);
      case 0:
      default:
        return _todayContent(context);
    }
  }

  /// 0 — Bugün: hizalama okuması (read-only) + alışkanlık + journal.
  List<Widget> _todayContent(BuildContext context) {
    final date = ref.watch(todayDateProvider);
    final score = ref.watch(alignmentScoreProvider(date)).score;
    final habitState = ref.watch(habitProvider);

    return [
      Text(
        AppLocalizations.of(context)!.lifeTodayAlignmentQuestion,
        style: LifeType.sectionLabel(context),
      ),
      const SizedBox(height: LifeTokens.space3),
      // Read-only: alignment is computed from your logged activity, not a
      // manual slider. The thumb reflects today's score (0..1).
      SliderTheme(
        data: SliderThemeData(
          activeTrackColor: LifeTokens.inkPrimary,
          inactiveTrackColor: LifeTokens.bgInset,
          thumbColor: LifeTokens.inkPrimary,
          overlayColor:
              LifeTokens.inkPrimary.withValues(alpha: 0.1),
          trackHeight: 4,
          thumbShape:
              const RoundSliderThumbShape(enabledThumbRadius: 8),
          overlayShape:
              const RoundSliderOverlayShape(overlayRadius: 18),
        ),
        child: Slider(
          value: (score / 100).clamp(0.0, 1.0),
          onChanged: null,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        '1 — uzaktım · 10 — tam hizada · bugün ${(score / 10).toStringAsFixed(1)}',
        style: LifeType.caption(context).copyWith(
          fontSize: 12,
          color: LifeTokens.inkTertiary,
        ),
      ),
      const SizedBox(height: LifeTokens.space5),
      Text(AppLocalizations.of(context)!.lifeTodayHabits,
          style: LifeType.sectionLabel(context)),
      const SizedBox(height: LifeTokens.space2),
      if (habitState.habits.isEmpty)
        EmptyState(
          message: habitState.isLoading
              ? AppLocalizations.of(context)!.lifeHabitsLoading
              : AppLocalizations.of(context)!.lifeNoHabitsYet,
          cta: habitState.isLoading
              ? null
              : AppLocalizations.of(context)!.lifeAddHabit,
          onCta: habitState.isLoading
              ? null
              : () => context.push('/life/habits'),
        )
      else
        for (var i = 0; i < habitState.habits.length; i++)
          RitualCheckbox(
            label: habitState.habits[i].name,
            done: habitState.todayStatus[habitState.habits[i].id] ?? false,
            showBottomBorder: i == habitState.habits.length - 1,
            onChanged: (_) => ref
                .read(habitProvider.notifier)
                .toggleHabit(habitState.habits[i].id),
          ),
      const SizedBox(height: LifeTokens.space5),
      Text(AppLocalizations.of(context)!.lifeTodayJournal,
          style: LifeType.sectionLabel(context)),
      const SizedBox(height: LifeTokens.space2),
      _journal(context),
    ];
  }

  /// 1 — Hedefler: aktif çeyreklik plan hedefleri.
  List<Widget> _goalsList(BuildContext context) {
    final planState = ref.watch(quarterlyPlanProvider);
    final plan = planState.activePlan;
    final goals = plan?.goals ?? const <QuarterlyGoal>[];

    if (goals.isEmpty) {
      return [
        EmptyState(
          message: planState.isLoading
              ? AppLocalizations.of(context)!.lifeGoalsLoading
              : AppLocalizations.of(context)!.lifeNoActiveQuarterlyPlan,
          cta: planState.isLoading
              ? null
              : AppLocalizations.of(context)!.lifeCreateQuarterlyPlanCta,
          onCta: planState.isLoading
              ? null
              : () => context.push('/life/quarterly-plan'),
        ),
      ];
    }

    final rows = <Widget>[];
    for (var i = 0; i < goals.length; i++) {
      final g = goals[i];
      final pct = (g.progressFraction * 100).round();
      final detailParts = <String>[];
      if (g.description != null && g.description!.trim().isNotEmpty) {
        detailParts.add(g.description!.trim());
      }
      detailParts.add(
        '${_fmt(g.currentValue)}/${_fmt(g.targetValue)}'
        '${g.unit.isNotEmpty ? ' ${g.unit}' : ''}',
      );
      rows.add(
        TimelineRow(
          time: '%$pct',
          title: g.title,
          detail: detailParts.join(' · '),
          trailing: g.module,
        ),
      );
    }

    // Summary row — total goals + overall progress (computed by the plan).
    final overallPct = ((plan?.overallProgress ?? 0) * 100).round();
    rows.add(
      TimelineRow(
        time: AppLocalizations.of(context)!.lifeGoalTotal,
        title: plan?.title ?? AppLocalizations.of(context)!.lifeThisQuarter,
        detail:
            '${goals.length} hedef · ortalama %$overallPct · hafta ${plan?.currentWeek ?? 0}/12',
        trailing: '%$overallPct',
        showBottomBorder: true,
      ),
    );
    return rows;
  }

  /// Format a goal value without a trailing ".0" for whole numbers.
  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  /// 2 — Hizalama: persistli günlük hizalama anlık-görüntülerinden (snapshot)
  /// hesaplanan haftalık ortalama trendi.
  List<Widget> _alignmentSlider(BuildContext context) {
    final today = ref.watch(todayDateProvider);
    // Ensure today's score is computed + persisted (side-effect of the
    // provider) before we read snapshots back, and rebuild when it changes.
    ref.watch(alignmentScoreProvider(today));

    final repo = ref.read(lifeCenterRepoProvider);
    final base = DateTime(today.year, today.month, today.day);

    // Average of persisted snapshots within the given inclusive day window
    // [startOffset..endOffset] days ago. Returns null when no snapshot exists.
    double? weeklyAvg(int startOffset, int endOffset) {
      final scores = <int>[];
      for (var d = startOffset; d <= endOffset; d++) {
        final snap = repo.getSnapshot(base.subtract(Duration(days: d)));
        if (snap != null) scores.add(snap.score);
      }
      if (scores.isEmpty) return null;
      return scores.reduce((a, b) => a + b) / scores.length;
    }

    String fmtAvg(double? v) =>
        v == null ? '—' : (v / 10).toStringAsFixed(1);

    final thisWeek = weeklyAvg(0, 6);
    final lastWeek = weeklyAvg(7, 13);
    final twoWeeks = weeklyAvg(14, 20);
    final threeWeeks = weeklyAvg(21, 27);

    // Monthly average across all persisted snapshots in the last 28 days.
    final monthAvg = weeklyAvg(0, 27);
    final hasMonth = monthAvg != null;
    final rising = thisWeek != null &&
        lastWeek != null &&
        thisWeek >= lastWeek;

    final l10n = AppLocalizations.of(context)!;
    return [
      Text(l10n.lifeMonthlyAlignmentTrend, style: LifeType.sectionLabel(context)),
      const SizedBox(height: LifeTokens.space3),
      TimelineRow(
          time: l10n.lifeTrendThisWeek,
          title: l10n.lifeTrendAverage,
          trailing: fmtAvg(thisWeek)),
      TimelineRow(
          time: l10n.lifeTrendLastWeek,
          title: l10n.lifeTrendAverage,
          trailing: fmtAvg(lastWeek)),
      TimelineRow(
          time: l10n.lifeTrendTwoWeeksAgo,
          title: l10n.lifeTrendAverage,
          trailing: fmtAvg(twoWeeks)),
      TimelineRow(
          time: l10n.lifeTrendThreeWeeksAgo,
          title: l10n.lifeTrendAverage,
          trailing: fmtAvg(threeWeeks)),
      TimelineRow(
        time: l10n.lifeTrendMonthly,
        title: hasMonth
            ? '${l10n.lifeTrendAverage} ${fmtAvg(monthAvg)} · trend ${rising ? l10n.lifeTrendRising : l10n.lifeTrendFalling}'
            : l10n.lifeTrendNotEnoughData,
        trailing: hasMonth ? (rising ? '↗' : '↘') : '—',
        showBottomBorder: true,
      ),
    ];
  }

  /// 3 — Karakter: dedike "Karakter çiftliği" aracına yönlendir.
  ///
  /// Bu panonun arkasında gerçek bir özellik (trait) deposu yok; eski mock
  /// skorlar kaldırıldı. Gerçek özellikler dedike ekranda yönetiliyor.
  List<Widget> _characterList(BuildContext context) {
    return [
      EmptyState(
        icon: Icons.person_outline,
        message: AppLocalizations.of(context)!.lifeCharacterEmptyMessage,
        cta: AppLocalizations.of(context)!.lifeOpenCharacterFarm,
        onCta: () => context.push('/life/character'),
      ),
    ];
  }

  /// 4 — Vizyon: dedike "Vizyon defteri" aracına yönlendir.
  ///
  /// Vizyonlar için gerçek bir depo yok; eski mock vizyonlar kaldırıldı.
  List<Widget> _visionList(BuildContext context) {
    return [
      EmptyState(
        icon: Icons.visibility_outlined,
        message: AppLocalizations.of(context)!.lifeVisionEmptyMessage,
        cta: AppLocalizations.of(context)!.lifeOpenVisionNotebook,
        onCta: () => context.push('/life/vision'),
      ),
    ];
  }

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
        final l10n = AppLocalizations.of(ctx)!;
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
                Text(l10n.lifeHubTitle,
                    style: LifeType.h2(ctx).copyWith(fontSize: 18)),
                const SizedBox(height: 4),
                Text(l10n.lifeHubSubtitle,
                    style: LifeType.caption(ctx)),
                const SizedBox(height: LifeTokens.space4),

                Text(l10n.lifeHubSectionGoalMgmt,
                    style: LifeType.sectionLabel(ctx)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.flag, l10n.lifeHubNewGoal,
                    l10n.lifeHubNewGoalSub, '/life/goals/new'),
                _sheetRow(ctx, Icons.calendar_month, l10n.lifeHubQuarterlyPlan,
                    l10n.lifeHubQuarterlyPlanSub, '/life/quarterly-plan'),
                _sheetRow(ctx, Icons.task_alt, l10n.lifeHubHabits,
                    l10n.lifeHubHabitsSub, '/life/habits'),

                const SizedBox(height: LifeTokens.space5),
                Text(l10n.lifeHubSectionTemplates,
                    style: LifeType.sectionLabel(ctx)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.check_circle_outline,
                    l10n.lifeHubHabitFrameworks,
                    'Atomic Habits, 75 Hard, Tiny Habits',
                    '/templates/library/habit'),
                _sheetRow(ctx, Icons.self_improvement,
                    l10n.lifeHubMeditationPrograms,
                    'Mindfulness, Vipassana, Loving-Kindness',
                    '/templates/library/meditation'),
                _sheetRow(ctx, Icons.air, l10n.lifeHubBreathingExercises,
                    'Box, 4-7-8, Wim Hof, Coherent',
                    '/templates/library/breathing'),
                _sheetRow(ctx, Icons.menu_book,
                    l10n.lifeHubGratitudeJournalTemplate,
                    'Şükran, Stoik, Morning Pages',
                    '/templates/library/gratitude'),
                _sheetRow(ctx, Icons.flag_outlined,
                    l10n.lifeHubGoalFrameworks,
                    'SMART, OKR, BHAG, Whole Life',
                    '/templates/library/goal'),

                const SizedBox(height: LifeTokens.space5),
                Text(l10n.lifeHubSectionTools,
                    style: LifeType.sectionLabel(ctx)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.layers, l10n.lifeHubProjects,
                    l10n.lifeHubProjectsSub, '/life/project'),
                _sheetRow(ctx, Icons.person_outline, l10n.lifeHubCharacterFarm,
                    l10n.lifeHubCharacterFarmSub, '/life/character'),
                _sheetRow(ctx, Icons.visibility, l10n.lifeHubVisionNotebook,
                    l10n.lifeHubVisionNotebookSub, '/life/vision'),
                _sheetRow(ctx, Icons.calculate_outlined,
                    l10n.lifeHubFreedomSimulator,
                    l10n.lifeHubFreedomSimulatorSub, '/life/freedom'),
                _sheetRow(ctx, Icons.edit_note, l10n.lifeHubLifeJournal,
                    l10n.lifeHubLifeJournalSub,
                    '/life/lifestyle-journal'),
                _sheetRow(ctx, Icons.spa, l10n.lifeHubBreathingExercises,
                    l10n.lifeHubBreathingSub, '/life/breathing'),
                _sheetRow(ctx, Icons.favorite_outline, l10n.lifeHubGratitudeJournal,
                    l10n.lifeHubGratitudeJournalSub, '/life/gratitude'),
                _sheetRow(ctx, Icons.bedtime, l10n.lifeHubMeditationPrograms,
                    l10n.lifeHubMeditationProgramsSub, '/life/meditation',
                    isLast: true),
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
    final date = ref.watch(todayDateProvider);
    final score = ref.watch(alignmentScoreProvider(date)).score;
    final habitCount = ref.watch(habitProvider).habits.length;
    // Recovery-aware overall streak across health/education/finance/journal.
    final streak = StreakService.computeOverallStreak().longestStreak;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 36,
          child: _AlignmentAxis(value: score / 100, height: 110),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.lifeHeroAlignmentThisMonth,
                style: LifeType.sectionLabel(context),
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text((score / 10).toStringAsFixed(1),
                      style:
                          LifeType.numLarge(context).copyWith(fontSize: 32)),
                  const SizedBox(width: 6),
                  Text(
                    '/ 10',
                    style: LifeType.numInline(context).copyWith(
                      color: LifeTokens.inkTertiary,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                AppLocalizations.of(context)!
                    .lifeDashboardGoalsStreak(habitCount, streak),
                style:
                    LifeType.caption(context).copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _journal(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: LifeTokens.line)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: TextField(
            controller: _journalCtrl,
            maxLines: null,
            minLines: 3,
            decoration: InputDecoration(
              border: InputBorder.none,
              isCollapsed: true,
              contentPadding: EdgeInsets.zero,
              hintText: AppLocalizations.of(context)!.lifeJournalHint,
              hintStyle: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkTertiary,
              ),
            ),
            style: LifeType.body(context).copyWith(fontSize: 14, height: 1.6),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: InkWell(
            onTap: _saveJournal,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                AppLocalizations.of(context)!.lifeSaveArrow,
                style: LifeType.body(context).copyWith(
                  fontSize: 13,
                  color: LifeTokens.accent,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _saveJournal() {
    final text = _journalCtrl.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.lifeJournalHint,
            style:
                LifeType.body(context).copyWith(color: LifeTokens.bgPrimary),
          ),
          backgroundColor: LifeTokens.danger,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final firstLine = text.split('\n').first.trim();
    final title =
        firstLine.isEmpty ? AppLocalizations.of(context)!.lifeJournalDefaultTitle : firstLine;

    ref.read(journalProvider.notifier).addEntry(
          JournalEntry.create(
            date: DateTime.now(),
            title: title,
            content: text,
          ),
        );

    _journalCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.lifeJournalSaved,
          style: LifeType.body(context).copyWith(color: LifeTokens.bgPrimary),
        ),
        backgroundColor: LifeTokens.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

class _AlignmentAxis extends StatelessWidget {
  final double value; // 0..1
  final double height;
  const _AlignmentAxis({required this.value, required this.height});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: height,
      child: CustomPaint(
        painter: _AxisPainter(
          value: value.clamp(0.0, 1.0).toDouble(),
        ),
      ),
    );
  }
}

class _AxisPainter extends CustomPainter {
  final double value;
  _AxisPainter({required this.value});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final track = Paint()
      ..color = LifeTokens.line
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(centerX, 0),
      Offset(centerX, size.height),
      track,
    );

    for (var i = 0; i < 5; i++) {
      final y = i * (size.height / 4);
      canvas.drawLine(
        Offset(centerX - 6, y),
        Offset(centerX + 6, y),
        track,
      );
    }

    // Dot — value=0 at top, value=1 at bottom (matches "0 = aligned"
    // semantics from the design where the dot sits high at 8.2).
    final dotY = (1 - value) * size.height;
    final dot = Paint()..color = LifeTokens.accent;
    canvas.drawCircle(Offset(centerX, dotY), 6, dot);
  }

  @override
  bool shouldRepaint(_AxisPainter old) => old.value != value;
}
