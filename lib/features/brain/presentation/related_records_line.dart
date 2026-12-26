/// L2-097 — the related past records of what the person is writing, shown
/// under the journal field and under the answer field of the ritual. Only the active owner's own journal and
/// people (read from their stores at each look, for the owner of now), only
/// as the memory categories that are on allow; nothing is written, nothing
/// leaves the device. An account change reads again.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/memory/related_record_switch.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/features/brain/domain/related_records_for_draft.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// The owner's past journal entries, read for the scope of now.
typedef PastJournalRead = List<PastJournalEntry> Function();

/// Entries whose erasure began are left out; while the begun erasures cannot
/// be read, none is given.
List<PastJournalEntry> _readJournal() {
  final pending = CaptureEraseIntents.pendingNow(ScopeService.currentScope());
  if (pending == null) return const [];
  final erasing = {for (final x in pending) ?x.entryId};
  return [
    for (final m in HiveService.readJournalEntriesRaw())
      if (!erasing.contains(m['id']))
        if (DateTime.tryParse(m['date'] as String? ?? '') case final d?)
          (
            id: m['id'] as String? ?? '',
            date: d,
            title: m['title'] as String? ?? '',
            content: m['content'] as String? ?? '',
          ),
  ];
}

/// Whether the line is shown at all (the release switch; tests turn it on).
final relatedRecordsSwitchProvider = Provider<bool>((_) => kRelatedRecords);

/// The reader of the owner's past journal (the store of the scope of now).
final pastJournalReadProvider = Provider<PastJournalRead>((_) => _readJournal);

class RelatedRecordsLine extends ConsumerStatefulWidget {
  const RelatedRecordsLine({
    super.key,
    required this.draft,
    this.clock = DateTime.now,
    this.wait = const Duration(milliseconds: 300),
  });

  /// The field the person writes in.
  final TextEditingController draft;
  final DateTime Function() clock;

  /// Quiet time after the last key before the records are looked up.
  final Duration wait;

  @override
  ConsumerState<RelatedRecordsLine> createState() => _RelatedRecordsLineState();
}

class _RelatedRecordsLineState extends ConsumerState<RelatedRecordsLine> {
  Timer? _timer;
  String _text = '';

  @override
  void initState() {
    super.initState();
    widget.draft.addListener(_onText);
    ScopeService.changes.addListener(_onScope);
    _text = widget.draft.text;
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.draft.removeListener(_onText);
    ScopeService.changes.removeListener(_onScope);
    super.dispose();
  }

  void _onText() {
    _timer?.cancel();
    _timer = Timer(widget.wait, () {
      if (mounted) setState(() => _text = widget.draft.text);
    });
  }

  void _onScope() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final enabled =
        ref.watch(memoryCategoryPreferencesProvider).asData?.value ??
        const <String>{};
    final people = ref.watch(personCardsProvider);
    if (!ref.watch(relatedRecordsSwitchProvider) || _text.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    final found = relatedRecordsForDraft(
      draft: _text,
      journal: ref.read(pastJournalReadProvider)(),
      people: people,
      enabledSensitive: enabled,
      now: widget.clock(),
    );
    if (found.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Padding(
      key: const ValueKey('related-records'),
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.relatedRecordsTitle, style: theme.textTheme.labelMedium),
          for (final r in found)
            Text(
              '${r.text} · ${DateFormat.yMMMd(locale).format(r.date)}',
              key: ValueKey('related-${r.ref.kind.name}-${r.ref.id}'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}
