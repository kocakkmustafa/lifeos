/// L2-080 — a saved record opened from its own list: correct its number (or
/// its words) or
/// delete it after a yes, with an undo right after. The list gives the
/// record's own [SavedRecordActions]; this file only asks, says what really
/// happened and never writes by itself. No release switch: a person must be
/// able to correct what the released chat saved.
library;

import 'package:flutter/material.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/story_history_values.dart';

/// One record as its list shows it, and what can be done with it.
class SavedRecordActions {
  const SavedRecordActions({
    required this.title,
    required this.delete,
    this.said,
    this.value,
    this.unit = '',
    this.choices,
    this.correct,
    this.text,
    this.correctText,
  });

  /// The record in the words of its row ("300 ml").
  final String title;

  /// What the person said and this record was made from, as it was said: a
  /// correction does not change it. Null: not kept.
  final Future<String?>? said;

  /// The number that can be corrected, in [unit].
  final double? value;
  final String unit;

  /// The names of the values 1, 2, 3… of a kind that knows no other number:
  /// one of them is picked, nothing is typed.
  final List<String>? choices;

  /// Null: this kind has no number to correct.
  final Future<RecordChangeAnswer> Function(double value)? correct;

  /// The words that can be corrected, for a kind without a number.
  final String? text;
  final Future<RecordChangeAnswer> Function(String text)? correctText;
  final Future<RecordChangeAnswer> Function() delete;
}

enum SavedRecordChoice { correct, delete }

/// Opens [record]: correct or delete.
Future<void> openSavedRecord(
  BuildContext context,
  SavedRecordActions record,
) async {
  final s = AppLocalizations.of(context)!;
  final choice = await showModalBottomSheet<SavedRecordChoice>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FutureBuilder(
              future: record.said,
              builder: (_, said) => ListTile(
                title: Text(record.title),
                subtitle: said.data == null ? null : Text(said.data!),
              ),
            ),
            if (record.correct != null || record.correctText != null)
              ListTile(
                key: const Key('saved_record_correct'),
                leading: const Icon(Icons.edit_outlined),
                title: Text(s.storyHistoryCorrect),
                onTap: () => Navigator.of(sheet).pop(SavedRecordChoice.correct),
              ),
            ListTile(
              key: const Key('saved_record_delete'),
              leading: const Icon(Icons.delete_outline),
              title: Text(s.delete),
              onTap: () => Navigator.of(sheet).pop(SavedRecordChoice.delete),
            ),
          ],
        ),
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  await changeSavedRecord(context, record, choice);
}

/// Asks for the new number, or for the yes, then changes [record]. True when
/// the change stands: the page of the record shows an old state then.
Future<bool> changeSavedRecord(
  BuildContext context,
  SavedRecordActions record,
  SavedRecordChoice choice,
) async {
  final s = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final Future<RecordChangeAnswer> Function() run;
  switch (choice) {
    case SavedRecordChoice.correct when record.correctText != null:
      final t = await showDialog<String>(
        context: context,
        builder: (_) => _TextDialog(record: record),
      );
      if (t == null || t == record.text?.trim()) return false;
      run = () => record.correctText!(t);
    case SavedRecordChoice.correct:
      final n = await showDialog<double>(
        context: context,
        builder: (_) => record.choices == null
            ? _NumberDialog(record: record)
            : _ChoiceDialog(record: record),
      );
      if (n == null || n == record.value) return false;
      run = () => record.correct!(n);
    case SavedRecordChoice.delete:
      final yes = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(record.title),
          content: Text(s.storyHistoryDeleteAsk),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(false),
              child: Text(s.cancel),
            ),
            TextButton(
              key: const Key('saved_record_delete_yes'),
              onPressed: () => Navigator.of(dialog).pop(true),
              child: Text(s.delete),
            ),
          ],
        ),
      );
      if (yes != true) return false;
      run = record.delete;
  }
  RecordChangeAnswer answer;
  try {
    answer = await run();
  } on Object {
    answer = const RecordChangeAnswer.notDone();
  }
  if (answer.told) return false;
  final undo = answer.undo;
  _tell(
    messenger,
    _words(answer.change, s, done: s.storyHistoryDone),
    action: undo == null
        ? null
        : SnackBarAction(
            label: s.stripUndo,
            onPressed: () async {
              RecordChange back;
              try {
                back = await undo();
              } on Object {
                back = RecordChange.notDone;
              }
              _tell(messenger, _words(back, s, done: s.stripUndone));
            },
          ),
  );
  return answer.change == RecordChange.done;
}

String _words(RecordChange c, AppLocalizations s, {required String done}) =>
    switch (c) {
      RecordChange.done => done,
      RecordChange.changedSince => s.storyHistoryUndoLate,
      RecordChange.notDone => s.storyHistoryNotDone,
    };

/// How long a bar with an undo stands; longer with a screen reader.
Duration undoBarTime(BuildContext context) =>
    Duration(seconds: MediaQuery.accessibleNavigationOf(context) ? 20 : 6);

void _tell(
  ScaffoldMessengerState messenger,
  String text, {
  SnackBarAction? action,
}) {
  if (!messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        action: action,
        // One with an action would stay, over the menu and the chat field of
        // every screen, until it is touched.
        persist: false,
        duration: undoBarTime(messenger.context),
      ),
    );
}

class _ChoiceDialog extends StatelessWidget {
  const _ChoiceDialog({required this.record});
  final SavedRecordActions record;

  @override
  Widget build(BuildContext context) => SimpleDialog(
    title: Text(AppLocalizations.of(context)!.storyHistoryCorrect),
    children: [
      for (final (i, name) in record.choices!.indexed)
        ListTile(
          key: ValueKey('saved_record_choice_${i + 1}'),
          title: Text(name),
          selected: record.value == i + 1,
          trailing: record.value == i + 1 ? const Icon(Icons.check) : null,
          onTap: () => Navigator.of(context).pop(i + 1.0),
        ),
    ],
  );
}

class _NumberDialog extends StatefulWidget {
  const _NumberDialog({required this.record});
  final SavedRecordActions record;

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  TextEditingController? _c;
  String _locale = '', _initial = '';
  bool _bad = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c != null) return;
    _locale = Localizations.localeOf(context).toString();
    final v = widget.record.value;
    // Two decimals are enough to type over; untouched text changes nothing.
    _initial = v == null
        ? ''
        : formNumber((v * 100).roundToDouble() / 100, _locale);
    _c = TextEditingController(text: _initial);
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  void _save() {
    if (_c!.text == _initial) return Navigator.of(context).pop();
    final n = readFormNumber(_c!.text, _locale);
    if (n == null || !n.isFinite || n <= 0) {
      setState(() => _bad = true);
      return;
    }
    Navigator.of(context).pop(n);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(s.storyHistoryCorrect),
      content: SingleChildScrollView(
        child: TextField(
          key: const Key('saved_record_value'),
          controller: _c,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: widget.record.title,
            suffixText: widget.record.unit,
            errorText: _bad ? s.storyHistoryNotDone : null,
          ),
          onSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        TextButton(
          key: const Key('saved_record_save'),
          onPressed: _save,
          child: Text(s.save),
        ),
      ],
    );
  }
}

class _TextDialog extends StatefulWidget {
  const _TextDialog({required this.record});
  final SavedRecordActions record;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _c = TextEditingController(text: widget.record.text);
  bool _bad = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _save() {
    final text = _c.text.trim();
    if (text.isEmpty) return setState(() => _bad = true);
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(s.storyHistoryCorrect),
      content: SingleChildScrollView(
        child: TextField(
          key: const Key('saved_record_value'),
          controller: _c,
          autofocus: true,
          minLines: 1,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            errorText: _bad ? s.storyHistoryNotDone : null,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        TextButton(
          key: const Key('saved_record_save'),
          onPressed: _save,
          child: Text(s.save),
        ),
      ],
    );
  }
}
