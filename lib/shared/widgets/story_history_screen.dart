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
import 'package:lifeos/application/story/kinds/expense_kind.dart'
    show fromMinor, toMinor;
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kind_support.dart'
    show parseStoryDay, storyDay;
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/correction_learning_ui.dart';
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
    final values = [
      for (final f in record.proposal?.fields ?? const <SourcedField>[])
        // A name or a title the record keeps is shown as it stands now: after
        // a correction it is no longer in the words above.
        if (f.spec is TextSpec && record.editable != null)
          ?_ownWords(f.value)
        else
          ?historyValueText(f, s: s, locale: locale, kindId: record.kindId),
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

String? _ownWords(Object? v) {
  final t = v is String ? v.trim() : '';
  if (t.isEmpty) return null;
  return t.length > 80 ? '${t.substring(0, 80)}…' : t;
}

class _Correction {
  const _Correction(this.fields, this.words);
  final Map<String, Object?> fields;
  final String words;
}

/// The form: the fields of the record that may be changed, each in its own
/// form (an amount, a number, words, a day, a time, a choice), and one line
/// for a correction in words. A kind that does not name its fields offers its
/// amounts, numbers and texts; its day is not changed here.
class _CorrectDialog extends StatefulWidget {
  const _CorrectDialog({required this.record});
  final HistoryRecord record;

  @override
  State<_CorrectDialog> createState() => _CorrectDialogState();
}

class _CorrectDialogState extends State<_CorrectDialog> {
  late final List<SourcedField> _fields = [
    for (final f in widget.record.proposal!.fields)
      if (widget.record.editable?.contains(f.key) ??
          (f.spec is MoneySpec || f.spec is QuantitySpec || f.spec is TextSpec))
        f,
  ];

  /// Typed fields (amount, number, words).
  final Map<String, TextEditingController> _c = {};
  final Map<String, String> _initial = {};

  /// Picked values (day, time, choice) that were changed.
  final Map<String, Object?> _picked = {};

  final _words = TextEditingController();
  final Set<String> _bad = {};
  String _locale = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_locale.isNotEmpty) return;
    _locale = Localizations.localeOf(context).toString();
    for (final f in _fields) {
      final text = switch (f.spec) {
        MoneySpec() => switch (f.value) {
          final Money m => formNumber(fromMinor(m.minor, m.currency), _locale),
          _ => '',
        },
        QuantitySpec() => switch (f.value) {
          // Hours are kept as minutes: two decimals are enough to type over,
          // and an untouched field is not sent.
          Quantity(:final value, unit: 'h') => formNumber(
            (value * 100).roundToDouble() / 100,
            _locale,
          ),
          final Quantity q => formNumber(q.value, _locale),
          _ => '',
        },
        TextSpec() => switch (f.value) {
          final String t => t,
          _ => '',
        },
        _ => null,
      };
      if (text == null) continue;
      _c[f.key] = TextEditingController(text: text);
      _initial[f.key] = text;
    }
  }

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
    final out = <String, Object?>{..._picked};
    final bad = <String>{};
    for (final f in _fields) {
      final raw = _c[f.key]?.text;
      // An untouched field is not sent: the form changes what was changed.
      if (raw == null || raw == _initial[f.key]) continue;
      switch (f.spec) {
        case MoneySpec():
          final n = readFormNumber(raw, _locale), old = f.value;
          final minor = n == null || old is! Money
              ? null
              : toMinor(n, old.currency);
          if (minor == null) {
            bad.add(f.key);
          } else {
            out[f.key] = Money(minor, (old as Money).currency);
          }
        case QuantitySpec(:final units):
          final n = readFormNumber(raw, _locale), old = f.value;
          final unit = old is Quantity
              ? old.unit
              : (units.length == 1 ? units.single : null);
          if (n == null || unit == null) {
            bad.add(f.key);
          } else {
            out[f.key] = Quantity(n, unit);
          }
        default:
          out[f.key] = raw.trim();
      }
    }
    if (bad.isNotEmpty) {
      setState(
        () => _bad
          ..clear()
          ..addAll(bad),
      );
      return;
    }
    Navigator.of(context).pop(out.isEmpty ? null : _Correction(out, ''));
  }

  Object? _now(SourcedField f) =>
      _picked.containsKey(f.key) ? _picked[f.key] : f.value;

  void _pick(SourcedField f, Object value) => setState(() {
    if (value == f.value) {
      _picked.remove(f.key);
    } else {
      _picked[f.key] = value;
    }
  });

  Future<void> _pickDay(SourcedField f) async {
    final now = _now(f);
    final day = parseStoryDay(now is String ? now : null) ?? DateTime.now();
    final got = await showDatePicker(
      context: context,
      initialDate: day,
      firstDate: DateTime(day.year - 100),
      lastDate: DateTime(day.year + 100),
    );
    if (got != null && mounted) _pick(f, storyDay(got));
  }

  Future<void> _pickTime(SourcedField f) async {
    final now = _now(f);
    final m = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(now is String ? now : '');
    final got = await showTimePicker(
      context: context,
      initialTime: m == null
          ? TimeOfDay.now()
          : TimeOfDay(
              hour: int.parse(m.group(1)!),
              minute: int.parse(m.group(2)!),
            ),
    );
    if (got == null || !mounted) return;
    String two(int n) => '$n'.padLeft(2, '0');
    _pick(f, '${two(got.hour)}:${two(got.minute)}');
  }

  String _label(SourcedField f, AppLocalizations s) =>
      StoryValueWordPorts.field?.call(
        s,
        _locale,
        widget.record.kindId,
        f.key,
      ) ??
      (f.spec is MoneySpec ? s.storyHistoryAmount : s.storyHistoryNote);

  /// [value] of [f] in words, as the card says it.
  String _said(SourcedField f, Object? value, AppLocalizations s) =>
      historyValueText(
        SourcedField(key: f.key, spec: f.spec, value: value),
        s: s,
        locale: _locale,
        kindId: widget.record.kindId,
      ) ??
      '';

  Widget _input(SourcedField f, AppLocalizations s) {
    final key = Key('story_history_field_${f.key}');
    final label = _label(f, s);
    switch (f.spec) {
      case ChoiceSpec(:final options):
        final now = _now(f);
        return DropdownButtonFormField<String>(
          key: key,
          isExpanded: true,
          initialValue: now is String && options.contains(now) ? now : null,
          decoration: InputDecoration(labelText: label),
          items: [
            for (final o in options)
              DropdownMenuItem(value: o, child: Text(_said(f, o, s))),
          ],
          onChanged: (o) {
            if (o != null) _pick(f, o);
          },
        );
      case DaySpec() || TimeSpec():
        return ListTile(
          key: key,
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          subtitle: Text(_said(f, _now(f), s)),
          trailing: const Icon(Icons.edit_calendar_outlined),
          onTap: () => f.spec is DaySpec ? _pickDay(f) : _pickTime(f),
        );
      case MoneySpec() || QuantitySpec() || TextSpec():
        final number = f.spec is! TextSpec;
        return TextField(
          key: key,
          controller: _c[f.key],
          minLines: 1,
          maxLines: number ? 1 : 4,
          keyboardType: number
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          decoration: InputDecoration(
            labelText: label,
            // The saved value with its unit: a bare number does not say one.
            helperText: f.spec is QuantitySpec ? _said(f, f.value, s) : null,
            errorText: _bad.contains(f.key) ? s.storyHistoryNotDone : null,
          ),
        );
    }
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
            for (final f in _fields) _input(f, s),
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
