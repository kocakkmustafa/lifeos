import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/features/archive_center/presentation/archive_center_provider.dart';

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
    final archived = ref.watch(filteredArchivedCategoriesProvider);
    final selectionState = ref.watch(archiveCenterControllerProvider);
    final controller = ref.read(archiveCenterControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Archive Center'),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
        actions: [
          TextButton(
            onPressed: () => controller.toggleSelectionMode(),
            child: Text(selectionState.selecting ? 'Cancel' : 'Select'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: 'Search archived categories',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) =>
                ref.read(archiveCenterQueryProvider.notifier).setQuery(v),
          ),
          const SizedBox(height: 12),
          if (archived.isEmpty)
            StateView.empty(
              title: 'No archived categories',
              message: 'Archived categories will show up here.',
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: archived.length,
              itemBuilder: (context, index) {
                final category = archived[index];
                final selected =
                    selectionState.selectedIds.contains(category.id);
                final archiveDate = DateTime.fromMillisecondsSinceEpoch(
                  category.updatedAtEpochMs,
                );
                final dateStr = _formatArchiveDate(archiveDate);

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
                    subtitle: Text('Archived $dateStr'),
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
                              const PopupMenuItem(
                                value: _ArchiveAction.unarchive,
                                child: Row(
                                  children: [
                                    Icon(Icons.unarchive, size: 20),
                                    SizedBox(width: 8),
                                    Text('Unarchive'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: _ArchiveAction.delete,
                                child: Row(
                                  children: [
                                    Icon(Icons.delete_forever,
                                        size: 20, color: Color(0xFFA84A3A)),
                                    SizedBox(width: 8),
                                    Text('Delete Permanently',
                                        style: TextStyle(color: Color(0xFFA84A3A))),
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
    final selected = archived
        .where((c) => selectionState.selectedIds.contains(c.id))
        .toList();
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Text('Selected: ${selected.length}'),
            const Spacer(),
            OutlinedButton.icon(
              onPressed:
                  selected.isEmpty ? null : () => _confirmDeleteMany(selected),
              icon: const Icon(Icons.delete_forever, size: 18),
              label: const Text('Delete'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFA84A3A),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: selected.isEmpty
                  ? null
                  : () => _confirmUnarchiveMany(selected),
              icon: const Icon(Icons.unarchive, size: 18),
              label: Text('Unarchive (${selected.length})'),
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
    final trackerItem = tracker;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Unarchive "${trackerItem.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Unarchive'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref
        .read(archiveCenterControllerProvider.notifier)
        .unarchiveOne(trackerItem);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Restored')),
    );
  }

  Future<void> _confirmUnarchiveMany(List<Tracker> trackers) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unarchive selected categories?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Unarchive'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref
        .read(archiveCenterControllerProvider.notifier)
        .unarchiveMany(trackers);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Restored')),
    );
  }

  Future<void> _confirmDelete(Tracker tracker) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete "${tracker.title}" permanently?'),
        content: const Text(
          'This action cannot be undone. All entries for this tracker will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFA84A3A),
            ),
            child: const Text('Delete Permanently'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(archiveCenterControllerProvider.notifier).deleteOne(tracker);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Deleted permanently')),
    );
  }

  Future<void> _confirmDeleteMany(List<Tracker> trackers) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${trackers.length} categories permanently?'),
        content: const Text(
          'This action cannot be undone. All entries for these trackers will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFA84A3A),
            ),
            child: const Text('Delete Permanently'),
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
      SnackBar(
          content: Text('${trackers.length} categories deleted permanently')),
    );
  }

  String _formatArchiveDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'today';
    } else if (difference.inDays == 1) {
      return 'yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      return 'on ${months[date.month - 1]} ${date.day}, ${date.year}';
    }
  }
}

enum _ArchiveAction { unarchive, delete }
