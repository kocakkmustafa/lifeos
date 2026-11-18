import 'package:lifeos/shared/design/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/tracker_erasure_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/features/archive_center/presentation/archive_center_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_ben_d.dart';

class ArchiveCenterScreen extends ConsumerStatefulWidget {
  const ArchiveCenterScreen({super.key});

  @override
  ConsumerState<ArchiveCenterScreen> createState() =>
      _ArchiveCenterScreenState();
}

class _ArchiveCenterScreenState extends ConsumerState<ArchiveCenterScreen> {
  final _searchController = TextEditingController();
  bool _erasing = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ref.watch(appRefreshProvider);
    final archived = ref.watch(filteredArchivedCategoriesProvider);
    final selectionState = ref.watch(archiveCenterControllerProvider);
    final controller = ref.read(archiveCenterControllerProvider.notifier);

    final p = LifePalette.of(context);
    return LifeScreenScaffold(
      title: l10n.archiveTitle,
      showBack: true,
      trailing: TextButton(
        style: TextButton.styleFrom(
          foregroundColor: p.accentText,
          minimumSize: const Size(48, 48),
        ),
        onPressed: () => controller.toggleSelectionMode(),
        child: Text(
          selectionState.selecting
              ? l10n.archiveActionCancel
              : l10n.archiveActionSelect,
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                if (TrackerErasureService.isPending) ...[
                  LifeCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.archiveRemotePending,
                          style: LifeType.body(context),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: p.accentText,
                            minimumSize: const Size(48, 48),
                          ),
                          onPressed: _erasing ? null : _retryErasure,
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (_erasing) const LinearProgressIndicator(),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: l10n.archiveSearchLabel,
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onChanged: (v) =>
                      ref.read(archiveCenterQueryProvider.notifier).setQuery(v),
                ),
                const SizedBox(height: 16),
                if (archived.isEmpty)
                  StateView.empty(
                    title: l10n.archiveEmptyTitle,
                    message: l10n.archiveEmptyMessage,
                  )
                else ...[
                  BenDSectionLabel(LifeStrings.of(context).dArchivedSection),
                  LifeCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < archived.length; i++)
                          _archiveRow(
                            context,
                            l10n,
                            archived[i],
                            selectionState,
                            controller,
                            divider: i < archived.length - 1,
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (selectionState.selecting)
            _bulkBar(context, archived, selectionState),
        ],
      ),
    );
  }

  Widget _archiveRow(
    BuildContext context,
    AppLocalizations l10n,
    Tracker category,
    ArchiveCenterState selectionState,
    ArchiveCenterController controller, {
    required bool divider,
  }) {
    final selected = selectionState.selectedIds.contains(category.id);
    final archiveDate = DateTime.fromMillisecondsSinceEpoch(
      category.updatedAtEpochMs,
    );
    final dateStr = _formatArchiveDate(l10n, archiveDate);
    final danger = LifePalette.of(context).danger;
    return LifeRow(
      title: category.title,
      subtitle: l10n.archiveArchivedOn(dateStr),
      divider: divider,
      onTap: selectionState.selecting
          ? () => controller.toggleSelection(category.id)
          : null,
      trailing: selectionState.selecting
          ? Checkbox(
              value: selected,
              onChanged: (_) => controller.toggleSelection(category.id),
            )
          : PopupMenuButton<_ArchiveAction>(
              onSelected: (action) {
                if (action == _ArchiveAction.unarchive) {
                  _confirmUnarchive(category.id);
                } else if (action == _ArchiveAction.delete) {
                  _confirmDelete(category);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: _ArchiveAction.unarchive,
                  child: Row(
                    children: [
                      const Icon(Icons.unarchive, size: 20),
                      const SizedBox(width: 8),
                      Flexible(child: Text(l10n.archiveMenuUnarchive)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: _ArchiveAction.delete,
                  child: Row(
                    children: [
                      Icon(Icons.delete_forever, size: 20, color: danger),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.archiveMenuDeletePermanently,
                          style: TextStyle(color: danger),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _bulkBar(
    BuildContext context,
    List<Tracker> archived,
    ArchiveCenterState selectionState,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final selected = archived
        .where((c) => selectionState.selectedIds.contains(c.id))
        .toList();
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        color: LifePalette.of(context).bgPrimary,
        padding: const EdgeInsets.all(12),
        child: Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            Text(
              l10n.archiveSelectedCount(selected.length),
              style: LifeType.body(context),
            ),
            OutlinedButton.icon(
              onPressed: selected.isEmpty
                  ? null
                  : () => _confirmDeleteMany(selected),
              icon: const Icon(Icons.delete_forever, size: 18),
              label: Text(l10n.archiveBulkDelete),
              style: benDQuietStyle(context, danger: true),
            ),
            FilledButton.icon(
              style: benDPrimaryStyle(context),
              onPressed: selected.isEmpty
                  ? null
                  : () => _confirmUnarchiveMany(selected),
              icon: const Icon(Icons.unarchive, size: 18),
              label: Text(l10n.archiveBulkUnarchive(selected.length)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmUnarchive(String id) async {
    final archived = ref.read(archivedCategoriesProvider);
    Tracker? tracker;
    for (final item in archived) {
      if (item.id == id) {
        tracker = item;
        break;
      }
    }
    if (tracker == null) return;
    final l10n = AppLocalizations.of(context)!;
    final trackerItem = tracker;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.archiveUnarchiveOneTitle(trackerItem.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.archiveDialogCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.archiveDialogUnarchive),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await ref
          .read(archiveCenterControllerProvider.notifier)
          .unarchiveOne(trackerItem);
    } on TrackerLimitReached {
      if (mounted) {
        await showPaywall(context, contextLabel: l10n.paywallLabelTrackers);
      }
      return;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.genericError)));
      }
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.archiveSnackRestored)));
  }

  Future<void> _confirmUnarchiveMany(List<Tracker> trackers) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.archiveUnarchiveManyTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.archiveDialogCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.archiveDialogUnarchive),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await ref
          .read(archiveCenterControllerProvider.notifier)
          .unarchiveMany(trackers);
    } on TrackerLimitReached {
      if (mounted) {
        await showPaywall(context, contextLabel: l10n.paywallLabelTrackers);
      }
      return;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.genericError)));
      }
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.archiveSnackRestored)));
  }

  Future<void> _confirmDelete(Tracker tracker) async {
    if (_erasing) return;
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.archiveDeleteOneTitle(tracker.title)),
        content: Text(l10n.archiveDeleteOneBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.archiveDialogCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: LifePalette.of(context).danger,
            ),
            child: Text(l10n.archiveDialogDeletePermanently),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _eraseSelected([tracker]);
  }

  Future<void> _confirmDeleteMany(List<Tracker> trackers) async {
    if (_erasing) return;
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.archiveDeleteManyTitle(trackers.length)),
        content: Text(l10n.archiveDeleteManyBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.archiveDialogCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: LifePalette.of(context).danger,
            ),
            child: Text(l10n.archiveDialogDeletePermanently),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _eraseSelected(trackers);
  }

  Future<void> _eraseSelected(List<Tracker> trackers) async {
    if (!mounted || _erasing) return;
    final l10n = AppLocalizations.of(context)!;
    final revision = BackupLifecycle.revision;
    setState(() => _erasing = true);
    try {
      final result = await ref
          .read(archiveCenterControllerProvider.notifier)
          .deleteMany(trackers);
      if (!mounted || BackupLifecycle.revision != revision) return;
      final message = result.deletedCount == 0
          ? l10n.archiveSelectionChanged
          : result.remotePending
          ? l10n.archiveDeletedLocally
          : result.deletedCount == 1
          ? l10n.archiveSnackDeleted
          : l10n.archiveSnackDeletedMany(result.deletedCount);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (mounted && BackupLifecycle.revision == revision) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.genericError)));
      }
    } finally {
      if (mounted) setState(() => _erasing = false);
    }
  }

  Future<void> _retryErasure() async {
    if (_erasing) return;
    final l10n = AppLocalizations.of(context)!;
    final revision = BackupLifecycle.revision;
    setState(() => _erasing = true);
    try {
      final complete = await TrackerErasureService.synchronize();
      if (!mounted || BackupLifecycle.revision != revision) return;
      ref.read(appRefreshProvider.notifier).bump();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            complete ? l10n.archiveRemoteConfirmed : l10n.archiveRemotePending,
          ),
        ),
      );
    } catch (_) {
      if (mounted && BackupLifecycle.revision == revision) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.genericError)));
      }
    } finally {
      if (mounted) setState(() => _erasing = false);
    }
  }

  String _formatArchiveDate(AppLocalizations l10n, DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return l10n.archiveDateToday;
    } else if (difference.inDays == 1) {
      return l10n.archiveDateYesterday;
    } else if (difference.inDays < 7) {
      return l10n.archiveDateDaysAgo(difference.inDays);
    } else {
      return l10n.archiveDateOn(date.year, date.month, date.day);
    }
  }
}

enum _ArchiveAction { unarchive, delete }
