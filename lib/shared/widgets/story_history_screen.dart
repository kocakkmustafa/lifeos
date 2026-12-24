/// L2-080 — the history of what the story slice saved: each record with the
/// words it came from and what stands now; correct it (the form, or the
/// correction in words, both through [StoryHistory]), delete it after a yes,
/// undo the change. Offered only while the story has live kinds; the sources
/// are bound at the write gate start (`story_history_binding.dart`).
///
/// In `shared` because the finance record screen opens it and the story
/// feature already reads finance (no feature cycle).
library;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart'
    show currencyDigits, fromMinor, toMinor;
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kind_support.dart'
    show parseStoryDay;
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';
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
  });

  final StoryHistory history;
  final String Function() activeOwner;
  final DateTime Function() clock;

  @override
  State<StoryHistoryScreen> createState() => _StoryHistoryScreenState();
}

class _StoryHistoryScreenState extends State<StoryHistoryScreen> {
  late Future<List<HistoryRecord>> _records;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _records = _read();
  }

  Future<List<HistoryRecord>> _read() =>
      widget.history.list(widget.activeOwner());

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
    final asked = await showDialog<_Correction>(
      context: context,
      builder: (_) => _CorrectDialog(record: rec),
    );
    if (asked == null || !mounted) return;
    final id = _actionId(), now = widget.clock();
    final owner = widget.activeOwner();
    final locale = Localizations.localeOf(context).languageCode;
    await _run(
      () => asked.words.isNotEmpty
          ? widget.history.correctFromWords(
              rec,
              asked.words,
              ownerRefNow: owner,
              actionId: id,
              now: now,
              appLanguage: locale,
              profileCurrency: _currencyOf(rec),
            )
          : widget.history.correct(
              rec,
              asked.fields,
              ownerRefNow: owner,
              actionId: id,
              now: now,
            ),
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

String _money(BuildContext context, Money m) => NumberFormat.simpleCurrency(
  locale: Localizations.localeOf(context).toString(),
  name: m.currency,
  decimalDigits: currencyDigits(m.currency),
).format(fromMinor(m.minor, m.currency));

String _valueText(BuildContext context, Object v) {
  if (v is Money) return _money(context, v);
  if (v is String) {
    final d = parseStoryDay(v);
    if (d != null && v.length == 10) {
      return DateFormat.yMMMd(
        Localizations.localeOf(context).toString(),
      ).format(d);
    }
  }
  return '$v';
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
    final values = [
      for (final f in record.proposal?.fields ?? const <SourcedField>[])
        if (f.value != null && '${f.value}'.isNotEmpty && f.spec is! TextSpec)
          _valueText(context, f.value!),
    ];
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

class _Correction {
  const _Correction(this.fields, this.words);
  final Map<String, Object?> fields;
  final String words;
}

/// The form: every amount and text field of the record, and one line for a
/// correction in words. A day is not changed here (it moves no record).
class _CorrectDialog extends StatefulWidget {
  const _CorrectDialog({required this.record});
  final HistoryRecord record;

  @override
  State<_CorrectDialog> createState() => _CorrectDialogState();
}

class _CorrectDialogState extends State<_CorrectDialog> {
  late final List<SourcedField> _fields = [
    for (final f in widget.record.proposal!.fields)
      if (f.spec is MoneySpec || f.spec is TextSpec) f,
  ];
  late final Map<String, TextEditingController> _c = {
    for (final f in _fields)
      f.key: TextEditingController(
        text: switch (f.value) {
          final Money m => fromMinor(m.minor, m.currency).toString(),
          final String t => t,
          _ => '',
        },
      ),
  };
  late final Map<String, String> _initial;

  @override
  void initState() {
    super.initState();
    _initial = {for (final e in _c.entries) e.key: e.value.text};
  }

  final _words = TextEditingController();
  bool _bad = false;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    _words.dispose();
    super.dispose();
  }

  void _save() {
    final words = _words.text.trim();
    if (words.isNotEmpty) {
      Navigator.of(context).pop(_Correction(const {}, words));
      return;
    }
    final out = <String, Object?>{};
    for (final f in _fields) {
      final raw = _c[f.key]!.text;
      // An untouched field is not sent: the form changes what was changed.
      if (raw == _initial[f.key]) continue;
      final text = raw.trim();
      if (f.value case final Money m) {
        final n = double.tryParse(text.replaceAll(',', '.'));
        final minor = n == null ? null : toMinor(n, m.currency);
        if (minor == null) {
          setState(() => _bad = true);
          return;
        }
        out[f.key] = Money(minor, m.currency);
      } else {
        out[f.key] = text;
      }
    }
    if (out.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pop(_Correction(out, ''));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(s.storyHistoryCorrect),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final f in _fields)
              TextField(
                key: Key('story_history_field_${f.key}'),
                controller: _c[f.key],
                keyboardType: f.spec is MoneySpec
                    ? const TextInputType.numberWithOptions(decimal: true)
                    : TextInputType.text,
                decoration: InputDecoration(
                  labelText: f.spec is MoneySpec
                      ? s.storyHistoryAmount
                      : s.storyHistoryNote,
                  errorText: _bad && f.spec is MoneySpec
                      ? s.storyHistoryNotDone
                      : null,
                ),
              ),
            TextField(
              key: const Key('story_history_words'),
              controller: _words,
              decoration: InputDecoration(labelText: s.storyHistoryWords),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        TextButton(
          key: const Key('story_history_save'),
          onPressed: _save,
          child: Text(s.save),
        ),
      ],
    );
  }
}
