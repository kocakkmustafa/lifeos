/// L2-080 — the one form that corrects a saved record: opened from the history
/// and by a correction said in the chat; words written in it come back in it
/// as values beside the old ones.
/// It writes nothing itself: [StoryHistory.correct] does, after Save.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart'
    show fromMinor, toMinor;
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kind_support.dart'
    show parseStoryDay, storyDay;
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/story_history_values.dart';

/// Opens the form for [record]; null when the person changed nothing.
Future<StoryCorrection?> askStoryCorrection(
  BuildContext context,
  HistoryRecord record, {
  Map<String, Object?> said = const {},
}) => showDialog<StoryCorrection>(
  context: context,
  builder: (_) => _CorrectForm(record: record, said: said),
);

/// What the person saved: changed fields, or a correction in words.
class StoryCorrection {
  const StoryCorrection(this.fields, this.words);
  final Map<String, Object?> fields;
  final String words;
}

/// The form: the fields of the record that may be changed, each in its own
/// form (an amount, a number, words, a day, a time, a choice), and one line
/// for a correction in words. A kind that does not name its fields offers its
/// amounts, numbers and texts; its day is not changed here.
class _CorrectForm extends StatefulWidget {
  const _CorrectForm({required this.record, required this.said});
  final HistoryRecord record;

  /// Values the words line gave: shown as if typed here, saved only by the
  /// person's next tap.
  final Map<String, Object?> said;

  @override
  State<_CorrectForm> createState() => _CorrectFormState();
}

class _CorrectFormState extends State<_CorrectForm> {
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

  /// Values read from words are to be seen first: the second half of a double
  /// tap on Save does not save them.
  late final Timer? _unseen = widget.said.isEmpty
      ? null
      : Timer(const Duration(milliseconds: 700), () {});

  @override
  void initState() {
    super.initState();
    _unseen;
  }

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
      final said = widget.said[f.key];
      if (text == null) {
        if (said != null && said != f.value) _picked[f.key] = said;
        continue;
      }
      _c[f.key] = TextEditingController(
        text: switch (said) {
          null => text,
          final Money m => formNumber(fromMinor(m.minor, m.currency), _locale),
          final Quantity q => formNumber(q.value, _locale),
          _ => '$said',
        },
      );
      _initial[f.key] = text;
    }
  }

  @override
  void dispose() {
    _unseen?.cancel();
    for (final c in _c.values) {
      c.dispose();
    }
    _words.dispose();
    super.dispose();
  }

  void _save() {
    if (_unseen?.isActive ?? false) return;
    final words = _words.text.trim();
    if (words.isNotEmpty) {
      Navigator.of(context).pop(StoryCorrection(const {}, words));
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
    Navigator.of(context).pop(out.isEmpty ? null : StoryCorrection(out, ''));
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
          subtitle: Text(
            widget.said[f.key] != null && _picked.containsKey(f.key)
                ? '${_said(f, _now(f), s)}\n(${_said(f, f.value, s)})'
                : _said(f, _now(f), s),
          ),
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
            // The saved value with its unit: a bare number does not say one,
            // and beside a value from words it shows what changes.
            helperText: f.spec is QuantitySpec || widget.said[f.key] != null
                ? switch (f.value) {
                    final String old when f.spec is TextSpec => old,
                    final old => _said(f, old, s),
                  }
                : null,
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
