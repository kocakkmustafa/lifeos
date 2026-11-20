import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/categories/varlik_b_parts.dart';
import 'package:lifeos/features/trackers/tracker_entry_display.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_varlik_b.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Silinmiş izleyici kayıtları — Gümüş Erik (LIFE-UI-05, tuval Varlik4).
/// Yalnız "Geri al" kalır.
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
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final tracker = ref.watch(trackerByIdProvider(widget.trackerId));
    final deleted = ref.watch(deletedTrackerEntriesProvider(widget.trackerId));
    Widget body;
    if (tracker == null || tracker.isArchived) {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [VarlikBNote(s.trkNotFound)],
      );
    } else {
      body = deleted.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [VarlikBNote(s.trkLoadFailed)],
        ),
        data: (entries) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(
              l10n.trackerDetailRestoreExplanation,
              style: LifeType.caption(context),
            ),
            const SizedBox(height: 12),
            if (entries.isEmpty)
              VarlikBNote(s.trkDeletedEmpty)
            else
              LifeCard(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    for (var i = 0; i < entries.length; i++)
                      VarlikBRow(
                        key: Key('deleted_entry_${entries[i].id}'),
                        title: formatTrackerEntryValue(
                          l10n,
                          tracker,
                          entries[i],
                        ),
                        subtitle: [
                          formatTrackerEntryDateTime(entries[i].occurredAt),
                          if (entries[i].note?.isNotEmpty == true)
                            entries[i].note!,
                          if (_failedId == entries[i].id)
                            l10n.categoriesActionFailed,
                        ].join(' · '),
                        divider: i != entries.length - 1,
                        trailing: TextButton(
                          key: Key('restore_entry_${entries[i].id}'),
                          onPressed: _pending.contains(entries[i].id)
                              ? null
                              : () => _restore(entries[i].id),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(
                              kLifeTouchTarget,
                              kLifeTouchTarget,
                            ),
                            foregroundColor: p.accentText,
                          ),
                          child: Text(
                            s.undo,
                            style: LifeType.body(context)
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      );
    }
    return LifeScreenScaffold(
      title: s.trkDeletedTitle,
      showBack: true,
      child: body,
    );
  }
}
