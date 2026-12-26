/// L2-097 — the related past records of what the person is writing, shown
/// under the journal field and under the answer field of the ritual. Only the
/// active owner's own journal and people (read from their stores at each
/// look, for the owner of now), only as the memory categories that are on
/// allow; nothing is written, nothing leaves the device. Looked up after a
/// pause in typing, never while drawing; an account change clears it at once.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';
import 'package:lifeos/domain/memory/related_record_switch.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/features/brain/domain/memory_derivation.dart'
    show MemorySensitive;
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

class RelatedRecordsLine extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) =>
      // While the switch is off nothing is read and nothing listens.
      ref.watch(relatedRecordsSwitchProvider)
      ? _Line(key: ObjectKey(draft), draft: draft, clock: clock, wait: wait)
      : const SizedBox.shrink();
}

class _Line extends ConsumerStatefulWidget {
  const _Line({
    super.key,
    required this.draft,
    required this.clock,
    required this.wait,
  });
  final TextEditingController draft;
  final DateTime Function() clock;
  final Duration wait;

  @override
  ConsumerState<_Line> createState() => _LineState();
}

class _LineState extends ConsumerState<_Line> {
  final _words = RelatedJournalWords();
  Timer? _timer;
  String _seen = '';
  int _run = 0;
  List<RelatedRecordShown> _found = const [];

  @override
  void initState() {
    super.initState();
    widget.draft.addListener(_onText);
    ScopeService.changes.addListener(_onScope);
    PeopleCardKeys.changes.addListener(_again);
    ref.listenManual(memoryCategoryPreferencesProvider, (_, _) => _again());
    ref.listenManual(peopleRevisionProvider, (_, _) => _again());
    _seen = widget.draft.text;
    _again();
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.draft.removeListener(_onText);
    ScopeService.changes.removeListener(_onScope);
    PeopleCardKeys.changes.removeListener(_again);
    super.dispose();
  }

  /// A moved caret or selection is no new text.
  void _onText() {
    if (widget.draft.text == _seen) return;
    _seen = widget.draft.text;
    _again();
  }

  void _onScope() {
    _words.clear();
    _show(const []);
    _again();
  }

  /// Looks again after [_Line.wait]; a look under way is given up.
  void _again() {
    _timer?.cancel();
    _run++;
    if (_seen.trim().isEmpty) return _show(const []);
    _timer = Timer(widget.wait, _look);
  }

  void _show(List<RelatedRecordShown> found) {
    if (!mounted || (found.isEmpty && _found.isEmpty)) return;
    setState(() => _found = found);
  }

  Future<void> _look() async {
    if (!mounted) return;
    final run = _run;
    final enabled =
        ref.read(memoryCategoryPreferencesProvider).asData?.value ??
        const <String>{};
    // What may not be shown is not read either.
    final journal = journalEntrySensitivity().allowedBy(enabled)
        ? await _words.of(
            ref.read(pastJournalReadProvider)(),
            wanted: () => mounted && run == _run,
          )
        : const <RelatedRecordSource>[];
    if (!mounted || run != _run || journal == null) return;
    _show(
      relatedRecordsForDraft(
        draft: _seen,
        sources: [
          ...journal,
          // An unreadable card is left out, it does not stop the line.
          if (enabled.contains(MemorySensitive.relationships))
            for (final c in ref.read(peopleStoreProvider).readable())
              if (c.id.isNotEmpty) relatedPersonSource(c),
        ],
        enabledSensitive: enabled,
        now: widget.clock(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_found.isEmpty) return const SizedBox.shrink();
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
          for (final r in _found)
            MergeSemantics(
              key: ValueKey('related-${r.ref.kind.name}-${r.ref.id}'),
              child: LayoutBuilder(
                builder: (context, box) => Row(
                  children: [
                    Flexible(
                      child: Text(
                        r.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    // The day is never cut off; with very large text it
                    // takes a second line.
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: box.maxWidth * .6),
                      child: Text(
                        ' · ${DateFormat.yMMMd(locale).format(r.date)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
