import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/widgets/day_summary_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/features/brain/routine_brain_sync.dart';
import 'package:lifeos/features/routines/domain/routine_frequency_label.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Provides the user's active routines from the canonical `Routines`
/// table. Async because Drift reads are awaited.
final activeRoutinesProvider = FutureProvider<List<Routine>>((ref) {
  return ref.watch(routineRepositoryProvider).listActive();
});

/// `/routines` — list of every routine the user has saved.
///
/// Top: search field + module chip row ("Hepsi / Sağlık / Yaşam / Eğitim
/// / Finans"). Below: cards. Each row shows name, module badge,
/// frequency, kind-streak indicator, with a check + delete overflow.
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

  String _moduleChipLabel(AppLocalizations l10n, String? key) {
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
        return l10n.routinesModuleAll;
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(activeRoutinesProvider);

    final l10n = AppLocalizations.of(context)!;
    return LifePageScaffold(
      topBar: LifeTopBar(leftLabel: l10n.routinesTopBarTitle),
      floatingAction: FloatingActionButton.extended(
        onPressed: () => context.push('/routines/new'),
        backgroundColor: LifePalette.of(context).accent,
        foregroundColor: LifePalette.of(context).bgPrimary,
        icon: const Icon(Icons.add, size: 18),
        label: Text(
          l10n.routinesNewFab,
          style: LifeType.body(context).copyWith(
            color: LifePalette.of(context).bgPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              l10n.miscLoadFailed(e),
              style: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).danger),
            ),
          ),
        ),
        data: (allRoutines) {
          if (allRoutines.isEmpty) return _emptyState(context);
          // Apply filters
          final routines = allRoutines.where((r) {
            if (_moduleFilter != null && r.moduleType != _moduleFilter) {
              return false;
            }
            if (_query.isNotEmpty &&
                !r.name.toLowerCase().contains(_query.toLowerCase())) {
              return false;
            }
            return true;
          }).toList();

          return RefreshIndicator(
            onRefresh: () => ref.refresh(activeRoutinesProvider.future),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              itemCount: routines.length + 1,
              itemBuilder: (ctx, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.routinesActiveHeading,
                          style: LifeType.h1(context).copyWith(fontSize: 24),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _filterCountLabel(
                            context,
                            routines.length,
                            allRoutines.length,
                          ),
                          style: LifeType.caption(context),
                        ),
                        const SizedBox(height: 14),
                        // Search
                        TextField(
                          onChanged: (v) => setState(() => _query = v),
                          decoration: InputDecoration(
                            hintText: l10n.routinesSearchHint,
                            hintStyle: LifeType.body(context).copyWith(
                              color: LifePalette.of(context).inkSecondary,
                            ),
                            prefixIcon: const Icon(Icons.search, size: 18),
                            filled: true,
                            fillColor: LifePalette.of(
                              context,
                            ).accentSoft.withValues(alpha: 0.35),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            isDense: true,
                          ),
                          style: LifeType.body(context),
                        ),
                        const SizedBox(height: 10),
                        // Module filter chips
                        SizedBox(
                          height: 36,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _moduleChipKeys.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 6),
                            itemBuilder: (_, idx) {
                              final key = _moduleChipKeys[idx];
                              final selected = _moduleFilter == key;
                              return _FilterChip(
                                label: _moduleChipLabel(l10n, key),
                                selected: selected,
                                onTap: () =>
                                    setState(() => _moduleFilter = key),
                              );
                            },
                          ),
                        ),
                        if (routines.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 28),
                            child: Center(
                              child: Text(
                                l10n.routinesNoFilterMatch,
                                style: LifeType.caption(context),
                              ),
                            ),
                          ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  );
                }
                final r = routines[i - 1];
                return _RoutineCard(
                  routine: r,
                  onTap: () => context.push('/routines/${r.id}'),
                  onComplete: () async {
                    final brainSync = ref.read(routineBrainSyncProvider);
                    final completedAt = DateTime.now();
                    await ref
                        .read(routineRepositoryProvider)
                        .markCompleted(r.id, completedAt);
                    // v2 L8.3 — çapraz-özet kartı donmasın: rutin sayısı
                    // yazımdan hemen sonra tazelenir.
                    ref.invalidate(
                      daySummaryRoutinesProvider(ref.read(todayDateProvider)),
                    );
                    // Beyin köprüsü: tamamlama beyni besler (içgörü için).
                    await brainSync.ingestCompletion(
                      routineId: r.id,
                      date: completedAt,
                    );
                    // v2 L9.2 — widget güncellemesi markCompleted'in
                    // merkezî onMutated kancasından gelir (mühür fix P1).
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text(l10n.routinesCompletedToday(r.name)),
                        duration: const Duration(milliseconds: 1600),
                      ),
                    );
                  },
                  onDelete: () async {
                    final confirmed = await _confirmDelete(context, r.name);
                    if (confirmed != true) return;
                    await ref.read(routineRepositoryProvider).softDelete(r.id);
                    await ref
                        .read(routineNotificationServiceProvider)
                        .cancel(r.id);
                    // ignore: unused_result
                    ref.refresh(activeRoutinesProvider);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text(l10n.routinesDeletedSnack(r.name)),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.repeat_outlined,
              size: 56,
              color: LifePalette.of(
                context,
              ).inkSecondary.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.routinesEmptyTitle,
              style: LifeType.h1(context).copyWith(fontSize: 20),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.routinesEmptySubtitle,
              style: LifeType.caption(context),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.push('/templates/library'),
              icon: const Icon(Icons.library_books_outlined, size: 18),
              label: Text(l10n.routinesBrowseTemplates),
              style: FilledButton.styleFrom(
                backgroundColor: LifePalette.of(context).accent,
                foregroundColor: LifePalette.of(context).bgPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _filterCountLabel(BuildContext context, int shown, int total) {
    final l10n = AppLocalizations.of(context)!;
    final base = l10n.routinesCountRegistered(total);
    if (shown == total) return l10n.routinesCountFromTemplate(base);
    return l10n.routinesCountShown(base, shown);
  }

  Future<bool?> _confirmDelete(BuildContext context, String name) {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.routinesDeleteDialogTitle),
        content: Text(l10n.routinesDeleteConfirm(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.routinesCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: LifePalette.of(context).danger,
            ),
            child: Text(l10n.routinesDelete),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? LifePalette.of(context).accent
              : LifePalette.of(context).accentSoft.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: LifeType.caption(context).copyWith(
            color: selected
                ? LifePalette.of(context).bgPrimary
                : LifePalette.of(context).inkPrimary,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _RoutineCard extends StatelessWidget {
  final Routine routine;
  final VoidCallback onTap;
  final Future<void> Function() onComplete;
  final Future<void> Function() onDelete;

  const _RoutineCard({
    required this.routine,
    required this.onTap,
    required this.onComplete,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
        decoration: BoxDecoration(
          color: LifePalette.of(context).accentSoft.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(12),
          border: routine.critical
              ? Border.all(
                  color: LifePalette.of(context).accent.withValues(alpha: 0.6),
                )
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _moduleColor(
                  context,
                  routine.moduleType,
                ).withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(
                _moduleIcon(routine.moduleType),
                size: 20,
                color: _moduleColor(context, routine.moduleType),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          routine.name,
                          style: LifeType.body(
                            context,
                          ).copyWith(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (_reminderTimeOf(routine) != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Tooltip(
                            message: l10n.routinesReminderAt(
                              _reminderTimeOf(routine)!,
                            ),
                            child: Icon(
                              Icons.alarm,
                              size: 13,
                              color: LifePalette.of(
                                context,
                              ).accent.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                      if (routine.streakType == 'flexible')
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Tooltip(
                            message: l10n.routinesGentleStreakTooltip,
                            child: Icon(
                              Icons.spa,
                              size: 14,
                              color: LifePalette.of(
                                context,
                              ).inkSecondary.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_moduleLabel(l10n, routine.moduleType)} · ${RoutineFrequency.label(l10n, routine.frequency)}',
                    style: LifeType.caption(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onComplete,
              icon: Icon(
                Icons.check_circle_outline,
                color: LifePalette.of(context).accent,
                size: 22,
              ),
              tooltip: l10n.routinesCompleteTodayTooltip,
            ),
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'delete') onDelete();
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      const Icon(Icons.delete_outline, size: 18),
                      const SizedBox(width: 10),
                      Text(l10n.routinesDelete),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String? _reminderTimeOf(Routine r) {
    try {
      final decoded = jsonDecode(r.metadataJson);
      if (decoded is Map<String, dynamic>) {
        final t = decoded['reminderTime'];
        if (t is String && t.isNotEmpty) return t;
      }
    } catch (_) {}
    return null;
  }

  static Color _moduleColor(BuildContext context, String m) {
    switch (m) {
      case 'health':
        return LifePalette.of(context).domainHealth;
      case 'education':
        return LifePalette.of(context).domainEducation;
      case 'finance':
        return LifePalette.of(context).domainFinance;
      case 'life':
      default:
        return LifePalette.of(context).domainLife;
    }
  }

  static IconData _moduleIcon(String m) {
    switch (m) {
      case 'health':
        return Icons.favorite_outline;
      case 'education':
        return Icons.menu_book_outlined;
      case 'finance':
        return Icons.savings_outlined;
      case 'life':
      default:
        return Icons.spa_outlined;
    }
  }

  static String _moduleLabel(AppLocalizations l10n, String m) {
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
}
