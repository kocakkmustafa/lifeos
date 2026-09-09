import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/health/integrations/routine_health_sync.dart';
import 'package:lifeos/features/routines/routine_analytics.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/features/routines/domain/routine_frequency_label.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Loads every active routine + its completion logs and folds them into the
/// pure [computeRoutineAnalytics] aggregate.
final routineAnalyticsProvider = FutureProvider<RoutineAnalytics>((ref) async {
  final repo = ref.watch(routineRepositoryProvider);
  final routines = await repo.listActive();
  final inputs = <RoutineAnalyticsInput>[];
  for (final r in routines) {
    final logs = await repo.logsForRoutine(r.id);
    inputs.add(
      RoutineAnalyticsInput(
        name: r.name,
        moduleType: r.moduleType,
        completedDates: logs
            .where((l) => l.completed)
            .map((l) => l.date)
            .toList(),
      ),
    );
  }
  return computeRoutineAnalytics(inputs);
});

/// `/routines/insights` — aggregate, multi-routine analytics (Habitify-parity):
/// totals, 30-day consistency, the most-consistent routine, strongest weekday,
/// and a per-module breakdown.
class RoutineInsightsScreen extends ConsumerWidget {
  const RoutineInsightsScreen({super.key});

  /// Localized display label for a stable module key (lookup stays on the
  /// key; only the rendered text is localized). Unknown keys fall through to
  /// the raw key at the call site.
  static String? _moduleLabel(AppLocalizations l10n, String key) {
    switch (key) {
      case 'health':
        return l10n.routinesModuleHealth;
      case 'life':
        return l10n.routinesModuleLife;
      case 'education':
        return l10n.routinesModuleEducation;
      case 'finance':
        return l10n.routinesModuleFinance;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(routineAnalyticsProvider);
    return LifePageScaffold(
      topBar: LifeTopBar(leftLabel: l10n.routinesInsightsTopBar),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              l10n.miscLoadFailed(e),
              style: LifeType.body(context),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (a) {
          if (a.activeRoutines == 0) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  l10n.routinesInsightsEmpty,
                  style: LifeType.body(context),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          final modules = a.completionsByModule.entries.toList()
            ..sort((x, y) => y.value.compareTo(x.value));
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              Text(
                l10n.routinesInsightsHeading,
                style: LifeType.h1(context).copyWith(fontSize: 24),
              ),
              const SizedBox(height: LifeTokens.space5),
              Row(
                children: [
                  _stat(
                    context,
                    l10n.routinesStatActive,
                    '${a.activeRoutines}',
                  ),
                  const SizedBox(width: 12),
                  _stat(
                    context,
                    l10n.routinesStatTotalCompletions,
                    '${a.totalCompletions}',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _stat(
                    context,
                    l10n.routinesStatLast30,
                    '${a.last30Completions}',
                  ),
                  const SizedBox(width: 12),
                  _stat(
                    context,
                    l10n.routinesStatConsistency,
                    l10n.weeklyValuePercent(
                      (a.avgConsistency30d * 100).round(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: LifeTokens.space6),
              if (a.topRoutineName != null)
                _insightRow(
                  context,
                  Icons.emoji_events_outlined,
                  l10n.routinesInsightMostConsistent,
                  l10n.routinesInsightTopRoutine(
                    a.topRoutineName!,
                    a.topRoutineLast30,
                  ),
                ),
              if (a.strongestWeekday != null)
                _insightRow(
                  context,
                  Icons.calendar_today_outlined,
                  l10n.routinesInsightStrongestWeekday,
                  WeekdayLabels.short(l10n, a.strongestWeekday!),
                ),
              const SizedBox(height: LifeTokens.space6),
              if (modules.isNotEmpty) ...[
                Text(
                  l10n.routinesModuleBreakdownLabel,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: 8),
                for (final e in modules)
                  _moduleBar(
                    context,
                    _moduleLabel(l10n, e.key) ?? e.key,
                    e.value,
                    a.totalCompletions,
                  ),
              ],
              const SizedBox(height: LifeTokens.space6),
              Text(
                l10n.routinesHealthSectionLabel,
                style: LifeType.sectionLabel(context),
              ),
              const SizedBox(height: 8),
              const _HealthSyncButton(),
              const SizedBox(height: 8),
              Text(
                l10n.routinesHealthSyncDescription,
                style: LifeType.caption(context),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _stat(BuildContext c, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LifePalette.of(c).bgInset,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(color: LifePalette.of(c).line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: LifeType.numLarge(c).copyWith(fontSize: 24)),
            const SizedBox(height: 2),
            Text(label, style: LifeType.caption(c)),
          ],
        ),
      ),
    );
  }

  Widget _insightRow(
    BuildContext c,
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: LifePalette.of(c).accent),
          const SizedBox(width: 10),
          Text('$label: ', style: LifeType.caption(c)),
          Expanded(
            child: Text(
              value,
              style: LifeType.body(
                c,
              ).copyWith(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _moduleBar(BuildContext c, String label, int value, int total) {
    final frac = total == 0 ? 0.0 : value / total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: LifeType.caption(c))),
              Text('$value', style: LifeType.numCaption(c)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: frac,
              minHeight: 6,
              backgroundColor: LifePalette.of(c).bgInset,
              color: LifePalette.of(c).accent,
            ),
          ),
        ],
      ),
    );
  }
}

/// One-tap "read Apple Health / Health Connect and auto-complete matching
/// routines" action. Owns its own busy state + feedback. Gracefully reports
/// when no platform health data is available (simulator / permission denied).
class _HealthSyncButton extends ConsumerStatefulWidget {
  const _HealthSyncButton();

  @override
  ConsumerState<_HealthSyncButton> createState() => _HealthSyncButtonState();
}

class _HealthSyncButtonState extends ConsumerState<_HealthSyncButton> {
  bool _busy = false;

  Future<void> _sync() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    var completed = 0;
    var failed = false;
    try {
      completed = await ref.read(routineHealthSyncProvider).syncToday();
    } catch (_) {
      failed = true;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    ref.invalidate(routineAnalyticsProvider);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          failed
              ? l10n.routinesHealthSyncFailed
              : completed > 0
              ? l10n.routinesHealthSyncCompleted(completed)
              : l10n.routinesHealthSyncNoMatch,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _busy ? null : _sync,
        icon: _busy
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.favorite_outline, size: 18),
        label: Text(
          _busy ? l10n.routinesHealthSyncBusy : l10n.routinesHealthSyncButton,
        ),
      ),
    );
  }
}
