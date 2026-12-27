import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';

import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/widgets/day_summary_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/brain/routine_brain_sync.dart';
import 'package:lifeos/features/routines/domain/routine_frequency_label.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_rutin.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';

/// Provides the user's active routines from the canonical `Routines`
/// table. Async because Drift reads are awaited.
final activeRoutinesProvider = FutureProvider<List<Routine>>((ref) {
  return ref.watch(routineRepositoryProvider).listActive();
});

/// Bir rutinin liste satırı için türetilmiş bugünkü durum ve son 7 gün sayısı.
class RoutineListItem {
  final Routine routine;
  final bool doneToday;

  /// Son 7 günde (bugün dahil) tamamlanan farklı gün sayısı, 0..7.
  final int last7;
  const RoutineListItem({
    required this.routine,
    required this.doneToday,
    required this.last7,
  });

  double get last7Fraction => last7 / 7;
}

String _dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Aktif rutinler + kayıtlarından türetilen bugün/7 gün durumu. Yalnız okur.
final routineListItemsProvider =
    FutureProvider.autoDispose<List<RoutineListItem>>((ref) async {
      ref.watch(appDayProvider);
      final routines = await ref.watch(activeRoutinesProvider.future);
      final repo = ref.watch(routineRepositoryProvider);
      final now = DateTime.now();
      final todayKey = _dayKey(now);
      final window = <String>{
        for (var i = 0; i < 7; i++) _dayKey(now.subtract(Duration(days: i))),
      };
      final out = <RoutineListItem>[];
      for (final r in routines) {
        final logs = await repo.logsForRoutine(r.id, days: 8);
        final done = logs.where((l) => l.completed).map((l) => l.date).toSet();
        out.add(
          RoutineListItem(
            routine: r,
            doneToday: done.contains(todayKey),
            last7: done.where(window.contains).length,
          ),
        );
      }
      return out;
    });

/// `/routines` — Rutinlerim (tuval Egitim5). Salt okur liste: rutin kurma,
/// düzenleme ve silme ekranda yoktur. Kalan eylem: günlük "tamam" işareti,
/// arama ve alan süzgeci.
class RoutinesListScreen extends ConsumerStatefulWidget {
  const RoutinesListScreen({super.key});

  @override
  ConsumerState<RoutinesListScreen> createState() => _RoutinesListScreenState();
}

class _RoutinesListScreenState extends ConsumerState<RoutinesListScreen> {
  String _query = '';
  String? _moduleFilter; // null = all

  static const _moduleChipKeys = <String?>[
    null,
    'health',
    'life',
    'education',
    'finance',
  ];

  String _moduleChipLabel(AppLocalizations l10n, String? key) =>
      key == null ? l10n.routinesModuleAll : _moduleLabel(l10n, key);

  Future<void> _complete(Routine r) async {
    final l10n = AppLocalizations.of(context)!;
    final brainSync = ref.read(routineBrainSyncProvider);
    final completedAt = DateTime.now();
    await ref.read(routineRepositoryProvider).markCompleted(r.id, completedAt);
    // v2 L8.3 — çapraz-özet kartı donmasın: rutin sayısı yazımdan hemen
    // sonra tazelenir.
    ref.invalidate(daySummaryRoutinesProvider(ref.read(todayDateProvider)));
    ref.invalidate(routineListItemsProvider);
    // Beyin köprüsü: tamamlama beyni besler (içgörü için).
    await brainSync.ingestCompletion(routineId: r.id, date: completedAt);
    // v2 L9.2 — widget güncellemesi markCompleted'in merkezî onMutated
    // kancasından gelir (mühür fix P1).
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(l10n.routinesCompletedToday(r.name)),
        duration: const Duration(milliseconds: 1600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(routineListItemsProvider);
    return LifeScreenScaffold(
      title: s.routinesTitle,
      showBack: true,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: FailureDetailBlock(
              failure: appFailureFrom(e, st),
              style: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).danger),
            ),
          ),
        ),
        data: (all) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(activeRoutinesProvider);
            ref.invalidate(routineListItemsProvider);
            await ref.read(routineListItemsProvider.future);
          },
          child: _body(context, s, l10n, all),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    LifeStrings s,
    AppLocalizations l10n,
    List<RoutineListItem> all,
  ) {
    final items = all.where((i) {
      final r = i.routine;
      if (_moduleFilter != null && r.moduleType != _moduleFilter) return false;
      if (_query.isNotEmpty &&
          !r.name.toLowerCase().contains(_query.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();
    final doneCount = all.where((i) => i.doneToday).length;
    final p = LifePalette.of(context);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        if (all.isEmpty) ...[
          LifeCard(
            title: s.routinesEmptyTitle,
            child: Text(s.routinesEmptyBody, style: LifeType.body(context)),
          ),
        ] else ...[
          LifeHeroCard(
            label: s.routinesTodayLabel,
            value: '$doneCount / ${all.length}',
            caption: s.routinesTodayCaption,
            progress: all.isEmpty ? null : doneCount / all.length,
          ),
          const SizedBox(height: 16),
          TextField(
            onChanged: (v) => setState(() => _query = v),
            style: LifeType.body(context),
            decoration: InputDecoration(
              hintText: l10n.routinesSearchHint,
              hintStyle: LifeType.body(context).copyWith(color: p.inkSecondary),
              prefixIcon: Icon(Icons.search, size: 20, color: p.inkSecondary),
              filled: true,
              fillColor: p.glassCard,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
                borderSide: BorderSide(color: p.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
                borderSide: BorderSide(color: p.line),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
              constraints: const BoxConstraints(minHeight: kLifeTouchTarget),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final key in _moduleChipKeys)
                LifeChip(
                  label: _moduleChipLabel(l10n, key),
                  selected: _moduleFilter == key,
                  onTap: () => setState(() => _moduleFilter = key),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  l10n.routinesNoFilterMatch,
                  style: LifeType.caption(context),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (var i = 0; i < items.length; i++)
                    _RoutineRow(
                      item: items[i],
                      divider: i != items.length - 1,
                      onTap: () =>
                          context.push('/routines/${items[i].routine.id}'),
                      onComplete: () => _complete(items[i].routine),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          LifeCard(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: LifeRow(
              title: s.routinesInsightsLink,
              divider: false,
              onTap: () => context.push('/routines/insights'),
            ),
          ),
        ],
        const SizedBox(height: 12),
        LifeChatLink(label: s.chatAsk),
      ],
    );
  }
}

class _RoutineRow extends StatelessWidget {
  final RoutineListItem item;
  final bool divider;
  final VoidCallback onTap;
  final Future<void> Function() onComplete;

  const _RoutineRow({
    required this.item,
    required this.divider,
    required this.onTap,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final r = item.routine;
    final status = item.doneToday ? s.routineDoneToday : s.routineWaitingToday;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: LifeRow.minHeight),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.name,
                        style: LifeType.body(
                          context,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${_moduleLabel(l10n, r.moduleType)} · ${RoutineFrequency.label(l10n, r.frequency)}',
                        style: LifeType.caption(context),
                      ),
                      Text(
                        '$status · ${s.routineLast7(item.last7Fraction)}',
                        style: LifeType.caption(context).copyWith(
                          color: item.doneToday ? p.accentText : null,
                          fontWeight: item.doneToday
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: item.doneToday ? null : onComplete,
              constraints: const BoxConstraints(
                minWidth: kLifeTouchTarget,
                minHeight: kLifeTouchTarget,
              ),
              tooltip: item.doneToday
                  ? s.routineMarkedDone
                  : s.routineMarkDoneFor(r.name),
              icon: Icon(
                item.doneToday
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 26,
                color: item.doneToday ? p.accentText : p.inkSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _moduleLabel(AppLocalizations l10n, String m) {
  switch (m) {
    case 'health':
      return l10n.routinesModuleHealth;
    case 'education':
      return l10n.routinesModuleEducation;
    case 'finance':
      return l10n.routinesModuleFinance;
    case 'life':
    default:
      return l10n.routinesModuleLife;
  }
}
