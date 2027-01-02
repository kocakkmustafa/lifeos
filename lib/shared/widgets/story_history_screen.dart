/// L2-080 — the history of what the story slice saved: each record with the
/// words it came from and what stands now; correct it (the form, or the
/// correction in words, both through [StoryHistory]), delete it after a yes,
/// undo the change. Offered only while the story has live kinds; the sources
/// are bound at the write gate start (`story_history_binding.dart`).
///
/// In `shared` because the finance record screen opens it and the story
/// feature already reads finance (no feature cycle).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/domain/story/story_origin.dart' show RecordOrigin;
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/saved_record_actions.dart';
import 'package:lifeos/shared/widgets/correction_learning_ui.dart';
import 'package:lifeos/shared/widgets/story_history_form.dart';
import 'package:lifeos/shared/widgets/story_history_values.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart';

/// The history over the bound sources; null when the story offers nothing
/// (no live kind) or a source is not bound.
StoryHistory? storyHistoryNow({
  required String Function() activeOwner,
  StoryKinds? kinds,
}) {
  final k = kinds ?? StoryKinds.live();
  final index = StoryHistoryIndexes.current;
  final journal = StoryJournalLookups.current;
  if (k.all.isEmpty || index == null || journal == null) return null;
  return StoryHistory(
    kinds: k,
    index: index,
    journal: journal,
    activeOwner: activeOwner,
  );
}

/// The way in from a record screen: a button that opens the history, shown
/// only while the history is offered.
class StoryHistoryEntry extends StatelessWidget {
  const StoryHistoryEntry({super.key, required this.activeOwner, this.source});

  final String Function() activeOwner;

  /// Tests give their own history; default [storyHistoryNow].
  final StoryHistory? Function()? source;

  @override
  Widget build(BuildContext context) {
    final history =
        (source ?? () => storyHistoryNow(activeOwner: activeOwner))();
    if (history == null) return const SizedBox.shrink();
    final s = AppLocalizations.of(context)!;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        key: const Key('story_history_open'),
        icon: const Icon(Icons.history),
        label: Text(s.storyHistoryOpen),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                StoryHistoryScreen(history: history, activeOwner: activeOwner),
          ),
        ),
      ),
    );
  }
}

class StoryHistoryScreen extends StatefulWidget {
  const StoryHistoryScreen({
    super.key,
    required this.history,
    required this.activeOwner,
    this.clock = DateTime.now,
    this.only,
    this.correct = false,
  });

  /// The one record the chat found: only it is listed, and [correct] opens
  /// its form at once.
  final String? only;
  final bool correct;

  final StoryHistory history;
  final String Function() activeOwner;
  final DateTime Function() clock;

  @override
  State<StoryHistoryScreen> createState() => _StoryHistoryScreenState();
}

class _StoryHistoryScreenState extends State<StoryHistoryScreen> {
  late Future<List<HistoryRecord>> _records;
  late final String _owner;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _owner = widget.activeOwner();
    BackupLifecycle.changes.addListener(_ownerChanged);
    _records = _read();
    if (widget.correct) unawaited(_openForm());
  }

  @override
  void dispose() {
    BackupLifecycle.changes.removeListener(_ownerChanged);
    super.dispose();
  }

  /// Another account signed in: the list and an open form of the one before
  /// close, nothing of it stays on the screen.
  void _ownerChanged() {
    if (!mounted || widget.activeOwner() == _owner) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive || route.isFirst) return;
    Navigator.of(context)
      ..popUntil((r) => r == route)
      ..pop();
  }

  static List<HistoryRecord> _trialKept = const [];

  Future<List<HistoryRecord>> _read() async {
    final listed = await widget.history.list(widget.activeOwner());
    final ids = {for (final r in listed) r.recordId};
    final all = [
      ...listed,
      for (final r in _trialKept)
        if (!ids.contains(r.recordId)) r,
    ];
    _trialKept = all;
    return [
      for (final r in all)
        if (widget.only == null || r.recordId == widget.only) r,
    ];
  }

  Future<void> _openForm() async {
    final r = (await _records).firstOrNull;
    // Left meanwhile, or another account came in: nothing opens.
    if (r != null &&
        r.canCorrect &&
        mounted &&
        widget.activeOwner() == _owner &&
        (ModalRoute.of(context)?.isCurrent ?? false)) {
      await _correct(r);
    }
  }

  void _reload() {
    final next = _read();
    setState(() {
      _records = next;
    });
  }

  /// One id per tap: a retry of the same tap writes once.
  String _actionId() => '${widget.clock().microsecondsSinceEpoch}';

  Future<void> _run(Future<HistoryResult> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    HistoryResult r;
    try {
      r = await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    _reload();
    _tell(r);
  }

  void _tell(HistoryResult r, {bool undo = false}) {
    final s = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final text = switch (r.status) {
      HistoryStatus.applied ||
      HistoryStatus.duplicate => undo ? s.stripUndone : s.storyHistoryDone,
      HistoryStatus.interfered => s.storyHistoryUndoLate,
      _ => s.storyHistoryNotDone,
    };
    final jid = r.journalId;
    messenger.showSnackBar(
      SnackBar(
        content: Text(text),
        // One with an action would stay until it is touched.
        persist: false,
        duration: undoBarTime(context),
        action: !undo && r.written && jid != null
            ? SnackBarAction(label: s.stripUndo, onPressed: () => _undo(jid))
            : null,
      ),
    );
  }

  Future<void> _undo(String journalId) async {
    // The snack bar can outlive the screen: no undo from a closed screen.
    if (_busy || !mounted) return;
    setState(() => _busy = true);
    HistoryResult r = const HistoryResult(HistoryStatus.notOffered);
    try {
      final owner = widget.activeOwner();
      for (final rec in await widget.history.list(owner)) {
        if (rec.journalId != journalId) continue;
        r = await widget.history.undo(rec, journalId, ownerRefNow: owner);
        break;
      }
      // Not the newest change of its record any more: nothing taken back.
      if (r.status == HistoryStatus.notOffered) {
        r = const HistoryResult(HistoryStatus.interfered);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    _reload();
    _tell(r, undo: true);
  }

  Future<void> _delete(HistoryRecord rec) async {
    final s = AppLocalizations.of(context)!;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(s.storyHistoryDeleteAsk),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.cancel),
          ),
          TextButton(
            key: const Key('story_history_delete_yes'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final id = _actionId();
    await _run(
      () => widget.history.delete(
        rec,
        confirmed: true,
        ownerRefNow: widget.activeOwner(),
        actionId: id,
        now: widget.clock(),
      ),
    );
  }

  Future<void> _correct(HistoryRecord rec) async {
    var asked = await askStoryCorrection(context, rec);
    // Words are read, then shown in the form beside the old values: what is
    // written is always what the person saw.
    while (asked != null && asked.words.isNotEmpty) {
      if (!mounted) return;
      final said = widget.history.fieldsFromWords(
        rec,
        asked.words,
        now: widget.clock(),
        appLanguage: Localizations.localeOf(context).languageCode,
        profileCurrency: _currencyOf(rec),
      );
      if (said.isEmpty) {
        _tell(const HistoryResult(HistoryStatus.notOffered));
        return;
      }
      asked = await askStoryCorrection(context, rec, said: said);
    }
    if (asked == null || !mounted) return;
    final fields = asked.fields;
    final id = _actionId(), now = widget.clock();
    final owner = widget.activeOwner();
    await _run(
      () => widget.history.correct(
        rec,
        fields,
        ownerRefNow: owner,
        actionId: id,
        now: now,
      ),
    );
    // L2-085: 'only once' or 'always' after a written correction.
    if (!mounted) return;
    await askCorrectionLearning(
      context,
      history: widget.history,
      before: rec,
      activeOwner: widget.activeOwner,
      clock: widget.clock,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return LifeScreenScaffold(
      title: s.storyHistoryTitle,
      showBack: true,
      child: FutureBuilder<List<HistoryRecord>>(
        future: _records,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data ?? const <HistoryRecord>[];
          if (list.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(LifeTokens.space4),
              child: Text(s.storyHistoryEmpty, style: LifeType.body(context)),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(LifeTokens.space4),
            children: [
              for (final r in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: LifeTokens.space3),
                  child: _RecordCard(
                    record: r,
                    busy: _busy,
                    onCorrect: () => _correct(r),
                    onDelete: () => _delete(r),
                    onUndo: () => _undo(r.journalId),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

String? _currencyOf(HistoryRecord r) {
  for (final f in r.proposal?.fields ?? const <SourcedField>[]) {
    if (f.value is Money) return (f.value as Money).currency;
  }
  return null;
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.record,
    required this.busy,
    required this.onCorrect,
    required this.onDelete,
    required this.onUndo,
  });

  final HistoryRecord record;
  final bool busy;
  final VoidCallback onCorrect;
  final VoidCallback onDelete;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final state = switch (record.state) {
      HistoryState.saved => s.storyHistorySaved,
      HistoryState.changed => s.storyHistoryChanged,
      HistoryState.deleted => s.storyHistoryDeleted,
    };
    final locale = Localizations.localeOf(context).toString();
    final values = historyRecordValues(record, s, locale);
    return LifeCard(
      key: Key('story_history_${record.recordId}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('"${record.origin.story}"', style: LifeType.body(context)),
          const SizedBox(height: 6),
          Text(
            [state, ...values].join(' · '),
            style: LifeType.caption(context),
          ),
          // L2-055: the person was not asked; said as long as it stands.
          if (record.origin.origin == RecordOrigin.unconfirmed &&
              record.state != HistoryState.deleted)
            Text(s.storyOriginUnconfirmed, style: LifeType.caption(context)),
          if (record.canCorrect || record.canDelete)
            Wrap(
              spacing: LifeTokens.space2,
              children: [
                if (record.canCorrect)
                  TextButton(
                    key: Key('story_history_correct_${record.recordId}'),
                    onPressed: busy ? null : onCorrect,
                    child: Text(s.storyHistoryCorrect),
                  ),
                if (record.canDelete)
                  TextButton(
                    key: Key('story_history_delete_${record.recordId}'),
                    onPressed: busy ? null : onDelete,
                    child: Text(s.delete),
                  ),
              ],
            ),
          // The newest change stays undoable here after the snack bar is gone
          // (also a deletion, whose record has no screen of its own then).
          if (record.state != HistoryState.saved)
            TextButton(
              key: Key('story_history_undo_${record.recordId}'),
              onPressed: busy ? null : onUndo,
              child: Text(s.stripUndo),
            ),
        ],
      ),
    );
  }
}

/// What [record] holds now, in words, one text per value.
List<String> historyRecordValues(
  HistoryRecord record,
  AppLocalizations s,
  String locale,
) => [
  for (final f in record.proposal?.fields ?? const <SourcedField>[])
    // A name or a title the record keeps is shown as it stands now: after a
    // correction it is no longer in the words it was saved from.
    if (f.spec is TextSpec &&
        (record.editable != null || record.state == HistoryState.changed))
      ?_ownWords(f.value)
    else
      ?historyValueText(f, s: s, locale: locale, kindId: record.kindId),
];

String? _ownWords(Object? v) {
  final t = v is String ? v.trim() : '';
  if (t.isEmpty) return null;
  return t.length > 80 ? '${t.substring(0, 80)}…' : t;
}
