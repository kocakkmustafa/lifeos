import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/trackers/tracker_entry_display.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class DeletedTrackerEntriesScreen extends ConsumerStatefulWidget {
  const DeletedTrackerEntriesScreen({super.key, required this.trackerId});
  final String trackerId;

  @override
  ConsumerState<DeletedTrackerEntriesScreen> createState() =>
      _DeletedTrackerEntriesScreenState();
}

class _DeletedTrackerEntriesScreenState
    extends ConsumerState<DeletedTrackerEntriesScreen> {
  final _pending = <String>{};
  String? _failedId;

  Future<void> _restore(String id) async {
    if (_pending.contains(id)) return;
    final revision = BackupLifecycle.revision;
    setState(() {
      _pending.add(id);
      _failedId = null;
    });
    try {
      await TrackerEntryWriter.restoreEntry(
        id: id,
        trackerId: widget.trackerId,
      );
      if (!mounted || BackupLifecycle.revision != revision) return;
      ref.read(appRefreshProvider.notifier).bump();
    } catch (_) {
      if (mounted && BackupLifecycle.revision == revision) {
        setState(() => _failedId = id);
      }
    } finally {
      if (mounted) setState(() => _pending.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tracker = ref.watch(trackerByIdProvider(widget.trackerId));
    final deleted = ref.watch(deletedTrackerEntriesProvider(widget.trackerId));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.trackerDetailDeletedEntriesTitle)),
      body: tracker == null || tracker.isArchived
          ? Center(child: Text(l10n.trackerDetailNotFound))
          : deleted.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(child: Text(l10n.categoriesActionFailed)),
              data: (entries) => ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(l10n.trackerDetailRestoreExplanation),
                  const SizedBox(height: 12),
                  if (entries.isEmpty)
                    Text(l10n.trackerDetailDeletedEntriesEmpty),
                  for (final entry in entries)
                    Card(
                      key: Key('deleted_entry_${entry.id}'),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              formatTrackerEntryValue(l10n, tracker, entry),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(formatTrackerEntryDateTime(entry.occurredAt)),
                            if (entry.note?.isNotEmpty == true)
                              Text(entry.note!),
                            if (_failedId == entry.id)
                              Text(
                                l10n.categoriesActionFailed,
                                key: Key('restore_error_${entry.id}'),
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            const SizedBox(height: 8),
                            FilledButton.icon(
                              key: Key('restore_entry_${entry.id}'),
                              icon: const Icon(Icons.restore),
                              label: Text(l10n.trackerDetailRestoreEntry),
                              onPressed: _pending.contains(entry.id)
                                  ? null
                                  : () => _restore(entry.id),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
