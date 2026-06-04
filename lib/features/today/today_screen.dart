import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/features/education/domain/providers/education_today_providers.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';
import 'package:lifeos/features/routines/widgets/today_routines_section.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/features/brain/presentation/cycle_tracking.dart';
import 'package:lifeos/features/brain/presentation/mood_checkin.dart';
import 'package:lifeos/features/vehicle/models/vehicle_model.dart';
import 'package:lifeos/features/vehicle/providers/vehicle_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/today` — the heart screen of LifeOS.
///
/// Layout (Claude Design V2): greeting · AI coach line · mood check-in ·
/// cycle section · today's routines · 5 domain rows · quick-add chips ·
/// journal · Z-Raporu CTA. Every value is sourced from a real provider;
/// elements without a real data source are intentionally omitted.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  final _journalCtrl = TextEditingController();

  @override
  void dispose() {
    _journalCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(todayDateProvider);
    final health = ref.watch(healthAggregatesProvider(date));
    final finance = ref.watch(financeSummaryProvider(date));
    final education = ref.watch(educationSummaryProvider(date));
    final alignment = ref.watch(alignmentScoreProvider(date));
    final vehicles = ref.watch(vehicleProvider);

    final streak = StreakService.computeOverallStreak();
    final coachLine = alignment.suggestion.trim();

    final l10n = AppLocalizations.of(context)!;

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: _turkishDate(context, date),
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'today'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          _greeting(context, streakDays: streak.currentStreak),
          const SizedBox(height: LifeTokens.space5),
          if (coachLine.isNotEmpty) ...[
            AiCard(roleTag: 'KOÇ', body: coachLine),
            const SizedBox(height: LifeTokens.space6),
          ],
          const MoodCheckInCard(),
          const SizedBox(height: LifeTokens.space6),
          // Opt-in olmadıkça kendini gizler (SizedBox.shrink); profil varsa faz
          // kartını, kapı Ayarlar'dan açıldıysa opt-in/formu gösterir.
          const CycleSection(),
          const TodayRoutinesSection(),
          const SizedBox(height: LifeTokens.space6),
          Text(l10n.todaySectionDomains, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _domainRow(
            context,
            domain: LifeDomain.health,
            label: l10n.todayDomainHealth,
            metrics: _healthMetrics(context, health),
            onTap: () => context.push('/health'),
          ),
          _domainRow(
            context,
            domain: LifeDomain.finance,
            label: l10n.todayDomainFinance,
            metrics: [l10n.todayFinanceDailyNet(_signedTry(finance.dailyNet))],
            metricColors: [
              finance.dailyNet > 0 ? LifeTokens.success : null,
            ],
            onTap: () => context.push('/finance'),
          ),
          _domainRow(
            context,
            domain: LifeDomain.education,
            label: l10n.todayDomainEducation,
            metrics: [
              l10n.todayEducationTasksPending(
                  education.totalTasks - education.completedTasks),
            ],
            metricColors: const [LifeTokens.inkTertiary],
            onTap: () => context.push('/education'),
          ),
          _domainRow(
            context,
            domain: LifeDomain.life,
            label: l10n.todayDomainLife,
            metrics: [l10n.todayLifeAlignment((alignment.score / 10).round())],
            onTap: () => context.push('/life-dashboard'),
          ),
          _domainRow(
            context,
            domain: LifeDomain.vehicle,
            label: l10n.todayDomainVehicle,
            metrics: _vehicleMetrics(context, vehicles),
            isLast: true,
            onTap: () => context.push('/vehicle'),
          ),
          const SizedBox(height: LifeTokens.space6),
          Text(l10n.todaySectionQuickAdd, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _quickChips(context),
          const SizedBox(height: LifeTokens.space6),
          Text(l10n.todaySectionJournal, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _journal(context),
          const SizedBox(height: LifeTokens.space6),
          _zReportCta(context),
        ],
      ),
    );
  }

  // ── Turkish date label ────────────────────────────────────────────
  String _turkishDate(BuildContext context, DateTime date) {
    final l10n = AppLocalizations.of(context)!;
    final months = [
      l10n.todayMonthJanuary,
      l10n.todayMonthFebruary,
      l10n.todayMonthMarch,
      l10n.todayMonthApril,
      l10n.todayMonthMay,
      l10n.todayMonthJune,
      l10n.todayMonthJuly,
      l10n.todayMonthAugust,
      l10n.todayMonthSeptember,
      l10n.todayMonthOctober,
      l10n.todayMonthNovember,
      l10n.todayMonthDecember,
    ];
    final weekdays = [
      l10n.todayWeekdayMonday,
      l10n.todayWeekdayTuesday,
      l10n.todayWeekdayWednesday,
      l10n.todayWeekdayThursday,
      l10n.todayWeekdayFriday,
      l10n.todayWeekdaySaturday,
      l10n.todayWeekdaySunday,
    ];
    final month = months[date.month - 1];
    final weekday = weekdays[date.weekday - 1];
    return '${date.day} $month · $weekday';
  }

  // ── Domain metric builders ────────────────────────────────────────
  List<String> _healthMetrics(BuildContext context, HealthAggregates health) {
    final metrics = <String>['${health.dietKcal} kcal'];
    final totalMin = health.sleepTstMinutes.round();
    if (totalMin > 0) {
      final h = totalMin ~/ 60;
      final m = totalMin % 60;
      metrics.add(AppLocalizations.of(context)!.todayHealthSleepMetric(h, m));
    }
    return metrics;
  }

  List<String> _vehicleMetrics(BuildContext context, List<Vehicle> vehicles) {
    final l10n = AppLocalizations.of(context)!;
    if (vehicles.isEmpty) return [l10n.todayVehicleNoneAdded];
    final v = vehicles.first;
    final metrics = <String>['${v.mileage.round()} km'];
    final service = v.nextServiceDate;
    if (service != null) {
      metrics.add(l10n.todayVehicleService(_turkishDate(context, service)));
    }
    return metrics;
  }

  String _signedTry(double value) {
    final sign = value > 0 ? '+' : (value < 0 ? '-' : '');
    return '$sign₺${value.abs().round()}';
  }

  // ── Greeting ──────────────────────────────────────────────────────
  Widget _greeting(BuildContext context, {required int streakDays}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text('${_timeGreeting(context)}.', style: LifeType.hero(context)),
        ),
        if (streakDays > 0) ...[
          const SizedBox(width: LifeTokens.space3),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: _streakChip(context, days: streakDays),
          ),
        ],
      ],
    );
  }

  String _timeGreeting(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return l10n.todayGreetingMorning;
    if (hour >= 12 && hour < 18) return l10n.todayGreetingAfternoon;
    if (hour >= 18 && hour < 22) return l10n.todayGreetingEvening;
    return l10n.todayGreetingNight;
  }

  Widget _streakChip(BuildContext context, {required int days}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: LifeTokens.accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(AppLocalizations.of(context)!.todayStreakDays(days),
              style: LifeType.caption(context).copyWith(fontSize: 12)),
        ],
      ),
    );
  }

  // ── Domain row ────────────────────────────────────────────────────
  Widget _domainRow(
    BuildContext context, {
    required LifeDomain domain,
    required String label,
    required List<String> metrics,
    List<Color?>? metricColors,
    bool pending = false,
    bool isLast = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 22),
        decoration: BoxDecoration(
          border: Border(
            top: const BorderSide(color: LifeTokens.line),
            bottom: isLast
                ? const BorderSide(color: LifeTokens.line)
                : BorderSide.none,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                DomainDot(domain: domain, size: 7),
                const SizedBox(width: 8),
                Text(
                  label.toUpperCase(),
                  style: LifeType.sectionLabel(context),
                ),
                const Spacer(),
                if (pending)
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: LifeTokens.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            _metricsLine(context, metrics, metricColors),
          ],
        ),
      ),
    );
  }

  Widget _metricsLine(
    BuildContext context,
    List<String> metrics,
    List<Color?>? colors,
  ) {
    final parts = <InlineSpan>[];
    for (var i = 0; i < metrics.length; i++) {
      parts.add(
        TextSpan(
          text: metrics[i],
          style: LifeType.numInline(context).copyWith(
            fontSize: 13,
            color: colors != null && i < colors.length && colors[i] != null
                ? colors[i]
                : LifeTokens.inkPrimary,
          ),
        ),
      );
      if (i < metrics.length - 1) {
        parts.add(
          TextSpan(
            text: '  ·  ',
            style: LifeType.caption(context).copyWith(
              color: LifeTokens.inkTertiary,
              fontSize: 13,
            ),
          ),
        );
      }
    }
    return Text.rich(TextSpan(children: parts));
  }

  // ── Quick chips ───────────────────────────────────────────────────
  Widget _quickChips(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = [
      l10n.todayQuickChipWeight,
      l10n.todayQuickChipMeal,
      l10n.todayQuickChipTransaction,
      l10n.todayQuickChipPomodoro,
      l10n.todayQuickChipMood,
      l10n.todayQuickChipKm,
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: items
            .map(
              (label) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChipAtom(
                  label: label,
                  onTap: () => context.push('/quick-add'),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  // ── Journal ───────────────────────────────────────────────────────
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
              hintText: AppLocalizations.of(context)!.todayJournalHint,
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
                AppLocalizations.of(context)!.todayJournalSave,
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

  Future<void> _saveJournal() async {
    final text = _journalCtrl.text.trim();
    if (text.isEmpty) return;

    final firstLine = text.split('\n').first.trim();
    final title = firstLine.isEmpty
        ? AppLocalizations.of(context)!.todayJournalDefaultTitle
        : firstLine;

    try {
      await ref.read(journalProvider.notifier).addEntry(
            JournalEntry.create(
              date: DateTime.now(),
              title: title,
              content: text,
            ),
          );
    } catch (_) {
      // Save failed — keep the user's text so nothing is lost, surface an error.
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.miscErrorStateTitle)),
      );
      return;
    }

    if (!mounted) return;
    _journalCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.todaySaved)),
    );
  }

  // ── Z-Raporu CTA ──────────────────────────────────────────────────
  Widget _zReportCta(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: LifeTokens.bgElevated,
        border: Border.all(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.todayZReportTitle,
                  style: LifeType.h2(context).copyWith(fontSize: 16),
                ),
                const SizedBox(height: 2),
                Text(
                  AppLocalizations.of(context)!.todayZReportSubtitle,
                  style: LifeType.caption(context).copyWith(
                    fontSize: 12,
                    color: LifeTokens.inkTertiary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: LifeTokens.space3),
          LifeButton.accent(
            label: AppLocalizations.of(context)!.todayZReportStart,
            onPressed: () => context.push('/z-raporu'),
          ),
        ],
      ),
    );
  }
}
