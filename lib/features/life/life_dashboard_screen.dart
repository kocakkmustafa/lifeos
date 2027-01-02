import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/finance/domain/providers/money_days_provider.dart';
import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/features/life/providers/quarterly_plan_provider.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';
import 'package:lifeos/features/lifecenter/presentation/alignment_suggestion_text.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_yasam_ana.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life-dashboard` — Gümüş Erik Yaşam ana ekranı.
///
/// Ekran yalnız gösterir: hizalama kahramanı, içgörü, beş görünüm (bugün,
/// hedefler, hizalama, karakter, vizyon) ve alt bölümlere satırlar. Veri
/// girişi (günlük, ruh hâli, hedef/alışkanlık kurma) sohbettedir.
class LifeDashboardScreen extends ConsumerStatefulWidget {
  const LifeDashboardScreen({super.key});

  @override
  ConsumerState<LifeDashboardScreen> createState() =>
      _LifeDashboardScreenState();
}

class _LifeDashboardScreenState extends ConsumerState<LifeDashboardScreen> {
  int _pill = 0;

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(todayDateProvider);
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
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

    return LifeScreenScaffold(
      title: l10n.homeDomainLife,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _hero(context),
          if (suggestion.trim().isNotEmpty) ...[
            const SizedBox(height: LifeTokens.space4),
            LifeInsightCard(tag: s.insightTag, text: suggestion),
          ],
          const SizedBox(height: LifeTokens.space4),
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < pills.length; i++)
                LifeChip(
                  label: pills[i],
                  selected: _pill == i,
                  onTap: () => setState(() => _pill = i),
                ),
            ],
          ),
          const SizedBox(height: LifeTokens.space3),
          ..._pillContent(context),
          const SizedBox(height: LifeTokens.space5),
          LifeChatLink(label: s.chatAdd),
          const SizedBox(height: LifeTokens.space5),
          Text(s.yasamSections, style: LifeType.label(context)),
          const SizedBox(height: LifeTokens.space2),
          _sections(context),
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
        return _alignmentTrend(context);
      case 3:
        return _linkList(
          context,
          title: AppLocalizations.of(context)!.lifeCharacterEmptyMessage,
          cta: AppLocalizations.of(context)!.lifeOpenCharacterFarm,
          route: '/life/character',
        );
      case 4:
        return _linkList(
          context,
          title: AppLocalizations.of(context)!.lifeVisionEmptyMessage,
          cta: AppLocalizations.of(context)!.lifeOpenVisionNotebook,
          route: '/life/vision',
        );
      case 0:
      default:
        return _todayContent(context);
    }
  }

  Widget _card(List<Widget> rows) => LifeCard(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(children: rows),
  );

  Widget _messageCard(String text) =>
      LifeCard(child: Text(text, style: LifeType.caption(context)));

  /// 3 / 4 — dedike araca yönlendiren tek satır.
  List<Widget> _linkList(
    BuildContext context, {
    required String title,
    required String cta,
    required String route,
  }) {
    return [
      _card([
        LifeRow(
          title: cta,
          subtitle: title,
          divider: false,
          onTap: () => context.push(route),
        ),
      ]),
    ];
  }

  /// 0 — Bugün: hizalama okuması (salt-okur) + alışkanlıklar.
  List<Widget> _todayContent(BuildContext context) {
    final date = ref.watch(todayDateProvider);
    final alignment = ref.watch(alignmentScoreProvider(date));
    // Veri yoksa çubuk boş durur ve altındaki metin '—' der (skor uydurulmaz).
    final score = alignment.score ?? 0;
    final habitState = ref.watch(habitProvider);
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);

    return [
      Text(l10n.lifeTodayAlignmentQuestion, style: LifeType.label(context)),
      const SizedBox(height: LifeTokens.space3),
      LifeBar(
        value: (score / 100).clamp(0.0, 1.0),
        semanticLabel: s.yasamAlignmentBarLabel,
      ),
      const SizedBox(height: LifeTokens.space2),
      Text(
        l10n.lifeAlignmentScaleCaption(alignment.scoreOutOfTenText),
        style: LifeType.caption(context),
      ),
      const SizedBox(height: LifeTokens.space5),
      Text(l10n.lifeTodayHabits, style: LifeType.label(context)),
      const SizedBox(height: LifeTokens.space2),
      if (habitState.habits.isEmpty)
        _messageCard(
          habitState.isLoading ? l10n.lifeHabitsLoading : l10n.lifeNoHabitsYet,
        )
      else
        _card([
          for (var i = 0; i < habitState.habits.length; i++)
            _habitRow(
              context,
              habitState.habits[i].name,
              habitState.todayStatus[habitState.habits[i].id] ?? false,
              last: i == habitState.habits.length - 1,
            ),
        ]),
    ];
  }

  Widget _habitRow(
    BuildContext context,
    String name,
    bool done, {
    required bool last,
  }) {
    final p = LifePalette.of(context);
    final s = LifeStrings.of(context);
    return LifeRow(
      title: name,
      divider: !last,
      trailing: Semantics(
        label: done ? s.habitDoneToday : s.habitNotYet,
        child: Icon(
          done ? Icons.check_circle_rounded : Icons.circle_outlined,
          size: 24,
          color: done ? p.success : p.inkSecondary,
        ),
      ),
    );
  }

  /// 1 — Hedefler: aktif çeyreklik plan hedefleri.
  List<Widget> _goalsList(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final planState = ref.watch(quarterlyPlanProvider);
    final plan = planState.activePlan;
    final goals = plan?.goals ?? const <QuarterlyGoal>[];

    if (goals.isEmpty) {
      return [
        _messageCard(
          planState.isLoading
              ? l10n.lifeGoalsLoading
              : l10n.lifeNoActiveQuarterlyPlan,
        ),
      ];
    }

    final rows = <Widget>[];
    for (final g in goals) {
      final pct = (g.progressFraction * 100).round();
      final detailParts = <String>[];
      if (g.description != null && g.description!.trim().isNotEmpty) {
        detailParts.add(g.description!.trim());
      }
      detailParts.add(
        '${_fmt(g.currentValue)}/${_fmt(g.targetValue)}'
        '${g.unit.isNotEmpty ? ' ${g.unit}' : ''}',
      );
      detailParts.add(_moduleLabel(l10n, g.module));
      rows.add(
        LifeRow(
          title: g.title,
          subtitle: detailParts.join(' · '),
          value: l10n.weeklyValuePercent(pct),
        ),
      );
    }

    // Özet satırı — toplam hedef + genel ilerleme (plan hesaplar).
    final overallPct = ((plan?.overallProgress ?? 0) * 100).round();
    final overallPercent = l10n.weeklyValuePercent(overallPct);
    rows.add(
      LifeRow(
        title: plan?.title ?? l10n.lifeThisQuarter,
        subtitle: l10n.lifeGoalsSummary(
          goals.length,
          overallPercent,
          plan?.currentWeek ?? 0,
        ),
        value: overallPercent,
        divider: false,
      ),
    );
    return [_card(rows)];
  }

  static String _moduleLabel(AppLocalizations l10n, String module) =>
      switch (module) {
        'health' => l10n.homeDomainHealth,
        'education' => l10n.homeDomainEducation,
        'finance' => l10n.homeDomainFinance,
        'life' => l10n.homeDomainLife,
        _ => module,
      };

  /// Hedef değerini tam sayılarda ".0" olmadan yazar.
  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  /// 2 — Hizalama: kalıcı günlük anlık-görüntülerden hesaplanan haftalık
  /// ortalama trendi.
  List<Widget> _alignmentTrend(BuildContext context) {
    final today = ref.watch(todayDateProvider);
    // Bugünün skorunu hesaplatıp kalıcılaştırır (provider yan etkisi), sonra
    // anlık-görüntüleri okur ve değişince yeniden çizer.
    ref.watch(alignmentScoreProvider(today));

    final repo = ref.read(lifeCenterRepoProvider);
    final base = DateTime(today.year, today.month, today.day);

    // [startOffset..endOffset] gün önce penceresindeki kalıcı skorların
    // ortalaması; hiç anlık-görüntü yoksa null.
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

    final monthAvg = weeklyAvg(0, 27);
    final hasMonth = monthAvg != null;
    final hasComparableWeeks = thisWeek != null && lastWeek != null;
    final rising = thisWeek != null && lastWeek != null && thisWeek >= lastWeek;

    final l10n = AppLocalizations.of(context)!;
    final trendLabel = hasComparableWeeks
        ? 'trend ${rising ? l10n.lifeTrendRising : l10n.lifeTrendFalling}'
        : l10n.lifeTrendNotEnoughData;
    return [
      Text(l10n.lifeMonthlyAlignmentTrend, style: LifeType.label(context)),
      const SizedBox(height: LifeTokens.space3),
      _card([
        LifeRow(
          title: l10n.lifeTrendThisWeek,
          subtitle: l10n.lifeTrendAverage,
          value: fmtAvg(thisWeek),
        ),
        LifeRow(
          title: l10n.lifeTrendLastWeek,
          subtitle: l10n.lifeTrendAverage,
          value: fmtAvg(lastWeek),
        ),
        LifeRow(
          title: l10n.lifeTrendTwoWeeksAgo,
          subtitle: l10n.lifeTrendAverage,
          value: fmtAvg(twoWeeks),
        ),
        LifeRow(
          title: l10n.lifeTrendThreeWeeksAgo,
          subtitle: l10n.lifeTrendAverage,
          value: fmtAvg(threeWeeks),
        ),
        LifeRow(
          title: l10n.lifeTrendMonthly,
          subtitle: hasMonth
              ? '${l10n.lifeTrendAverage} ${fmtAvg(monthAvg)} · $trendLabel'
              : l10n.lifeTrendNotEnoughData,
          value: hasComparableWeeks ? (rising ? '↗' : '↘') : '—',
          divider: false,
        ),
      ]),
    ];
  }

  // ════════════════════════════════════════════════════════════════════
  // Bölüm satırları (eski "Ekle" sayfasının yerine)
  // ════════════════════════════════════════════════════════════════════

  Widget _sections(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    LifeRow row(String title, String subtitle, String route, {bool? last}) =>
        LifeRow(
          title: title,
          subtitle: subtitle,
          divider: last != true,
          onTap: () => context.push(route),
        );

    // v2 E-bağla (denetim 2026-07-29): /today/lifecenter hizalama skorunun
    // tek manuel besleme kanalı; /life/lifestyle günlükten dolan hub;
    // /templates şablon tarayıcı ve /today/health/program/* girişi.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _card([
          row(l10n.lifeHubNewGoal, l10n.lifeHubNewGoalSub, '/life/goals/new'),
          row(
            l10n.lifeHubQuarterlyPlan,
            l10n.lifeHubQuarterlyPlanSub,
            '/life/quarterly-plan',
          ),
          row(l10n.lifeHubHabits, l10n.lifeHubHabitsSub, '/life/habits'),
          row(
            l10n.lifeHubLifeCenter,
            l10n.lifeHubLifeCenterSub,
            '/today/lifecenter',
          ),
          row(
            l10n.lifeHubLifestyle,
            l10n.lifeHubLifestyleSub,
            '/life/lifestyle',
          ),
          row(l10n.lifeHubTemplates, l10n.lifeHubTemplatesSub, '/templates'),
          row(
            l10n.lifeHubHabitFrameworks,
            'Atomic Habits, 75 Hard, Tiny Habits',
            '/templates/library/habit',
          ),
          row(
            l10n.lifeHubMeditationPrograms,
            'Mindfulness, Vipassana, Loving-Kindness',
            '/templates/library/meditation',
          ),
          row(
            l10n.lifeHubBreathingExercises,
            'Box, 4-7-8, Wim Hof, Coherent',
            '/templates/library/breathing',
          ),
          row(
            l10n.lifeHubGratitudeJournalTemplate,
            l10n.lifeJournalTemplatesSub,
            '/templates/library/gratitude',
          ),
          row(
            l10n.lifeHubGoalFrameworks,
            'SMART, OKR, BHAG, Whole Life',
            '/templates/library/goal',
            last: true,
          ),
        ]),
        const SizedBox(height: LifeTokens.space3),
        _card([
          row(l10n.lifeHubProjects, l10n.lifeHubProjectsSub, '/life/project'),
          row(
            l10n.lifeHubCharacterFarm,
            l10n.lifeHubCharacterFarmSub,
            '/life/character',
          ),
          row(
            l10n.lifeHubVisionNotebook,
            l10n.lifeHubVisionNotebookSub,
            '/life/vision',
          ),
          row(
            l10n.lifeHubFreedomSimulator,
            l10n.lifeHubFreedomSimulatorSub,
            '/life/freedom',
          ),
          row(
            l10n.lifeHubLifeJournal,
            l10n.lifeHubLifeJournalSub,
            '/life/lifestyle-journal',
          ),
          row(
            l10n.lifeHubBreathingExercises,
            l10n.lifeHubBreathingSub,
            '/life/breathing',
          ),
          row(
            l10n.lifeHubGratitudeJournal,
            l10n.lifeHubGratitudeJournalSub,
            '/life/gratitude',
          ),
          row(
            l10n.lifeHubMeditationPrograms,
            l10n.lifeHubMeditationProgramsSub,
            '/life/meditation',
            last: true,
          ),
        ]),
      ],
    );
  }

  Widget _hero(BuildContext context) {
    final date = ref.watch(todayDateProvider);
    final alignment = ref.watch(alignmentScoreProvider(date));
    final score = alignment.score ?? 0;
    final habitCount = ref.watch(habitProvider).habits.length;
    // D5 (LIFE-130): seri yalnız tercih açıkken hesaplanıp gösterilir;
    // yumuşak boşluk ve duraklatma motora verilir. L2-087: bu, kayıt
    // günlerinin genel serisidir (sağlık, eğitim, finans, günlük), alışkanlık
    // serisi değil; metin onu "kayıt serisi" diye adlandırır, alışkanlık
    // satırlarının kendi serisiyle karışmaz.
    final prefs = ref.watch(streakPreferencesProvider).value;
    String? caption;
    final money = prefs != null && prefs.enabled
        ? ref.watch(moneyDaysProvider)
        : null;
    if (prefs != null && money != null && (money.hasValue || money.hasError)) {
      final streak = StreakService.computeOverallStreak(
        moneyDays: money.hasError ? const {} : money.value?.days,
        softGap: true,
        pausedSince: prefs.pausedSince,
        pausedRanges: prefs.pausedRanges,
      ).currentStreak;
      caption = AppLocalizations.of(
        context,
      )!.lifeDashboardGoalsStreak(habitCount, streak);
    }
    final l10n = AppLocalizations.of(context)!;

    return LifeHeroCard(
      label: l10n.lifeHeroAlignmentThisMonth,
      value: '${alignment.scoreOutOfTenText} / 10',
      caption: caption,
      progress: (score / 100).clamp(0.0, 1.0),
    );
  }
}
