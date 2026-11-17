import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/domain/compute/asset_reminders.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/education/domain/providers/education_today_providers.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/widgets/hydration_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Session UI state survives a detail pop or leaving/reopening the Today tab.
final selectedTodayDomainProvider = StateProvider<LifeDomain>(
  (ref) => LifeDomain.health,
);
const todayDomains = [
  LifeDomain.health,
  LifeDomain.finance,
  LifeDomain.vehicle,
  LifeDomain.education,
  LifeDomain.life,
];

String todayDomainLabel(AppLocalizations l10n, LifeDomain domain) =>
    switch (domain) {
      LifeDomain.health => l10n.homeDomainHealth,
      LifeDomain.finance => l10n.homeDomainFinance,
      LifeDomain.vehicle => l10n.homeDomainAssets,
      LifeDomain.education => l10n.homeDomainEducation,
      LifeDomain.life => l10n.homeDomainLife,
    };
String todayDomainRoute(LifeDomain domain) => switch (domain) {
  LifeDomain.health => '/health',
  LifeDomain.finance => '/finance',
  LifeDomain.vehicle => '/assets',
  LifeDomain.education => '/education',
  LifeDomain.life => '/life-dashboard',
};

class TodayDomainHeader extends ConsumerWidget {
  final VoidCallback onJournalFocus;
  const TodayDomainHeader({super.key, required this.onJournalFocus});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedTodayDomainProvider);
    final l10n = AppLocalizations.of(context)!;
    final label = todayDomainLabel(l10n, selected);
    void add() {
      switch (selected) {
        case LifeDomain.health:
          context.push('/today/health/hydration');
        case LifeDomain.finance:
          context.push('/finance/quick-entry');
        case LifeDomain.vehicle:
          context.push('/assets/new');
        case LifeDomain.education:
          context.push('/education/pomodoro');
        case LifeDomain.life:
          onJournalFocus();
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l10n.todayTabToday, style: LifeType.hero(context)),
            ),
            const SizedBox(width: 12),
            LifeGlass(
              level: GlassLevel.control,
              padding: EdgeInsets.zero,
              borderRadius: BorderRadius.circular(16),
              child: IconButton(
                tooltip: l10n.v6AddRecord(label),
                onPressed: add,
                icon: Icon(Icons.add, color: LifePalette.of(context).accent),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, box) {
            final large = MediaQuery.textScalerOf(context).scale(13) > 16;
            final columns = large || box.maxWidth < 310 ? 2 : 3;
            final width = (box.maxWidth - 8 * (columns - 1)) / columns;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < todayDomains.length; i++)
                  SizedBox(
                    width: i == 4 && columns == 2
                        ? box.maxWidth
                        : columns == 3 && i >= 3
                        ? (box.maxWidth - 8) / 2
                        : width,
                    child: Semantics(
                      button: true,
                      selected: selected == todayDomains[i],
                      label: todayDomainLabel(l10n, todayDomains[i]),
                      excludeSemantics: true,
                      onTap: () =>
                          ref.read(selectedTodayDomainProvider.notifier).state =
                              todayDomains[i],
                      child: LifeGlass(
                        level: GlassLevel.control,
                        selected: selected == todayDomains[i],
                        borderRadius: BorderRadius.circular(14),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        onTap: () =>
                            ref
                                    .read(selectedTodayDomainProvider.notifier)
                                    .state =
                                todayDomains[i],
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 28),
                          child: Center(
                            child: Text(
                              todayDomainLabel(l10n, todayDomains[i]),
                              textAlign: TextAlign.center,
                              style: LifeType.body(context).copyWith(
                                fontSize: 13,
                                height: 1.35,
                                fontWeight: selected == todayDomains[i]
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: selected == todayDomains[i]
                                    ? LifePalette.of(context).accent
                                    : LifePalette.of(context).inkSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class TodayDomainPanel extends ConsumerWidget {
  final DateTime date;
  final VoidCallback onJournalFocus;
  const TodayDomainPanel({
    super.key,
    required this.date,
    required this.onJournalFocus,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedTodayDomainProvider);
    final l10n = AppLocalizations.of(context)!;
    final cards = <Widget>[];
    Widget tile(String title, String value, VoidCallback tap, {String? note}) =>
        DomainMetricCard(title: title, value: value, note: note, onTap: tap);
    VoidCallback route(String path) =>
        () => context.push(path);
    Widget asyncTile<T>(
      String title,
      AsyncValue<T> value,
      String Function(T) describe,
      String path,
      VoidCallback retry,
    ) => value.when(
      loading: () => tile(title, l10n.loading, route(path)),
      error: (_, _) => DomainMetricCard(
        title: title,
        value: l10n.v6RecordsUnavailable,
        note: l10n.retry,
        onTap: retry,
      ),
      data: (data) => tile(title, describe(data), route(path)),
    );
    switch (selected) {
      case LifeDomain.health:
        final entries = ref.watch(healthEntriesProvider(date));
        final health = ref.watch(healthAggregatesProvider(date));
        final hasSleep = entries.any(
          (e) => e.trackerType == TrackerTypes.sleepTstMin,
        );
        final minutes = health.sleepTstMinutes.round();
        cards.add(const HydrationCard());
        cards.add(
          tile(
            l10n.sleep,
            hasSleep
                ? l10n.unitHoursMinutesShort(
                    '${minutes ~/ 60}',
                    '${minutes % 60}',
                  )
                : l10n.healthEmptySleep,
            route('/today/health/sleep'),
            note: hasSleep ? l10n.v6TodayRecords : null,
          ),
        );
      case LifeDomain.finance:
        cards.add(
          asyncTile(
            l10n.v6TodayRecords,
            ref.watch(todayTransactionsProvider),
            (rows) => rows.isEmpty
                ? l10n.financeTodayNoTransactions
                : l10n.todayHydrationRecordCount(rows.length),
            '/finance',
            () => ref.invalidate(todayTransactionsProvider),
          ),
        );
        cards.add(
          tile(
            l10n.financePillBudget,
            l10n.v6OpenArea(l10n.homeDomainFinance),
            route('/finance/budget'),
          ),
        );
      case LifeDomain.vehicle:
        cards.add(
          asyncTile(
            l10n.v6Inventory,
            ref.watch(assetsListProvider),
            (rows) => rows.isEmpty
                ? l10n.v6NoRecords
                : l10n.assetsHomeCount(rows.length),
            '/assets',
            () => ref.invalidate(assetsListProvider),
          ),
        );
        cards.add(
          asyncTile(
            l10n.v6Pending,
            ref.watch(assetDueItemsProvider),
            (rows) => l10n.assetsHomeDue(
              rows.where((r) => r.status == AssetDueStatus.due).length,
            ),
            '/assets',
            () => ref.invalidate(assetDueItemsProvider),
          ),
        );
      case LifeDomain.education:
        cards.add(
          asyncTile(
            l10n.v6Study,
            ref.watch(todayStudyLogsProvider),
            (rows) => rows.isEmpty
                ? l10n.educationEmptyToday
                : l10n.homeMetricMinutesToday(
                    rows.fold<int>(0, (sum, row) => sum + row.minutesStudied),
                  ),
            '/education/pomodoro',
            () => ref.invalidate(todayStudyLogsProvider),
          ),
        );
        final summary = ref.watch(educationSummaryProvider(date));
        cards.add(
          tile(
            l10n.v6Tasks,
            summary.totalTasks == 0
                ? l10n.v6NoRecords
                : l10n.homeMetricTasks(
                    summary.completedTasks,
                    summary.totalTasks,
                  ),
            route('/education'),
          ),
        );
      case LifeDomain.life:
        final journal = ref.watch(journalProvider);
        final count = journal.entries
            .where((entry) => DateUtils.isSameDay(entry.date, date))
            .length;
        cards.add(
          tile(
            l10n.todaySectionJournal,
            journal.isLoading
                ? l10n.loading
                : journal.error != null
                ? l10n.v6RecordsUnavailable
                : count == 0
                ? l10n.v6NoRecords
                : l10n.todayHydrationRecordCount(count),
            onJournalFocus,
            note: l10n.v6JournalFocus,
          ),
        );
        cards.add(
          tile(
            l10n.routinesTodaySectionLabel,
            l10n.v6DailyFlow,
            route('/routines'),
          ),
        );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            final single =
                box.maxWidth < 330 ||
                MediaQuery.textScalerOf(context).scale(15) > 18;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final card in cards)
                  SizedBox(
                    width: single ? box.maxWidth : (box.maxWidth - 10) / 2,
                    child: card,
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: route(todayDomainRoute(selected)),
            child: Text(l10n.v6OpenArea(todayDomainLabel(l10n, selected))),
          ),
        ),
      ],
    );
  }
}

class DomainMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String? note;
  final VoidCallback onTap;
  const DomainMetricCard({
    super.key,
    required this.title,
    required this.value,
    this.note,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => LifeGlass(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 150),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: LifeType.body(context).copyWith(
                    fontWeight: FontWeight.w600,
                    color: LifePalette.of(context).accent,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: LifePalette.of(context).inkTertiary,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            value,
            style: LifeType.body(
              context,
            ).copyWith(fontSize: 19, fontWeight: FontWeight.w500),
          ),
          if (note != null) ...[
            const SizedBox(height: 14),
            Text(note!, style: LifeType.caption(context)),
          ],
        ],
      ),
    ),
  );
}
