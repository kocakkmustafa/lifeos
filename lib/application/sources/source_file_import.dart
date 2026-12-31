/// L2-156, L2-157, L2-159 — the one way in for a file of another app
/// (Daylio, Loop Habit Tracker, Day One, Streaks): the person picks a file,
/// the app recognises its source or asks, asks what only the person can say
/// (which routine a habit is, which mood a custom label is), shows the
/// preview with its counts (to add, already there, maybe there, not taken
/// with the reason), saves only after the person says yes, and one undo
/// takes the whole import back.
///
/// The file is untrusted: its size is checked before it is read, an archive
/// is refused when it has too many entries, a path that climbs out or starts
/// at the root, or a folder depth no export has; the adapters read only text
/// and JSON and list every other entry by name. Nothing here touches a
/// store: the preview is a read of the strip, the save is the strip's choose
/// (one gate write per record), the undo is [ImportRunUndo] of the run.
///
/// L2-155, L2-160 — a bank or card statement (CSV, PDF) and the Monarch
/// export go the same way with rules of their own: the person always says
/// which account a statement belongs to, a movement that may be saved
/// already is written only when the person says "keep both", a movement in
/// another currency than the profile's is counted and never written, and the
/// file is saved as ONE run ([BankStatementRun]) with one undo.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:lifeos/application/sources/bank_statement_adapter.dart';
import 'package:lifeos/application/sources/bank_statement_run.dart';
import 'package:lifeos/application/sources/dayone_adapter.dart';
import 'package:lifeos/application/sources/file_adapters.dart';
import 'package:lifeos/application/sources/import_run_undo.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/monarch_adapter.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/sources/streaks_adapter.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/application/story/kinds/journal_entry_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/domain/compute/import_parsers/import_parsers.dart'
    show detectFormat;
import 'package:lifeos/domain/compute/import_parsers/bank_statement_parser.dart'
    show BankReadError;
import 'package:lifeos/domain/compute/import_parsers/dayone_parser.dart'
    show DayOneReject;
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_duplicates.dart' show ConflictChoice;
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/features/import/domain/import_file_guard.dart';

/// The file sources of this way in, in the order the person is asked.
const kFileImportSources = [
  kDaylioSourceId,
  kLoopSourceId,
  kDayOneSourceId,
  kStreaksSourceId,
  kBankCsvSourceId,
  kBankPdfSourceId,
  kMonarchSourceId,
];

/// The statement sources of this way in: saved as one run per file.
const kStatementImportSources = {
  kBankCsvSourceId,
  kBankPdfSourceId,
  kMonarchSourceId,
};

/// A movement in another currency than the profile's: counted, never
/// written (no silent conversion).
const kRejectOtherCurrency = 'other_currency';

/// What [recogniseSourceFile] says about a file.
enum FileGuess {
  /// One of [kFileImportSources]: [RecognisedFile.sourceId] names it.
  source,

  /// A file of the import screen's own path (Fuelio, Drivvo, a PDF while
  /// the statement source is not offered): it goes on there.
  legacy,

  /// Not known: the person is asked.
  ask,
}

class RecognisedFile {
  const RecognisedFile(this.guess, [this.sourceId]);
  final FileGuess guess;
  final SourceId? sourceId;
}

/// Errors of the file as a whole, before any adapter reads it.
abstract final class FileImportError {
  /// An archive with a climbing or rooted path or a depth no export has.
  static const unsafeArchive = 'unsafe_archive';
}

/// Deepest folder an export of these apps has; deeper is refused.
const kMaxArchiveDepth = 8;

/// Entries an archive may have at most: the JSON files and the listed
/// attachments of a Day One export.
const kMaxArchiveNames =
    kDayOneMaxOtherFiles + ImportFileGuard.maxArchiveEntries;

bool _zip(Uint8List b) => b.length >= 2 && b[0] == 0x50 && b[1] == 0x4B;

bool _pdf(Uint8List b) =>
    b.length >= 4 && b[0] == 0x25 && b[1] == 0x50 && b[2] == 0x44;

/// Null when the archive's names are safe to hand on, else the error.
/// Only the central directory is read; no entry is unpacked here.
String? checkArchiveNames(Uint8List bytes) {
  final Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(bytes, verify: false);
  } on Object {
    return FileReadError.unreadable;
  }
  // A broken archive may read as one without entries.
  if (archive.isEmpty) return FileReadError.unreadable;
  if (archive.length > kMaxArchiveNames) return FileReadError.tooLarge;
  // The sizes the archive declares for its entries: above the guard's total
  // the file is refused before an entry is unpacked.
  var declared = 0;
  for (final f in archive) {
    declared += f.size;
    if (declared > ImportFileGuard.maxTotalUncompressedBytes) {
      return FileReadError.tooLarge;
    }
  }
  for (final f in archive) {
    final name = f.name.replaceAll('\\', '/');
    if (name.startsWith('/') || RegExp(r'^[A-Za-z]:').hasMatch(name)) {
      return FileImportError.unsafeArchive;
    }
    final parts = name.split('/');
    if (parts.contains('..')) return FileImportError.unsafeArchive;
    if (parts.where((p) => p.isNotEmpty).length > kMaxArchiveDepth + 1) {
      return FileImportError.unsafeArchive;
    }
  }
  return null;
}

/// Which source [bytes] (named [name]) are; never reads more than the
/// first line of a text or the names of an archive. A PDF is a statement
/// only while that source is among [offered].
RecognisedFile recogniseSourceFile(
  String name,
  Uint8List bytes, {
  Iterable<SourceId> offered = const [],
}) {
  const ask = RecognisedFile(FileGuess.ask);
  if (_pdf(bytes) || name.toLowerCase().endsWith('.pdf')) {
    return offered.contains(kBankPdfSourceId)
        ? const RecognisedFile(FileGuess.source, kBankPdfSourceId)
        : const RecognisedFile(FileGuess.legacy);
  }
  if (_zip(bytes)) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes, verify: false);
    } on Object {
      return ask;
    }
    final names = [
      for (final f in archive)
        if (f.isFile && !f.name.startsWith('__MACOSX/')) f.name,
    ];
    if (names.any(
      (n) => n == 'Checkmarks.csv' || n.endsWith('/Checkmarks.csv'),
    )) {
      return const RecognisedFile(FileGuess.source, kLoopSourceId);
    }
    if (names.any((n) => n.toLowerCase().endsWith('.json'))) {
      return const RecognisedFile(FileGuess.source, kDayOneSourceId);
    }
    return ask;
  }
  // A fuel log (Fuelio, Drivvo) goes on the import screen's own path, also
  // when it is not UTF-8 (an older export in Latin-1).
  bool legacyLog(String t) {
    final f = detectFormat(t);
    return f == 'fuelio' || f == 'drivvo';
  }

  final String text;
  try {
    text = utf8.decode(bytes);
  } on FormatException {
    return legacyLog(latin1.decode(bytes))
        ? const RecognisedFile(FileGuess.legacy)
        : ask;
  }
  final body = text.startsWith('\uFEFF') ? text.substring(1) : text;
  final trimmed = body.trimLeft();
  if (trimmed.startsWith('{') && trimmed.contains('"entries"')) {
    return const RecognisedFile(FileGuess.source, kDayOneSourceId);
  }
  if (legacyLog(body)) return const RecognisedFile(FileGuess.legacy);
  final first = body.split(RegExp(r'\r\n|\r|\n')).first.toLowerCase();
  final head = [for (final c in first.split(',')) c.trim().replaceAll('"', '')];
  if (head.contains('full_date') && head.contains('mood')) {
    return const RecognisedFile(FileGuess.source, kDaylioSourceId);
  }
  if (head.contains('entry_date') && head.contains('entry_type')) {
    return const RecognisedFile(FileGuess.source, kStreaksSourceId);
  }
  if (head.contains('original statement') && isMonarchHeader(first)) {
    return const RecognisedFile(FileGuess.source, kMonarchSourceId);
  }
  if (head.isNotEmpty &&
      head.first == 'date' &&
      name.toLowerCase().contains('checkmarks')) {
    return const RecognisedFile(FileGuess.source, kLoopSourceId);
  }
  return ask;
}

/// What only the person can say about a file before its preview.
class FileQuestions {
  const FileQuestions({
    this.habits = const [],
    this.moods = const [],
    this.statement = const StatementNeeds(),
  });

  /// Habits of the file not matched to a routine yet (Loop, Streaks).
  final List<String> habits;

  /// Mood labels of the file the app does not know (Daylio).
  final List<String> moods;

  /// What a statement leaves open (sign, date order, currency, separator,
  /// account).
  final StatementNeeds statement;

  bool get isEmpty => habits.isEmpty && moods.isEmpty && statement.isEmpty;
}

/// The preview of one file: the strip's batch and its counts.
class FilePreview {
  FilePreview({
    required this.sourceId,
    required this.file,
    required this.batch,
    this.profileCurrency,
  });
  final SourceId sourceId;
  final SourceFile file;
  final SourceBatch batch;

  /// The currency the finance store keeps its amounts in; only for a
  /// statement (null: not known, nothing of it can be saved).
  final String? profileCurrency;

  bool get isStatement => kStatementImportSources.contains(sourceId);

  /// A statement's movement in another currency than the profile's.
  bool _foreign(StripItem i) {
    if (!isStatement) return false;
    final p = i.proposal;
    return p is! ExpenseProposal || p.money?.currency != profileCurrency;
  }

  /// Items the save never writes: [kRejectOtherCurrency].
  Set<String> get notWritable => {
    for (final i in batch.items)
      if (_foreign(i)) i.itemId,
  };

  /// The movements of a statement to look at before the yes, as the file
  /// orders them: the new ones, and those that may be saved already.
  List<StripItem> get newMovements => _movements(SourceDuplicate.none);
  List<StripItem> get maybeMovements => _movements(SourceDuplicate.likely);

  List<StripItem> _movements(SourceDuplicate d) => !isStatement
      ? const []
      : ([
          for (final i in batch.items)
            if (i.duplicate == d && !_foreign(i)) i,
        ]..sort(
          (a, b) => (a.source?.line ?? 0).compareTo(b.source?.line ?? 0),
        ));

  /// The person's answer for one movement that may be saved already: keep
  /// the saved one (nothing written, the start value) or keep both.
  FilePreview answered(String itemId, {required bool keepBoth}) => FilePreview(
    sourceId: sourceId,
    file: file,
    profileCurrency: profileCurrency,
    batch: batch.withItems([
      for (final i in batch.items)
        i.itemId == itemId && i.duplicate == SourceDuplicate.likely
            ? i.copyWith(
                conflict: keepBoth
                    ? ConflictChoice.keepBoth
                    : ConflictChoice.keepExisting,
              )
            : i,
    ]),
  );

  /// The read's error code (nothing of the file is taken), else null.
  String? get error => batch.status.errorCode;

  /// Records the save writes: the new ones and those the person keeps
  /// beside the saved one.
  int get toAdd => batch.items.where((i) => i.canChoose && !_foreign(i)).length;

  /// Records the person holds already (read before, or the same thing).
  int get alreadyThere => batch.known;

  /// Records that may be there already: kept as they are, never written.
  int get maybeThere => batch.items
      .where(
        (i) =>
            i.duplicate == SourceDuplicate.likely &&
            i.conflict == ConflictChoice.keepExisting &&
            !_foreign(i),
      )
      .length;

  /// Rows not taken, by their reason (attachments apart).
  Map<String, int> get refused {
    final out = <String, int>{};
    for (final r in batch.rejects) {
      if (r.reason == DayOneReject.attachmentNotRead) continue;
      out[r.reason] = (out[r.reason] ?? 0) + 1;
    }
    final foreign = notWritable.length;
    if (foreign > 0) out[kRejectOtherCurrency] = foreign;
    return out;
  }

  int get refusedCount => refused.values.fold(0, (a, b) => a + b);

  /// Attachments of the file (photos, sounds): counted, never imported.
  int get attachments => batch.rejects
      .where((r) => r.reason == DayOneReject.attachmentNotRead)
      .length;
}

/// Why a record was not saved.
typedef NotSavedReason = ({StripNote note, String? refusal});

/// What a save did.
class FileSaved {
  const FileSaved({required this.batch, required this.saved});
  final SourceBatch batch;

  /// Records written now (a retry writes none a second time).
  final int saved;

  /// The account changed between the preview and the save and nothing was
  /// written; when some were written before the change, [saved] tells them
  /// and their undo stays.
  bool get otherOwner =>
      saved == 0 && batch.items.any((i) => i.note == StripNote.foreignOwner);

  /// Items the save did not write (refused, failed, another account), each
  /// with its note; duplicates of a retry are not among them.
  int get notSaved => _notSaved.length;

  Iterable<StripItem> get _notSaved => batch.items.where(
    (i) =>
        i.state == StripItemState.failed ||
        i.state == StripItemState.refused ||
        (i.state == StripItemState.open &&
            i.note != StripNote.none &&
            i.note != StripNote.duplicate),
  );

  /// [notSaved] by its reason: the strip's note and, for a refused write,
  /// the writer's code. Every item not saved is in exactly one group.
  Map<NotSavedReason, int> get notSavedBy {
    final out = <NotSavedReason, int>{};
    for (final i in _notSaved) {
      final reason = (
        note: i.note == StripNote.none ? StripNote.failed : i.note,
        refusal: i.note == StripNote.rejected ? i.refusal : null,
      );
      out[reason] = (out[reason] ?? 0) + 1;
    }
    return out;
  }
}

/// The way in, bound by `bindSourceFileImport` at the gate's start.
class SourceFileImport {
  SourceFileImport({
    required this.sources,
    required this.strip,
    required this.undoer,
    required this._activeOwner,
    this.statements,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Sources sources;
  final SourceStrip strip;
  final ImportRunUndo undoer;

  /// Writes a statement as one run; without it no statement is offered.
  final BankStatementRun? statements;
  final String Function() _activeOwner;
  final DateTime Function() _clock;

  /// The first day a file may name; the last is today ([_clock]).
  static final DateTime _from = DateTime(1970);

  /// The sources this way in can read now: none while the switch is off,
  /// and only one whose records have a bound kind to go to (a Daylio mood
  /// needs the measure kind with its mood check, a Loop or Streaks mark the
  /// habit check, a Day One entry the journal entry, a statement the expense
  /// kind with its finance store, which knows the movements saved already).
  List<SourceId> get offered => [
    for (final id in kFileImportSources)
      if (sources.byId(id) != null && _targetBound(id)) id,
  ];

  bool _targetBound(SourceId id) {
    final k = strip.kinds;
    switch (id) {
      case kDaylioSourceId:
        final m = k.byId(MeasureKind.kindId);
        return m is MeasureKind && m.checksDoubles(MeasureType.mood);
      case kLoopSourceId || kStreaksSourceId:
        return k.byId(HabitCheckKind.kindId) != null;
      case kDayOneSourceId:
        return k.byId(JournalEntryKind.kindId) != null;
      case kBankCsvSourceId || kBankPdfSourceId || kMonarchSourceId:
        final writer = k.byId(ExpenseKind.kindId)?.writer;
        return statements != null &&
            writer is ExpenseWriter &&
            writer.port != null;
    }
    return false;
  }

  bool get available => offered.isNotEmpty;

  /// Null when [file] may be read, else the error code: the size first,
  /// then the names of an archive.
  static String? checkFile(SourceFile file) {
    try {
      ImportFileGuard.checkFileSize(file.size);
    } on ImportFileRejected {
      return FileReadError.tooLarge;
    }
    if (file.size == 0) return FileReadError.empty;
    return _zip(file.bytes) ? checkArchiveNames(file.bytes) : null;
  }

  SourceReadRequest _request(SourceAdapter a, SourceFile file) =>
      SourceReadRequest(
        ownerRef: _activeOwner(),
        types: a.types,
        from: _from,
        to: _clock(),
        file: file,
      );

  /// The habits, mood labels and statement choices the person must answer
  /// for [file].
  Future<FileQuestions> questions(SourceId id, SourceFile file) async {
    final a = sources.byId(id);
    if (a == null || checkFile(file) != null) return const FileQuestions();
    if (a is BankStatementAdapter) {
      try {
        return FileQuestions(statement: await a.needs(file));
      } on Object {
        return const FileQuestions(); // the preview says why
      }
    }
    final SourceRead read;
    try {
      read = await a.read(_request(a, file), SourceCancelFlag());
    } on Object {
      return const FileQuestions();
    }
    final habits = <String>{};
    for (final rec in read.records) {
      if (rec.type != kFileHabitCheck) continue;
      final routine = rec.fields['routine'];
      final habit = '${rec.fields['habit'] ?? ''}'.trim();
      if (habit.isNotEmpty && (routine is! String || routine.isEmpty)) {
        habits.add(habit);
      }
    }
    final moods = <String>{
      for (final r in read.rejects)
        if (r.reason == FileRowReject.unknownMood &&
            (r.detail ?? '').trim().isNotEmpty)
          r.detail!.trim(),
    };
    return FileQuestions(
      habits: habits.toList()..sort(),
      moods: moods.toList()..sort(),
    );
  }

  /// The preview of [file] as [id]: reads, writes no record.
  Future<FilePreview> preview(SourceId id, SourceFile file) async {
    final owner = _activeOwner();
    final bad = checkFile(file);
    if (bad != null || sources.byId(id) == null) {
      return FilePreview(
        sourceId: id,
        file: file,
        batch: SourceBatch(
          ownerRef: owner,
          status: SourceStatus(
            sourceId: id,
            state: SourceState.notConnected,
            errorCode: bad ?? kRejectNoAdapter,
          ),
        ),
      );
    }
    final a = sources.byId(id)!;
    // The file's own account mark is only a suggestion: a statement without
    // the person's answer is not read, so one real account keeps one mark
    // across its files.
    if ((id == kBankCsvSourceId || id == kBankPdfSourceId) &&
        a is BankStatementAdapter &&
        normalAccount(file.options[BankOption.account] ?? '').isEmpty &&
        (await a.needs(file)).account) {
      return FilePreview(
        sourceId: id,
        file: file,
        batch: SourceBatch(
          ownerRef: owner,
          status: SourceStatus(
            sourceId: id,
            state: SourceState.error,
            errorCode: BankReadError.accountNeeded,
          ),
        ),
      );
    }
    final batch = await strip.read(
      id,
      _request(a, file),
      SourceCancelFlag(),
      offerUndone: true,
    );
    return FilePreview(
      sourceId: id,
      file: file,
      batch: batch,
      profileCurrency: kStatementImportSources.contains(id)
          ? await statements?.profileCurrency(owner)
          : null,
    );
  }

  /// Saves every new record of [p] after the person's yes. A retry of the
  /// same preview writes nothing twice; another account writes nothing. A
  /// statement is one run: all of its movements or none.
  Future<FileSaved> save(FilePreview p) async {
    final run = statements;
    if (p.isStatement && run == null) {
      throw StateError('no statement run is bound');
    }
    final out = p.isStatement
        ? await run!.choose(
            p.batch,
            p.file,
            ownerRefNow: _activeOwner(),
            except: p.notWritable,
          )
        : await strip.chooseAll(
            p.batch,
            ownerRefNow: _activeOwner(),
            now: _clock(),
          );
    // Only records written now: a duplicate the gate answered for a retry
    // was written before.
    var saved = 0;
    for (var i = 0; i < out.items.length; i++) {
      final now = out.items[i];
      if (p.batch.items[i].state != StripItemState.saved &&
          now.state == StripItemState.saved &&
          now.note != StripNote.duplicate) {
        saved++;
      }
    }
    return FileSaved(batch: out, saved: saved);
  }

  /// One undo of everything [s] saved, as one run. A statement has one
  /// journal row for all its movements: the report counts the movements.
  Future<RunUndoReport?> undo(FileSaved s) async {
    final r = await undoer.undoBatch(s.batch, ownerRefNow: _activeOwner());
    if (r == null ||
        !kStatementImportSources.contains(s.batch.status.sourceId)) {
      return r;
    }
    final n = s.batch.items
        .where((i) => i.state == StripItemState.saved && i.journalId != null)
        .length;
    return RunUndoReport(
      runId: r.runId,
      undone: r.undone * n,
      undoneNow: r.undoneNow * n,
      keptChanged: r.keptChanged * n,
      expired: r.expired * n,
      foreign: r.foreign * n,
      missing: r.missing * n,
      open: r.open * n,
      finished: r.finished,
      repeated: r.repeated,
      notOwner: r.notOwner,
    );
  }
}

/// The bound way in; null until the gate starts (and in tests).
abstract final class SourceFileImports {
  static SourceFileImport? current;
}
