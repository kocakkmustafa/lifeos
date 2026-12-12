import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/health/integrations/routine_health_sync.dart';
import 'package:lifeos/features/routines/domain/routine_frequency_label.dart';
import 'package:lifeos/features/routines/routine_analytics.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_rutin.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';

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

/// `/routines/insights` — Rutin içgörüleri (tuval Egitim6). Salt okur: yalnız
/// mevcut hesaplanmış toplamlardan türeyen metinler gösterilir.
class RoutineInsightsScreen extends ConsumerWidget {
  const RoutineInsightsScreen({super.key});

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
    final s = LifeStrings.of(context);
    final async = ref.watch(routineAnalyticsProvider);
    return LifeScreenScaffold(
      title: s.insightsTitle,
      showBack: true,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: FailureDetailBlock(
              failure: appFailureFrom(e, st),
              style: LifeType.body(context),
            ),
          ),
        ),
        data: (a) {
          if (a.activeRoutines == 0) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                LifeCard(
                  child: Text(
                    l10n.routinesInsightsEmpty,
                    style: LifeType.body(context),
                  ),
                ),
                const SizedBox(height: 12),
                LifeChatLink(label: s.chatAsk),
              ],
            );
          }
          final modules = a.completionsByModule.entries.toList()
            ..sort((x, y) => y.value.compareTo(x.value));
          final consistency = a.avgConsistency30d.isFinite
              ? a.avgConsistency30d.clamp(0.0, 1.0)
              : 0.0;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              LifeHeroCard(
                label: s.insightsConsistency,
                value: s.rutinPct(consistency),
                caption: s.insightsConsistencyCaption,
                progress: consistency,
                stats: [
                  LifeHeroStat(s.insightsStatActive, '${a.activeRoutines}'),
                  LifeHeroStat(s.insightsStatLast30, '${a.last30Completions}'),
                  LifeHeroStat(s.insightsStatTotal, '${a.totalCompletions}'),
                ],
              ),
              if (a.topRoutineName != null) ...[
                const SizedBox(height: 16),
                LifeInsightCard(
                  tag: s.insightTag,
                  text: s.insightTop(a.topRoutineName!, a.topRoutineLast30),
                ),
              ],
              if (a.strongestWeekday != null) ...[
                const SizedBox(height: 16),
                LifeInsightCard(
                  tag: s.insightTag,
                  text: s.insightWeekday(
                    WeekdayLabels.short(l10n, a.strongestWeekday!),
                  ),
                ),
              ],
              if (modules.isNotEmpty) ...[
                const SizedBox(height: 16),
                LifeCard(
                  title: s.insightsModulesTitle,
                  child: Column(
                    children: [
                      for (final e in modules)
                        _ModuleRow(
                          label: _moduleLabel(l10n, e.key) ?? e.key,
                          count: e.value,
                          total: a.totalCompletions,
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              LifeCard(
                title: s.insightsHealthTitle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _HealthSyncButton(),
                    const SizedBox(height: 8),
                    Text(
                      l10n.routinesHealthSyncDescription,
                      style: LifeType.caption(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              LifeChatLink(label: s.chatAsk),
            ],
          );
        },
      ),
    );
  }
}

/// Alan satırı: ad, "N tamamlama · %X" metni ve ilerleme çubuğu. Pay metin
/// olarak da yazılır (renk/uzunluk tek başına anlam taşımaz).
class _ModuleRow extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  const _ModuleRow({
    required this.label,
    required this.count,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final share = total <= 0 ? 0.0 : count / total;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: LifeType.body(context).copyWith(fontWeight: FontWeight.w600),
          ),
          Text(
            s.insightsModuleValue(count, share),
            style: LifeType.caption(context),
          ),
          const SizedBox(height: 6),
          LifeBar(value: share),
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
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(kLifeTouchTarget, kLifeTouchTarget),
          foregroundColor: LifePalette.of(context).accentText,
        ),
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
