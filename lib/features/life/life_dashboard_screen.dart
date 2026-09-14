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
import 'package:lifeos/shared/design/hub_sheet.dart';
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
      l10n,
      ref.watch(alignmentScoreProvider(date)).suggestion,
    );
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
    final alignment = ref.watch(alignmentScoreProvider(date));
    // Veri yoksa çubuk boş durur ve altındaki metin '—' der (skor uydurulmaz).
    final score = alignment.score ?? 0;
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
          activeTrackColor: LifePalette.of(context).inkPrimary,
          inactiveTrackColor: LifePalette.of(context).bgInset,
          thumbColor: LifePalette.of(context).inkPrimary,
          overlayColor: LifePalette.of(
            context,
          ).inkPrimary.withValues(alpha: 0.1),
          trackHeight: 4,
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
          overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
        ),
        child: Slider(value: (score / 100).clamp(0.0, 1.0), onChanged: null),
      ),
      const SizedBox(height: 8),
      Text(
        AppLocalizations.of(
          context,
        )!.lifeAlignmentScaleCaption(alignment.scoreOutOfTenText),
        style: LifeType.caption(
          context,
        ).copyWith(fontSize: 12, color: LifePalette.of(context).inkTertiary),
      ),
      const SizedBox(height: LifeTokens.space5),
      Text(
        AppLocalizations.of(context)!.lifeTodayHabits,
        style: LifeType.sectionLabel(context),
      ),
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
      Text(
        AppLocalizations.of(context)!.lifeTodayJournal,
        style: LifeType.sectionLabel(context),
      ),
      const SizedBox(height: LifeTokens.space2),
      _journal(context),
    ];
  }

  /// 1 — Hedefler: aktif çeyreklik plan hedefleri.
  List<Widget> _goalsList(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
          time: l10n.weeklyValuePercent(pct),
          title: g.title,
          detail: detailParts.join(' · '),
          trailing: switch (g.module) {
            'health' => l10n.homeDomainHealth,
            'education' => l10n.homeDomainEducation,
            'finance' => l10n.homeDomainFinance,
            'life' => l10n.homeDomainLife,
            _ => g.module,
          },
        ),
      );
    }

    // Summary row — total goals + overall progress (computed by the plan).
    final overallPct = ((plan?.overallProgress ?? 0) * 100).round();
    final overallPercent = l10n.weeklyValuePercent(overallPct);
    rows.add(
      TimelineRow(
        time: l10n.lifeGoalTotal,
        title: plan?.title ?? l10n.lifeThisQuarter,
        detail: l10n.lifeGoalsSummary(
          goals.length,
          overallPercent,
          plan?.currentWeek ?? 0,
        ),
        trailing: overallPercent,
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

    String fmtAvg(double? v) => v == null ? '—' : (v / 10).toStringAsFixed(1);

    final thisWeek = weeklyAvg(0, 6);
    final lastWeek = weeklyAvg(7, 13);
    final twoWeeks = weeklyAvg(14, 20);
    final threeWeeks = weeklyAvg(21, 27);

    // Monthly average across all persisted snapshots in the last 28 days.
    final monthAvg = weeklyAvg(0, 27);
    final hasMonth = monthAvg != null;
    final hasComparableWeeks = thisWeek != null && lastWeek != null;
    final rising = thisWeek != null && lastWeek != null && thisWeek >= lastWeek;

    final l10n = AppLocalizations.of(context)!;
    final trendLabel = hasComparableWeeks
        ? 'trend ${rising ? l10n.lifeTrendRising : l10n.lifeTrendFalling}'
        : l10n.lifeTrendNotEnoughData;
    return [
      Text(
        l10n.lifeMonthlyAlignmentTrend,
        style: LifeType.sectionLabel(context),
      ),
      const SizedBox(height: LifeTokens.space3),
      TimelineRow(
        time: l10n.lifeTrendThisWeek,
        title: l10n.lifeTrendAverage,
        trailing: fmtAvg(thisWeek),
      ),
      TimelineRow(
        time: l10n.lifeTrendLastWeek,
        title: l10n.lifeTrendAverage,
        trailing: fmtAvg(lastWeek),
      ),
      TimelineRow(
        time: l10n.lifeTrendTwoWeeksAgo,
        title: l10n.lifeTrendAverage,
        trailing: fmtAvg(twoWeeks),
      ),
      TimelineRow(
        time: l10n.lifeTrendThreeWeeksAgo,
        title: l10n.lifeTrendAverage,
        trailing: fmtAvg(threeWeeks),
      ),
      TimelineRow(
        time: l10n.lifeTrendMonthly,
        title: hasMonth
            ? '${l10n.lifeTrendAverage} ${fmtAvg(monthAvg)} · $trendLabel'
            : l10n.lifeTrendNotEnoughData,
        trailing: hasComparableWeeks ? (rising ? '↗' : '↘') : '—',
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
    final l10n = AppLocalizations.of(context)!;
    showHubSheet(
      context,
      title: l10n.lifeHubTitle,
      subtitle: l10n.lifeHubSubtitle,
      children: [
        Text(
          l10n.lifeHubSectionGoalMgmt,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: 8),
        HubSheetRow(
          icon: Icons.flag,
          title: l10n.lifeHubNewGoal,
          subtitle: l10n.lifeHubNewGoalSub,
          route: '/life/goals/new',
        ),
        HubSheetRow(
          icon: Icons.calendar_month,
          title: l10n.lifeHubQuarterlyPlan,
          subtitle: l10n.lifeHubQuarterlyPlanSub,
          route: '/life/quarterly-plan',
        ),
        HubSheetRow(
          icon: Icons.task_alt,
          title: l10n.lifeHubHabits,
          subtitle: l10n.lifeHubHabitsSub,
          route: '/life/habits',
        ),
        // v2 E-bağla (denetim 2026-07-29): üç ekran GERÇEK veri gösteriyordu
        // ama hiçbir yerden ulaşılamıyordu.
        //  · /today/lifecenter — hizalama skorunun TEK manuel besleme kanalı.
        //    Today'de hızlı çip olarak da var; oradaki hedef bir tuple
        //    değişkeninden geldiği için honesty ratchet'i (literal-bağımlı,
        //    L-066) göremiyor — bu satır hem ikinci gerçek giriş kapısı hem
        //    ratchet görünürlüğü.
        //  · /life/lifestyle — günlükten otomatik dolan film/dizi/kitap hub'ı.
        //  · /templates — şablon tarayıcı; AYRICA /today/health/program/*
        //    ekranlarının tek giriş kapısı (sökülürse üç ekran birden öksüz).
        HubSheetRow(
          icon: Icons.center_focus_strong_outlined,
          title: l10n.lifeHubLifeCenter,
          subtitle: l10n.lifeHubLifeCenterSub,
          route: '/today/lifecenter',
        ),
        HubSheetRow(
          icon: Icons.movie_outlined,
          title: l10n.lifeHubLifestyle,
          subtitle: l10n.lifeHubLifestyleSub,
          route: '/life/lifestyle',
        ),
        HubSheetRow(
          icon: Icons.grid_view_outlined,
          title: l10n.lifeHubTemplates,
          subtitle: l10n.lifeHubTemplatesSub,
          route: '/templates',
        ),
        const SizedBox(height: LifeTokens.space5),
        Text(
          l10n.lifeHubSectionTemplates,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: 8),
        HubSheetRow(
          icon: Icons.check_circle_outline,
          title: l10n.lifeHubHabitFrameworks,
          subtitle: 'Atomic Habits, 75 Hard, Tiny Habits',
          route: '/templates/library/habit',
        ),
        HubSheetRow(
          icon: Icons.self_improvement,
          title: l10n.lifeHubMeditationPrograms,
          subtitle: 'Mindfulness, Vipassana, Loving-Kindness',
          route: '/templates/library/meditation',
        ),
        HubSheetRow(
          icon: Icons.air,
          title: l10n.lifeHubBreathingExercises,
          subtitle: 'Box, 4-7-8, Wim Hof, Coherent',
          route: '/templates/library/breathing',
        ),
        HubSheetRow(
          icon: Icons.menu_book,
          title: l10n.lifeHubGratitudeJournalTemplate,
          subtitle: l10n.lifeJournalTemplatesSub,
          route: '/templates/library/gratitude',
        ),
        HubSheetRow(
          icon: Icons.flag_outlined,
          title: l10n.lifeHubGoalFrameworks,
          subtitle: 'SMART, OKR, BHAG, Whole Life',
          route: '/templates/library/goal',
        ),
        const SizedBox(height: LifeTokens.space5),
        Text(l10n.lifeHubSectionTools, style: LifeType.sectionLabel(context)),
        const SizedBox(height: 8),
        HubSheetRow(
          icon: Icons.layers,
          title: l10n.lifeHubProjects,
          subtitle: l10n.lifeHubProjectsSub,
          route: '/life/project',
        ),
        HubSheetRow(
          icon: Icons.person_outline,
          title: l10n.lifeHubCharacterFarm,
          subtitle: l10n.lifeHubCharacterFarmSub,
          route: '/life/character',
        ),
        HubSheetRow(
          icon: Icons.visibility,
          title: l10n.lifeHubVisionNotebook,
          subtitle: l10n.lifeHubVisionNotebookSub,
          route: '/life/vision',
        ),
        HubSheetRow(
          icon: Icons.calculate_outlined,
          title: l10n.lifeHubFreedomSimulator,
          subtitle: l10n.lifeHubFreedomSimulatorSub,
          route: '/life/freedom',
        ),
        HubSheetRow(
          icon: Icons.edit_note,
          title: l10n.lifeHubLifeJournal,
          subtitle: l10n.lifeHubLifeJournalSub,
          route: '/life/lifestyle-journal',
        ),
        HubSheetRow(
          icon: Icons.spa,
          title: l10n.lifeHubBreathingExercises,
          subtitle: l10n.lifeHubBreathingSub,
          route: '/life/breathing',
        ),
        HubSheetRow(
          icon: Icons.favorite_outline,
          title: l10n.lifeHubGratitudeJournal,
          subtitle: l10n.lifeHubGratitudeJournalSub,
          route: '/life/gratitude',
        ),
        HubSheetRow(
          icon: Icons.bedtime,
          title: l10n.lifeHubMeditationPrograms,
          subtitle: l10n.lifeHubMeditationProgramsSub,
          route: '/life/meditation',
          isLast: true,
        ),
      ],
    );
  }

  Widget _hero(BuildContext context) {
    final date = ref.watch(todayDateProvider);
    final alignment = ref.watch(alignmentScoreProvider(date));
    final score = alignment.score ?? 0;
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
                  Text(
                    alignment.scoreOutOfTenText,
                    style: LifeType.numLarge(context).copyWith(fontSize: 32),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '/ 10',
                    style: LifeType.numInline(context).copyWith(
                      color: LifePalette.of(context).inkTertiary,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                AppLocalizations.of(
                  context,
                )!.lifeDashboardGoalsStreak(habitCount, streak),
                style: LifeType.caption(context).copyWith(fontSize: 13),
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
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: LifePalette.of(context).line),
            ),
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
                color: LifePalette.of(context).inkTertiary,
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
                style: LifeType.body(
                  context,
                ).copyWith(fontSize: 13, color: LifePalette.of(context).accent),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _saveJournal() async {
    final text = _journalCtrl.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.lifeJournalHint,
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).bgPrimary),
          ),
          backgroundColor: LifePalette.of(context).danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    final firstLine = text.split('\n').first.trim();
    final title = firstLine.isEmpty
        ? AppLocalizations.of(context)!.lifeJournalDefaultTitle
        : firstLine;

    // v2 L-046: `addEntry` AWAIT EDİLMEDEN çağrılıyor, hemen ardından
    // "Günlüğe kaydedildi" gösteriliyordu. `JournalProvider` hatayı
    // `state.error`'a yazıyordu ama hiçbir UI onu okumuyordu — yazma
    // başarısız olsa bile kullanıcı başarı mesajı görüyordu.
    // Async boşluktan ÖNCE context'e bağlı her şeyi çöz.
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final bodyStyle = LifeType.body(
      context,
    ).copyWith(color: LifePalette.of(context).bgPrimary);

    final notifier = ref.read(journalProvider.notifier);
    // v2 L-067: `state.error` YAZMA sonucunu güvenilir biçimde temsil
    // etmiyordu — yazma başarılı olup liste tazeleme hata atarsa da doluyor
    // ve kullanıcı "Kaydedilemedi" görüp tekrar deneyerek ÇİFT KAYIT
    // oluşturuyordu. Artık yazmanın kendi dönüş değerine bakılır.
    final saved = await notifier.addEntry(
      JournalEntry.create(date: DateTime.now(), title: title, content: text),
    );
    if (!mounted) return;

    // Başarısızsa metni SİLME — kullanıcının yazdığı tek nüsha o.
    if (saved) _journalCtrl.clear();

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          saved ? l10n.lifeJournalSaved : l10n.lifeJournalSaveFailed,
          style: bodyStyle,
        ),
        backgroundColor: saved
            ? LifePalette.of(context).success
            : LifePalette.of(context).danger,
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
          palette: LifePalette.of(context),
          value: value.clamp(0.0, 1.0).toDouble(),
        ),
      ),
    );
  }
}

class _AxisPainter extends CustomPainter {
  final double value;
  _AxisPainter({required this.value, required this.palette});
  final LifePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final track = Paint()
      ..color = palette.line
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(centerX, 0), Offset(centerX, size.height), track);

    for (var i = 0; i < 5; i++) {
      final y = i * (size.height / 4);
      canvas.drawLine(Offset(centerX - 6, y), Offset(centerX + 6, y), track);
    }

    // Dot — value=0 at top, value=1 at bottom (matches "0 = aligned"
    // semantics from the design where the dot sits high at 8.2).
    final dotY = (1 - value) * size.height;
    final dot = Paint()..color = palette.accent;
    canvas.drawCircle(Offset(centerX, dotY), 6, dot);
  }

  @override
  bool shouldRepaint(_AxisPainter old) =>
      old.value != value || old.palette != palette;
}
