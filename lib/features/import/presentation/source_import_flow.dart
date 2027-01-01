/// L2-156, L2-157, L2-159 — the screen of the one way in for a file of
/// another app (Daylio, Loop Habit Tracker, Day One, Streaks). The import
/// screen hands it the picked file's bytes (its copy is already removed):
/// the source is the one recognised, or the person is asked; then the
/// habits and mood labels only the person can answer; then the preview with
/// its counts; a save only after "yes"; one undo for the whole import.
///
/// L2-155, L2-160 — a bank or card statement and the Monarch export go the
/// same way; their questions, movements and the choice for a movement that
/// may be saved already are in `statement_import_view.dart`.
///
/// The screen pops `false` when the person says the file is from none of
/// these apps, or when a PDF does not read as a statement: the import screen
/// then goes on with its own path.
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lifeos/application/sources/bank_statement_adapter.dart';
import 'package:lifeos/application/sources/dayone_adapter.dart';
import 'package:lifeos/application/sources/file_adapters.dart';
import 'package:lifeos/application/sources/import_run_undo.dart';
import 'package:lifeos/application/sources/monarch_adapter.dart'
    show kRejectTransfer;
import 'package:lifeos/application/sources/source_file_import.dart';
import 'package:lifeos/application/sources/streaks_adapter.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart'
    show kMoodDayTaken;
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/domain/compute/import_parsers/bank_statement_parser.dart'
    show BankReadError, BankRowReject;
import 'package:lifeos/domain/compute/import_parsers/dayone_parser.dart'
    show DayOneReject;
import 'package:lifeos/domain/compute/import_parsers/streaks_parser.dart';
import 'package:lifeos/domain/sources/source_adapter.dart' show SourceFile;
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';
import 'package:lifeos/features/sources/source_status_view.dart'
    show sourceErrorText;
import 'package:lifeos/features/sources/statement_import_view.dart';
import 'package:lifeos/features/story/confirm_strip_view.dart'
    show stripNoteText;
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// A routine the person can match a habit to.
typedef RoutineChoice = ({String id, String name});

/// The app's name of a file source (brand names, never translated).
String sourceAppName(SourceId id) => switch (id) {
  kDaylioSourceId => 'Daylio',
  kLoopSourceId => 'Loop Habit Tracker',
  kDayOneSourceId => 'Day One',
  kStreaksSourceId => 'Streaks',
  kMonarchSourceId => 'Monarch',
  _ => id,
};

/// The name the person sees: the app's, or what a statement is called in
/// their language.
String sourceFileName(AppLocalizations l10n, SourceId id) => switch (id) {
  kBankCsvSourceId || kBankPdfSourceId => l10n.srcStatementName,
  _ => sourceAppName(id),
};

/// The person's words for a reason a row was not taken.
String sourceRejectText(AppLocalizations l10n, String reason) =>
    switch (reason) {
      FileRowReject.badDate => l10n.srcImportReasonDate,
      FileRowReject.unknownMood => l10n.srcImportReasonMood,
      FileRowReject.unknownValue ||
      StreaksReject.unknownValue ||
      BankRowReject.badNumber ||
      BankRowReject.ambiguousNumber ||
      BankRowReject.zeroAmount ||
      BankRowReject.noAmount => l10n.srcImportReasonValue,
      FileRowReject.outsidePeriod => l10n.srcImportReasonPeriod,
      FileRowReject.noTarget ||
      DayOneReject.emptyEntry => l10n.srcImportReasonNoTarget,
      FileRowReject.earlierMoodOfDay => l10n.srcImportReasonEarlierMood,
      StreaksReject.notMarked => l10n.srcImportReasonNotMarked,
      kStreaksMissed => l10n.srcImportReasonMissed,
      kStreaksSameDay => l10n.srcImportReasonSameDay,
      kRejectTransfer => l10n.srcImportReasonTransfer,
      kRejectOtherCurrency => l10n.srcImportReasonCurrency,
      _ => l10n.srcImportReasonOther,
    };

/// The person's words for a reason a chosen record was not saved.
String sourceNotSavedText(AppLocalizations l10n, NotSavedReason r) =>
    switch (r.refusal) {
      kMoodDayTaken => l10n.stripAlreadySavedThatDay,
      kHealthValueNotAllowed => l10n.healthConsentRefused,
      _ => stripNoteText(l10n, r.note) ?? l10n.stripFailed,
    };

enum _Stage { ask, busy, questions, preview, saved, undone, failed }

/// Read errors an answer of the person can put right: asked again.
const _askAgain = {
  BankReadError.signRuleNeeded,
  BankReadError.directionUnknown,
  BankReadError.currencyNeeded,
  BankReadError.dateOrderNeeded,
  BankReadError.accountNeeded,
};

/// The failed stage after a save that stopped with an error.
const kSaveStopped = 'save_stopped';

class SourceImportFlow extends StatefulWidget {
  const SourceImportFlow({
    super.key,
    required this.importer,
    required this.fileName,
    required this.bytes,
    required this.guess,
    required this.routines,
  });

  final SourceFileImport importer;
  final String fileName;
  final Uint8List bytes;
  final RecognisedFile guess;

  /// The person's active routines, for matching habits.
  final Future<List<RoutineChoice>> Function() routines;

  @override
  State<SourceImportFlow> createState() => _SourceImportFlowState();
}

class _SourceImportFlowState extends State<SourceImportFlow> {
  _Stage _stage = _Stage.busy;
  SourceId? _source;
  FileQuestions _questions = const FileQuestions();
  List<RoutineChoice> _routines = const [];
  final Map<String, String> _habitRoutine = {};
  final Map<String, int> _moodLevel = {};
  final Map<String, String> _statement = {};
  FilePreview? _preview;
  FileSaved? _saved;
  RunUndoReport? _undone;
  String? _error;
  SourceStatus? _errorStatus;
  bool _working = false;
  bool _undoStopped = false;

  @override
  void initState() {
    super.initState();
    final id = widget.guess.sourceId;
    if (widget.guess.guess == FileGuess.source &&
        id != null &&
        widget.importer.offered.contains(id)) {
      _start(id);
    } else {
      _stage = _Stage.ask;
    }
  }

  SourceFile _file() => SourceFile(
    name: widget.fileName,
    bytes: widget.bytes,
    options: {
      for (final e in _habitRoutine.entries)
        if (e.value.isNotEmpty) loopHabitOption(e.key): e.value,
      for (final e in _moodLevel.entries) daylioMoodOption(e.key): '${e.value}',
      ..._statement,
    },
  );

  Future<void> _start(SourceId id) async {
    setState(() {
      _source = id;
      _stage = _Stage.busy;
    });
    final bad = SourceFileImport.checkFile(_file());
    if (bad != null) return _fail(bad);
    final FileQuestions q;
    try {
      q = await widget.importer.questions(id, _file());
      if (!mounted) return;
      if (q.habits.isNotEmpty) {
        final r = await widget.routines();
        if (!mounted) return;
        _routines = r;
      }
    } on Object {
      return _fail(FileReadError.unreadable);
    }
    if (q.isEmpty) return _showPreview();
    // The account the file names stands as a suggestion; the person sees
    // and may change it before anything is read with it.
    if (q.statement.account && q.statement.accountMark != null) {
      _statement[BankOption.account] = q.statement.accountMark!;
    }
    setState(() {
      _questions = q;
      _stage = _Stage.questions;
    });
  }

  void _fail(String code, [SourceStatus? status]) {
    if (!mounted) return;
    setState(() {
      _error = code;
      _errorStatus = status;
      _stage = _Stage.failed;
    });
  }

  Future<void> _showPreview() async {
    setState(() => _stage = _Stage.busy);
    final FilePreview p;
    try {
      p = await widget.importer.preview(_source!, _file());
    } on Object {
      return _fail(FileReadError.unreadable);
    }
    if (!mounted) return;
    final error = p.error;
    if (error != null) {
      if (_askAgain.contains(error) && !_questions.statement.isEmpty) {
        // The answer does not fit the file (no amount has a minus): the
        // questions stand again with the reason.
        return setState(() {
          _errorStatus = p.batch.status;
          _stage = _Stage.questions;
        });
      }
      return _fail(error, p.batch.status);
    }
    setState(() {
      _errorStatus = null;
      _preview = p;
      _stage = _Stage.preview;
    });
  }

  Future<void> _save() async {
    final p = _preview;
    if (p == null || _working) return;
    setState(() => _working = true);
    try {
      final s = await widget.importer.save(p);
      if (!mounted) return;
      setState(() {
        _saved = s;
        _stage = _Stage.saved;
      });
    } on Object {
      // Records saved before the error stay; opening the file again shows
      // them as already there.
      _fail(kSaveStopped);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _undo() async {
    final s = _saved;
    if (s == null || _working) return;
    setState(() {
      _working = true;
      _undoStopped = false;
    });
    try {
      final r = await widget.importer.undo(s);
      if (!mounted) return;
      setState(() {
        _undone = r;
        _stage = _Stage.undone;
      });
    } on Object {
      // The plan of the run is kept: undo again carries it on.
      if (mounted) setState(() => _undoStopped = true);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = _source == null
        ? l10n.srcImportTitle
        : '${l10n.srcImportTitle} · ${sourceFileName(l10n, _source!)}';
    return LifeScreenScaffold(
      title: title,
      showBack: true,
      child: _stage == _Stage.busy
          ? Center(
              child: CircularProgressIndicator(
                color: LifePalette.of(context).accent,
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: switch (_stage) {
                _Stage.ask => _ask(context, l10n),
                _Stage.questions => _ask2(context, l10n),
                _Stage.preview => _previewView(context, l10n),
                _Stage.saved => _savedView(context, l10n),
                _Stage.undone => _undoneView(context, l10n),
                _Stage.failed => _failedView(context, l10n),
                _Stage.busy => const [],
              },
            ),
    );
  }

  Widget _text(BuildContext context, String s, {Key? key}) => Padding(
    padding: const EdgeInsets.only(bottom: LifeTokens.space3),
    child: Text(s, key: key, style: LifeType.body(context)),
  );

  List<Widget> _ask(BuildContext context, AppLocalizations l10n) => [
    _text(context, l10n.srcImportAsk),
    // A PDF never comes here to be asked: it is recognised by its content.
    for (final id in widget.importer.offered)
      if (id != kBankPdfSourceId)
        Padding(
          padding: const EdgeInsets.only(bottom: LifeTokens.space2),
          child: LifeButton.ghost(
            key: ValueKey('src-ask-$id'),
            label: sourceFileName(l10n, id),
            onPressed: () => _start(id),
          ),
        ),
    LifeButton.ghost(
      key: const ValueKey('src-ask-other'),
      label: l10n.srcImportAskOther,
      onPressed: () => Navigator.of(context).pop(false),
    ),
  ];

  List<Widget> _ask2(BuildContext context, AppLocalizations l10n) => [
    if (_questions.habits.isNotEmpty) ...[
      _text(context, l10n.srcImportHabits),
      for (final h in _questions.habits)
        Padding(
          padding: const EdgeInsets.only(bottom: LifeTokens.space2),
          child: Row(
            children: [
              Expanded(child: Text(h, style: LifeType.body(context))),
              DropdownButton<String>(
                key: ValueKey('src-habit-$h'),
                value: _habitRoutine[h] ?? '',
                items: [
                  DropdownMenuItem(value: '', child: Text(l10n.srcImportSkip)),
                  for (final r in _routines)
                    DropdownMenuItem(value: r.id, child: Text(r.name)),
                ],
                onChanged: (v) => setState(() => _habitRoutine[h] = v ?? ''),
              ),
            ],
          ),
        ),
    ],
    if (_questions.moods.isNotEmpty) ...[
      _text(context, l10n.srcImportMoods),
      for (final m in _questions.moods)
        Padding(
          padding: const EdgeInsets.only(bottom: LifeTokens.space2),
          child: Row(
            children: [
              Expanded(child: Text(m, style: LifeType.body(context))),
              DropdownButton<int>(
                key: ValueKey('src-mood-$m'),
                value: _moodLevel[m] ?? 0,
                items: [
                  DropdownMenuItem(value: 0, child: Text(l10n.srcImportSkip)),
                  for (var i = 1; i <= 5; i++)
                    DropdownMenuItem(value: i, child: Text('$i / 5')),
                ],
                onChanged: (v) => setState(() {
                  if (v == null || v == 0) {
                    _moodLevel.remove(m);
                  } else {
                    _moodLevel[m] = v;
                  }
                }),
              ),
            ],
          ),
        ),
    ],
    if (!_questions.statement.isEmpty) ...[
      if (_errorStatus case final s?)
        if (sourceErrorText(l10n, s) case final why?)
          _text(context, why, key: const ValueKey('src-ask-again')),
      StatementQuestionsView(
        needs: _questions.statement,
        answers: _statement,
        currencies: CurrencyService.supportedCurrencies,
        onAnswer: (option, value) => setState(() => _statement[option] = value),
      ),
    ],
    const SizedBox(height: LifeTokens.space3),
    LifeButton.accent(
      key: const ValueKey('src-show-preview'),
      label: l10n.srcImportShowPreview,
      onPressed: statementAnswered(_questions.statement, _statement)
          ? _showPreview
          : null,
    ),
  ];

  List<Widget> _previewView(BuildContext context, AppLocalizations l10n) {
    final p = _preview!;
    final refused = p.refused.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return [
      _text(context, l10n.srcImportPreviewNote),
      _text(
        context,
        l10n.srcImportToAdd(p.toAdd),
        key: const ValueKey('src-count-add'),
      ),
      _text(
        context,
        l10n.srcImportKnown(p.alreadyThere),
        key: const ValueKey('src-count-known'),
      ),
      if (p.maybeThere > 0)
        _text(
          context,
          l10n.srcImportMaybe(p.maybeThere),
          key: const ValueKey('src-count-maybe'),
        ),
      if (p.attachments > 0)
        _text(
          context,
          l10n.srcImportAttachments(p.attachments),
          key: const ValueKey('src-count-attachments'),
        ),
      _text(
        context,
        l10n.srcImportRefused(p.refusedCount),
        key: const ValueKey('src-count-refused'),
      ),
      for (final e in refused)
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: LifeTokens.space2),
          child: Text(
            '${e.value} · ${sourceRejectText(l10n, e.key)}',
            key: ValueKey('src-reason-${e.key}'),
            style: LifeType.caption(context),
          ),
        ),
      if (statementNote(l10n, p.sourceId) case final note?)
        _text(context, note, key: const ValueKey('src-statement-note')),
      const SizedBox(height: LifeTokens.space3),
      ...statementMovements(
        context,
        preview: p,
        onKeepBoth: _working
            ? null
            : (itemId, keepBoth) => setState(
                () => _preview = p.answered(itemId, keepBoth: keepBoth),
              ),
      ),
      if (p.toAdd == 0)
        _text(context, l10n.srcImportNothingNew)
      else
        LifeButton.accent(
          key: const ValueKey('src-save'),
          label: l10n.srcImportSave(p.toAdd),
          onPressed: _working ? null : _save,
        ),
      const SizedBox(height: LifeTokens.space2),
      // The movements show whether the answers fit: a wrong one is put right
      // here, before anything is saved.
      if (!_questions.statement.isEmpty)
        LifeButton.ghost(
          key: const ValueKey('src-back-to-questions'),
          label: l10n.backFabLabel,
          onPressed: _working
              ? null
              : () => setState(() => _stage = _Stage.questions),
        ),
      LifeButton.ghost(
        key: const ValueKey('src-cancel'),
        label: l10n.cancel,
        onPressed: () => Navigator.of(context).pop(true),
      ),
    ];
  }

  List<Widget> _savedView(BuildContext context, AppLocalizations l10n) {
    final s = _saved!;
    return [
      if (s.otherOwner)
        _text(context, l10n.srcImportOtherOwner)
      else
        _text(
          context,
          l10n.srcImportSaved(s.saved),
          key: const ValueKey('src-saved'),
        ),
      if (s.notSaved > 0)
        _text(
          context,
          l10n.srcImportNotSaved(s.notSaved),
          key: const ValueKey('src-not-saved'),
        ),
      for (final MapEntry(key: reason, value: n) in s.notSavedBy.entries)
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: LifeTokens.space2),
          child: Text(
            '$n · ${sourceNotSavedText(l10n, reason)}',
            key: ValueKey(
              'src-not-saved-${reason.refusal ?? reason.note.name}',
            ),
            style: LifeType.caption(context),
          ),
        ),
      if (_undoStopped)
        _text(
          context,
          l10n.srcImportUndoStopped,
          key: const ValueKey('src-undo-stopped'),
        ),
      if (!s.otherOwner && s.saved > 0)
        LifeButton.ghost(
          key: const ValueKey('src-undo'),
          label: l10n.srcImportUndo,
          onPressed: _working ? null : _undo,
        ),
      const SizedBox(height: LifeTokens.space2),
      LifeButton.accent(
        key: const ValueKey('src-close'),
        label: l10n.close,
        onPressed: () => Navigator.of(context).pop(true),
      ),
    ];
  }

  List<Widget> _undoneView(BuildContext context, AppLocalizations l10n) {
    final r = _undone;
    return [
      if (r == null)
        _text(
          context,
          l10n.srcImportNothingUndone,
          key: const ValueKey('src-undone'),
        )
      else if (r.notOwner)
        _text(
          context,
          l10n.srcImportUndoOtherOwner,
          key: const ValueKey('src-undone'),
        )
      else
        _text(
          context,
          l10n.srcImportUndone(r.undone),
          key: const ValueKey('src-undone'),
        ),
      if ((r?.keptChanged ?? 0) > 0)
        _text(context, l10n.srcImportKeptChanged(r!.keptChanged)),
      if ((r?.open ?? 0) > 0) ...[
        _text(
          context,
          l10n.srcImportUndoOpen(r!.open),
          key: const ValueKey('src-undo-open'),
        ),
        LifeButton.ghost(
          key: const ValueKey('src-undo-again'),
          label: l10n.srcImportUndo,
          onPressed: _working ? null : _undo,
        ),
      ],
      LifeButton.accent(
        key: const ValueKey('src-close'),
        label: l10n.close,
        onPressed: () => Navigator.of(context).pop(true),
      ),
    ];
  }

  List<Widget> _failedView(BuildContext context, AppLocalizations l10n) => [
    _text(context, switch (_error) {
      FileReadError.tooLarge => l10n.srcImportTooLarge,
      kSaveStopped => l10n.srcImportSaveStopped,
      _ => switch (_errorStatus) {
        final s? when kStatementImportSources.contains(s.sourceId) =>
          sourceErrorText(l10n, s) ?? l10n.srcImportFileError,
        _ => l10n.srcImportFileError,
      },
    }, key: const ValueKey('src-failed')),
    LifeButton.accent(
      key: const ValueKey('src-close'),
      label: l10n.close,
      // A file whose app the person named but that did not read as one goes
      // on the import screen's own path; a stopped save never does (it
      // would write twice).
      onPressed: () => Navigator.of(context).pop(
        !((widget.guess.guess == FileGuess.ask ||
                _source == kBankPdfSourceId) &&
            _error != kSaveStopped),
      ),
    ),
  ];
}
