import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/education/domain/providers/education_today_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/finance/providers/finance_dashboard_provider.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';
import 'package:lifeos/features/lifecenter/presentation/alignment_suggestion_text.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/widgets/health_connect_card.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/home` — five life-domain rows.
///
/// Rewritten 1:1 against `Main Flow.html` → screen-home (Claude Design V2).
/// Each row is a thin notebook entry: small domain dot + label, an optional
/// AI one-liner, and mono metrics. No cards, no shadows, no glass.
///
/// Every metric below is bound to a real provider. Elements without a real
/// data source (fake sparklines, invented specifics, mock weekly series) are
/// intentionally omitted rather than fabricated.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(todayDateProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!
            .homeTopBarAreas(_formatDayMonth(context, date)),
        sync: SyncStatus.synced,
        trailing: [
          Tooltip(
            message: AppLocalizations.of(context)!.searchTitle,
            child: InkWell(
              onTap: () => context.push('/search'),
              borderRadius: BorderRadius.circular(20),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Icon(Icons.search,
                    size: 20, color: LifeTokens.inkSecondary),
              ),
            ),
          ),
          Tooltip(
            message: AppLocalizations.of(context)!
                .monthlyTitle(date.year, date.month.toString().padLeft(2, '0')),
            child: InkWell(
              onTap: () => context.push('/monthly'),
              borderRadius: BorderRadius.circular(20),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Icon(Icons.calendar_month_outlined,
                    size: 20, color: LifeTokens.inkSecondary),
              ),
            ),
          ),
          Tooltip(
            message: AppLocalizations.of(context)!.miscWeeklyTopBarLabel,
            child: InkWell(
              onTap: () => context.push('/weekly'),
              borderRadius: BorderRadius.circular(20),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Icon(Icons.auto_stories_outlined,
                    size: 20, color: LifeTokens.inkSecondary),
              ),
            ),
          ),
        ],
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          // Apple Health / Health Connect primary-feature surface (Apple 2.5.1):
          // visible on the landing screen until the user connects, then hides.
          if (!ref.watch(healthSyncProvider).connected) ...[
            const HealthConnectCard(compact: true),
            const SizedBox(height: 16),
          ],
          _buildHealthRow(context, ref, date),
          _buildFinanceRow(context, ref),
          _buildAssetsRow(context, ref),
          _buildEducationRow(context, ref, date),
          _buildLifeRow(context, ref, date),
        ],
      ),
    );
  }

  // ── Health ─────────────────────────────────────────────────────────
  Widget _buildHealthRow(BuildContext context, WidgetRef ref, DateTime date) {
    final health = ref.watch(healthAggregatesProvider(date));
    final streak =
        StreakService.computeModuleStreak(module: 'health').currentStreak;

    final metrics = <String>['${health.dietKcal} kcal'];
    if (health.sleepTstMinutes > 0) {
      metrics.add(AppLocalizations.of(context)!
          .homeMetricSleep(health.sleepHours.toStringAsFixed(1)));
    }
    if (streak > 0) {
      metrics.add(AppLocalizations.of(context)!.homeMetricStreak(streak));
    }

    return _DomainRow(
      domain: LifeDomain.health,
      label: AppLocalizations.of(context)!.homeDomainHealth,
      metrics: metrics,
      route: '/health',
    );
  }

  // ── Finance ────────────────────────────────────────────────────────
  Widget _buildFinanceRow(BuildContext context, WidgetRef ref) {
    final vmAsync = ref.watch(financeDashboardVMProvider);

    return vmAsync.when(
      loading: () => _DomainRow(
        domain: LifeDomain.finance,
        label: AppLocalizations.of(context)!.homeDomainFinance,
        metrics: const [],
        route: '/finance',
      ),
      error: (_, _) => _DomainRow(
        domain: LifeDomain.finance,
        label: AppLocalizations.of(context)!.homeDomainFinance,
        metrics: const [],
        route: '/finance',
      ),
      data: (vm) {
        // v2 L4 dürüstlük: eski satır hardcoded %0.0 "aylık değişim" ve hep
        // boş bir sparkline basıyordu (uydurma metrik). Gerçek değişim için
        // snapshot hattı yok — olmayan trend GÖSTERİLMEZ; net varlık yeter.
        return _DomainRow(
          domain: LifeDomain.finance,
          label: AppLocalizations.of(context)!.homeDomainFinance,
          metrics: [vm.formattedNetWorth],
          route: '/finance',
        );
      },
    );
  }

  // ── Assets (v2 L5) ─────────────────────────────────────────────────
  Widget _buildAssetsRow(BuildContext context, WidgetRef ref) {
    final assetsAsync = ref.watch(assetsListProvider);
    final label = AppLocalizations.of(context)!.homeDomainAssets;

    return assetsAsync.when(
      loading: () => _DomainRow(
        domain: LifeDomain.vehicle,
        label: label,
        metrics: const [],
        route: '/assets',
      ),
      error: (_, _) => _DomainRow(
        domain: LifeDomain.vehicle,
        label: label,
        metrics: const [],
        route: '/assets',
      ),
      data: (assets) {
        if (assets.isEmpty) {
          // v2 L5 dürüstlük: varlık yoksa uydurma metrik gösterilmez.
          return _DomainRow(
            domain: LifeDomain.vehicle,
            label: label,
            metrics: const [],
            route: '/assets',
          );
        }
        final dueCount = ref.watch(assetDueItemsProvider).value?.length ?? 0;
        final metrics = <String>[
          AppLocalizations.of(context)!.assetsHomeCount(assets.length),
        ];
        if (dueCount > 0) {
          metrics.add(AppLocalizations.of(context)!.assetsHomeDue(dueCount));
        }
        return _DomainRow(
          domain: LifeDomain.vehicle,
          label: label,
          metrics: metrics,
          route: '/assets',
        );
      },
    );
  }

  // ── Education ──────────────────────────────────────────────────────
  Widget _buildEducationRow(
      BuildContext context, WidgetRef ref, DateTime date) {
    final summary = ref.watch(educationSummaryProvider(date));

    final metrics = <String>[
      AppLocalizations.of(context)!.homeMetricMinutesToday(summary.totalMinutes)
    ];
    if (summary.totalTasks > 0) {
      metrics.add(AppLocalizations.of(context)!
          .homeMetricTasks(summary.completedTasks, summary.totalTasks));
    }

    return _DomainRow(
      domain: LifeDomain.education,
      label: AppLocalizations.of(context)!.homeDomainEducation,
      metrics: metrics,
      metricColors: const [null, LifeTokens.inkTertiary],
      route: '/education',
    );
  }

  // ── Life ───────────────────────────────────────────────────────────
  Widget _buildLifeRow(BuildContext context, WidgetRef ref, DateTime date) {
    final alignment = ref.watch(alignmentScoreProvider(date));
    final habitCount = ref.watch(habitProvider).habits.length;

    final metrics = <String>[
      AppLocalizations.of(context)!
          .homeMetricAlignment((alignment.score / 10).toStringAsFixed(1)),
    ];
    if (habitCount > 0) {
      metrics.add(AppLocalizations.of(context)!.homeMetricHabits(habitCount));
    }

    return _DomainRow(
      domain: LifeDomain.life,
      label: AppLocalizations.of(context)!.homeDomainLife,
      aiLine: alignment.suggestion.isNotEmpty
          ? '"${alignmentSuggestionText(AppLocalizations.of(context)!, alignment.suggestion)}"'
          : null,
      metrics: metrics,
      route: '/life-dashboard',
      isLast: true,
    );
  }

}

// ── Locale-aware day · month formatter ────────────────────────────────
//
// e.g. DateTime(2025, 4, 29) → "29 Nis" (tr) / "Apr 29" (en) / "29 Apr" (de) …
// Uses intl DateFormat.MMMd with the active locale so the month abbreviation
// is rendered in the user's language instead of a hardcoded Turkish array.
String _formatDayMonth(BuildContext context, DateTime d) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.MMMd(locale).format(d);
}

class _DomainRow extends StatelessWidget {
  final LifeDomain domain;
  final String label;
  final String? aiLine;
  final List<String> metrics;
  final List<Color?>? metricColors;
  final bool isLast;
  final String route;

  const _DomainRow({
    required this.domain,
    required this.label,
    required this.metrics,
    required this.route,
    this.aiLine,
    this.metricColors,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push(route),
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
              ],
            ),
            if (aiLine != null) ...[
              const SizedBox(height: 8),
              Text(
                aiLine!,
                style: LifeType.aiVoice(context).copyWith(fontSize: 16),
              ),
            ],
            if (metrics.isNotEmpty) ...[
              const SizedBox(height: 8),
              _MetricsLine(metrics: metrics, colors: metricColors),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetricsLine extends StatelessWidget {
  final List<String> metrics;
  final List<Color?>? colors;
  const _MetricsLine({required this.metrics, this.colors});

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    for (var i = 0; i < metrics.length; i++) {
      spans.add(TextSpan(
        text: metrics[i],
        style: LifeType.numInline(context).copyWith(
          fontSize: 13,
          color: colors != null && i < colors!.length && colors![i] != null
              ? colors![i]
              : LifeTokens.inkPrimary,
        ),
      ));
      if (i < metrics.length - 1) {
        spans.add(TextSpan(
          text: '  ·  ',
          style: LifeType.caption(context).copyWith(
            color: LifeTokens.inkTertiary,
            fontSize: 13,
          ),
        ));
      }
    }
    return Text.rich(TextSpan(children: spans));
  }
}
