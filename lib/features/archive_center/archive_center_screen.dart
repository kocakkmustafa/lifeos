import 'package:lifeos/shared/design/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/features/archive_center/presentation/archive_center_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class ArchiveCenterScreen extends ConsumerStatefulWidget {
  const ArchiveCenterScreen({super.key});

  @override
  ConsumerState<ArchiveCenterScreen> createState() =>
      _ArchiveCenterScreenState();
}

class _ArchiveCenterScreenState extends ConsumerState<ArchiveCenterScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final archived = ref.watch(filteredArchivedCategoriesProvider);
    final selectionState = ref.watch(archiveCenterControllerProvider);
    final controller = ref.read(archiveCenterControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.archiveTitle),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
        actions: [
          TextButton(
            onPressed: () => controller.toggleSelectionMode(),
            child: Text(
              selectionState.selecting
                  ? l10n.archiveActionCancel
                  : l10n.archiveActionSelect,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: l10n.archiveSearchLabel,
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (v) =>
                ref.read(archiveCenterQueryProvider.notifier).setQuery(v),
          ),
          const SizedBox(height: 12),
          if (archived.isEmpty)
            StateView.empty(
              title: l10n.archiveEmptyTitle,
              message: l10n.archiveEmptyMessage,
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: archived.length,
              itemBuilder: (context, index) {
                final category = archived[index];
                final selected = selectionState.selectedIds.contains(
                  category.id,
                );
                final archiveDate = DateTime.fromMillisecondsSinceEpoch(
                  category.updatedAtEpochMs,
                );
                final dateStr = _formatArchiveDate(l10n, archiveDate);

                return Card(
                  child: ListTile(
                    leading: selectionState.selecting
                        ? Checkbox(
                            value: selected,
                            onChanged: (_) =>
                                controller.toggleSelection(category.id),
                          )
                        : null,
                    title: Text(category.title),
                    subtitle: Text(l10n.archiveArchivedOn(dateStr)),
                    trailing: selectionState.selecting
                        ? null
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
                                    Text(l10n.archiveMenuUnarchive),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: _ArchiveAction.delete,
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.delete_forever,
                                      size: 20,
                                      color: LifePalette.of(context).danger,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      l10n.archiveMenuDeletePermanently,
                                      style: TextStyle(
                                        color: LifePalette.of(context).danger,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                    onTap: selectionState.selecting
                        ? () => controller.toggleSelection(category.id)
                        : null,
                  ),
                );
              },
            ),
        ],
      ),
      bottomNavigationBar: selectionState.selecting
          ? _bulkBar(context, archived, selectionState)
          : null,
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
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Text(l10n.archiveSelectedCount(selected.length)),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: selected.isEmpty
                  ? null
                  : () => _confirmDeleteMany(selected),
              icon: const Icon(Icons.delete_forever, size: 18),
              label: Text(l10n.archiveBulkDelete),
              style: OutlinedButton.styleFrom(
                foregroundColor: LifePalette.of(context).danger,
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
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
    if (ok != true) return;
    await ref
        .read(archiveCenterControllerProvider.notifier)
        .unarchiveOne(trackerItem);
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
    if (ok != true) return;
    await ref
        .read(archiveCenterControllerProvider.notifier)
        .unarchiveMany(trackers);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.archiveSnackRestored)));
  }

  Future<void> _confirmDelete(Tracker tracker) async {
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
    await ref.read(archiveCenterControllerProvider.notifier).deleteOne(tracker);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.archiveSnackDeleted)));
  }

  Future<void> _confirmDeleteMany(List<Tracker> trackers) async {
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
    await ref
        .read(archiveCenterControllerProvider.notifier)
        .deleteMany(trackers);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.archiveSnackDeletedMany(trackers.length))),
    );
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
