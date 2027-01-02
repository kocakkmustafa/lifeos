// L2-156, L2-157, L2-159 — the person's way in, on the import screen: with
// the file sources on, "pick a file" with a Daylio export opens the preview
// with its counts, nothing is saved before "yes", one undo after the save;
// the picker's copy is gone at once. A file of no known app is asked, and
// "none of these" goes on with the screen's own path; a Loop file asks for
// the routine of each habit and hands the answer to the preview. The way in
// is a stand-in here (its real gate and binding are proved in
// test/app/di/source_file_import_binding_test.dart). All files are invented.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/story_writes.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/application/sources/bank_statement_adapter.dart'
    show kBankPdfSourceId;
import 'package:lifeos/application/sources/file_adapters.dart';
import 'package:lifeos/application/sources/import_run_undo.dart';
import 'package:lifeos/application/sources/source_file_import.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart'
    show kMoodDayTaken;
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/import/domain/import_providers.dart';
import 'package:lifeos/features/import/presentation/import_screen.dart';
import 'package:lifeos/features/import/presentation/source_import_flow.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _CachePath extends PathProviderPlatform {
  _CachePath(this.cache);
  final Directory cache;
  @override
  Future<String?> getTemporaryPath() async => cache.path;
}

StripItem _item(String day, {StripItemState state = StripItemState.open}) {
  final ref = SourceRecordRef(
    sourceId: kLoopSourceId,
    externalId: 'x-$day',
    readAt: DateTime(2026, 12, 7),
    line: 2,
  );
  return StripItem(
    itemId: sourceItemId(ref),
    alternatives: [
      StripAlternative(
        HabitCheckProposal(
          ref: ref,
          routineId: 'r-1',
          habit: 'Read',
          day: day,
          skipped: false,
        ),
        StoryInput(
          inputId: 'src:file',
          text: '',
          ownerRef: 'acct:a',
          writtenAt: DateTime(2026, 12, 7),
        ),
      ),
    ],
    verdict: kSourceVerdict,
    source: ref,
    state: state,
    journalId: state == StripItemState.saved ? 'j-$day' : null,
  );
}

SourceBatch _batch(List<StripItem> items, List<SourceReject> rejects) =>
    SourceBatch(
      ownerRef: 'acct:a',
      status: const SourceStatus(
        sourceId: kLoopSourceId,
        state: SourceState.ok,
      ),
      items: items,
      rejects: rejects,
    );

/// A stand-in way in: what the screen asked, and canned answers.
class _Importer implements SourceFileImport {
  _Importer({
    this.habits = const [],
    this.saveThrows = false,
    this.saved,
    this.undone = const RunUndoReport(runId: 'run:x', undone: 2),
    this.previewError,
  });
  final List<String> habits;
  final bool saveThrows;
  final FileSaved? saved;
  final RunUndoReport? undone;
  final String? previewError;
  final calls = <String>[];
  SourceFile? previewed;

  @override
  List<SourceId> get offered => kFileImportSources;
  @override
  bool get available => true;

  @override
  Future<FileQuestions> questions(SourceId id, SourceFile file) async {
    calls.add('questions $id');
    return FileQuestions(habits: habits);
  }

  @override
  Future<FilePreview> preview(SourceId id, SourceFile file) async {
    calls.add('preview $id');
    previewed = file;
    if (previewError != null) {
      return FilePreview(
        sourceId: id,
        file: file,
        batch: SourceBatch(
          ownerRef: 'acct:a',
          status: SourceStatus(
            sourceId: id,
            state: SourceState.error,
            errorCode: previewError,
          ),
        ),
      );
    }
    return FilePreview(
      sourceId: id,
      file: file,
      batch: _batch(
        [_item('2026-12-06'), _item('2026-12-05')],
        const [SourceReject(4, FileRowReject.badDate)],
      ),
    );
  }

  @override
  Future<FileSaved> save(FilePreview p) async {
    calls.add('save');
    if (saveThrows) throw StateError('disk');
    if (saved != null) return saved!;
    return FileSaved(
      batch: _batch([
        _item('2026-12-06', state: StripItemState.saved),
        _item('2026-12-05', state: StripItemState.saved),
      ], const []),
      saved: 2,
    );
  }

  @override
  Future<RunUndoReport?> undo(FileSaved s) async {
    calls.add('undo');
    return undone;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

const _daylio =
    'full_date,date,weekday,time,mood,activities,note_title,note\n'
    '2026-12-06,6 Dec,Sunday,21:00,good,walk,,A calm day\n';

final _en = lookupAppLocalizations(const Locale('en'));

Widget _app(Widget home, {List<Override> overrides = const []}) =>
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

void main() {
  tearDown(() => SourceFileImports.current = null);

  Future<void> pick(WidgetTester tester, XFile file) async {
    tester.view.physicalSize = const Size(1170, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    // The screen's own path asks the store which records were deleted.
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      _app(
        const ImportScreen(),
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          importFilePickerProvider.overrideWithValue((_) async => file),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(_en.importPickFile));
    await tester.pumpAndSettle();
  }

  testWidgets('a Daylio file: preview with counts, nothing saved before yes, '
      'one undo; the picker\'s copy is removed', (tester) async {
    final imp = _Importer();
    SourceFileImports.current = imp;
    final previous = PathProviderPlatform.instance;
    final cache = Directory.systemTemp.createTempSync('lifeos_src_import_');
    PathProviderPlatform.instance = _CachePath(cache);
    addTearDown(() {
      PathProviderPlatform.instance = previous;
      cache.deleteSync(recursive: true);
    });
    final copy = File(
      '${cache.path}/1b4e28ba-2fa1-31d2-883f-0016d3cca427/daylio_export.csv',
    )..createSync(recursive: true);
    await pick(
      tester,
      XFile.fromData(
        Uint8List.fromList(utf8.encode(_daylio)),
        name: 'daylio_export.csv',
        path: copy.path,
      ),
    );
    expect(find.byType(SourceImportFlow), findsOneWidget);
    expect(copy.existsSync(), isFalse);
    expect(imp.calls, [
      'questions $kDaylioSourceId',
      'preview $kDaylioSourceId',
    ]);
    expect(find.text(_en.srcImportPreviewNote), findsOneWidget);
    expect(find.text(_en.srcImportToAdd(2)), findsOneWidget);
    expect(find.text(_en.srcImportKnown(0)), findsOneWidget);
    expect(find.text(_en.srcImportRefused(1)), findsOneWidget);
    expect(find.text('1 · ${_en.srcImportReasonDate}'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('src-save')));
    await tester.pumpAndSettle();
    expect(imp.calls.last, 'save');
    expect(find.text(_en.srcImportSaved(2)), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('src-undo')));
    await tester.pumpAndSettle();
    expect(imp.calls.last, 'undo');
    expect(find.text(_en.srcImportUndone(2)), findsOneWidget);
    final before = storyWrites.value;
    await tester.tap(find.byKey(const ValueKey('src-close')));
    await tester.pumpAndSettle();
    expect(find.byType(SourceImportFlow), findsNothing);
    // The area lists are read again once the flow is left.
    expect(storyWrites.value, greaterThan(before));
  });

  testWidgets('cancel on the preview saves nothing', (tester) async {
    final imp = _Importer();
    SourceFileImports.current = imp;
    await pick(
      tester,
      XFile.fromData(
        Uint8List.fromList(utf8.encode(_daylio)),
        name: 'daylio_export.csv',
      ),
    );
    await tester.tap(find.byKey(const ValueKey('src-cancel')));
    await tester.pumpAndSettle();
    expect(find.byType(SourceImportFlow), findsNothing);
    expect(imp.calls, isNot(contains('save')));
  });

  testWidgets('a file of no known app is asked; "none of these" goes on with '
      'the screen\'s own path', (tester) async {
    final imp = _Importer();
    SourceFileImports.current = imp;
    await pick(
      tester,
      XFile.fromData(
        Uint8List.fromList(utf8.encode('when,what\n2026-12-01,tea\n')),
        name: 'notes.csv',
      ),
    );
    expect(find.text(_en.srcImportAsk), findsOneWidget);
    for (final id in kFileImportSources) {
      expect(
        find.byKey(ValueKey('src-ask-$id')),
        // A PDF is known by its content and never asked, so this table is
        // not offered as one.
        id == kBankPdfSourceId ? findsNothing : findsOneWidget,
        reason: id,
      );
    }
    await tester.tap(find.byKey(const ValueKey('src-ask-other')));
    await tester.pumpAndSettle();
    // The general table's mapping step of the old path raises a debug-only
    // layout notice of its own (a list tile on a coloured box); not this
    // row's screen, taken here so that it does not hide the result.
    tester.takeException();
    expect(find.byType(SourceImportFlow), findsNothing);
    expect(imp.calls, isEmpty);
    // The screen's own path went on: the pick step is gone.
    expect(find.text(_en.importPickFile), findsNothing);
  });

  testWidgets('without the way in (switch off) the screen keeps its own path', (
    tester,
  ) async {
    await pick(
      tester,
      XFile.fromData(
        Uint8List.fromList(utf8.encode(_daylio)),
        name: 'daylio_export.csv',
      ),
    );
    expect(find.byType(SourceImportFlow), findsNothing);
  });

  testWidgets('a Loop file asks which routine each habit is; the answer goes '
      'to the preview', (tester) async {
    final imp = _Importer(habits: const ['Read']);
    await tester.pumpWidget(
      _app(
        SourceImportFlow(
          importer: imp,
          fileName: 'Checkmarks.csv',
          bytes: Uint8List.fromList(
            utf8.encode('Date,Read,\n2026-12-06,YES_MANUAL,\n'),
          ),
          guess: const RecognisedFile(FileGuess.source, kLoopSourceId),
          routines: () async => [(id: 'r-1', name: 'Morning read')],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(_en.srcImportHabits), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('src-habit-Read')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Morning read').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('src-show-preview')));
    await tester.pumpAndSettle();
    expect(imp.previewed!.options, {loopHabitOption('Read'): 'r-1'});
    expect(find.text(_en.srcImportToAdd(2)), findsOneWidget);
  });

  testWidgets('a file too large is refused before any read', (tester) async {
    final imp = _Importer();
    await tester.pumpWidget(
      _app(
        SourceImportFlow(
          importer: imp,
          fileName: 'big.csv',
          bytes: Uint8List(26 * 1024 * 1024),
          guess: const RecognisedFile(FileGuess.source, kDaylioSourceId),
          routines: () async => const [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(_en.srcImportTooLarge), findsOneWidget);
    expect(imp.calls, isEmpty);
  });

  Widget flow(_Importer imp) => _app(
    SourceImportFlow(
      importer: imp,
      fileName: 'daylio_export.csv',
      bytes: Uint8List.fromList(utf8.encode(_daylio)),
      guess: const RecognisedFile(FileGuess.source, kDaylioSourceId),
      routines: () async => const [],
    ),
  );

  Future<void> saveIt(WidgetTester t) async {
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('src-save')));
    await t.pumpAndSettle();
  }

  testWidgets('a save that throws leaves the busy state and says the save '
      'stopped', (t) async {
    final imp = _Importer(saveThrows: true);
    await t.pumpWidget(flow(imp));
    await saveIt(t);
    expect(find.text(_en.srcImportSaveStopped), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a partial save: the records written are told with their undo, '
      'the rest counted as not saved', (t) async {
    final imp = _Importer(
      saved: FileSaved(
        batch: _batch([
          _item('2026-12-06', state: StripItemState.saved),
          _item('2026-12-05').copyWith(note: StripNote.foreignOwner),
        ], const []),
        saved: 1,
      ),
    );
    await t.pumpWidget(flow(imp));
    await saveIt(t);
    expect(find.text(_en.srcImportOtherOwner), findsNothing);
    expect(find.text(_en.srcImportSaved(1)), findsOneWidget);
    expect(find.text(_en.srcImportNotSaved(1)), findsOneWidget);
    expect(find.byKey(const ValueKey('src-undo')), findsOneWidget);
    expect(find.text('1 · ${_en.stripNoteForeignOwner}'), findsOneWidget);
  });

  testWidgets('every record not saved is told with its reason, by group', (
    t,
  ) async {
    final items = [
      _item('2026-12-01').copyWith(note: StripNote.noGate),
      _item('2026-12-02').copyWith(note: StripNote.noGate),
      _item(
        '2026-12-03',
      ).copyWith(note: StripNote.rejected, refusal: kMoodDayTaken),
      _item('2026-12-04').copyWith(note: StripNote.rejected, refusal: 'value'),
      _item('2026-12-05', state: StripItemState.failed),
    ];
    final saved = FileSaved(batch: _batch(items, const []), saved: 0);
    expect(saved.notSavedBy.values.fold(0, (a, b) => a + b), saved.notSaved);
    await t.pumpWidget(flow(_Importer(saved: saved)));
    await saveIt(t);
    expect(find.text(_en.srcImportNotSaved(5)), findsOneWidget);
    for (final line in [
      '2 · ${_en.stripNoteNoGate}',
      '1 · ${_en.stripAlreadySavedThatDay}',
      '1 · ${_en.stripNoteRejected}',
      '1 · ${_en.stripFailed}',
    ]) {
      expect(find.text(line), findsOneWidget, reason: line);
    }
  });

  testWidgets('the account changed before the save: nothing written, no undo', (
    t,
  ) async {
    final imp = _Importer(
      saved: FileSaved(
        batch: _batch([
          _item('2026-12-06').copyWith(note: StripNote.foreignOwner),
        ], const []),
        saved: 0,
      ),
    );
    await t.pumpWidget(flow(imp));
    await saveIt(t);
    expect(find.text(_en.srcImportOtherOwner), findsOneWidget);
    expect(find.byKey(const ValueKey('src-undo')), findsNothing);
  });

  testWidgets('an undo of another account, or with nothing left, says so', (
    t,
  ) async {
    final other = _Importer(
      undone: const RunUndoReport(runId: 'run:x', notOwner: true),
    );
    await t.pumpWidget(flow(other));
    await saveIt(t);
    await t.tap(find.byKey(const ValueKey('src-undo')));
    await t.pumpAndSettle();
    expect(find.text(_en.srcImportUndoOtherOwner), findsOneWidget);

    await t.pumpWidget(const SizedBox());
    final none = _Importer(undone: null);
    await t.pumpWidget(flow(none));
    await saveIt(t);
    await t.tap(find.byKey(const ValueKey('src-undo')));
    await t.pumpAndSettle();
    expect(find.text(_en.srcImportNothingUndone), findsOneWidget);
  });

  testWidgets('a file the person named that does not read as that app: close '
      'hands it back to the screen\'s own path; a stopped save never does', (
    tester,
  ) async {
    final imp = _Importer(previewError: FileReadError.wrongFormat);
    SourceFileImports.current = imp;
    await pick(
      tester,
      XFile.fromData(
        Uint8List.fromList(utf8.encode('when,what\n2026-12-01,tea\n')),
        name: 'notes.csv',
      ),
    );
    await tester.tap(find.byKey(const ValueKey('src-ask-$kDaylioSourceId')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('src-failed')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('src-close')));
    await tester.pumpAndSettle();
    tester.takeException();
    expect(find.byType(SourceImportFlow), findsNothing);
    // The screen's own path went on with the file: the pick step is gone.
    expect(find.text(_en.importPickFile), findsNothing);

    // A stopped save closes the import: the pick step stays.
    SourceFileImports.current = _Importer(saveThrows: true);
    await tester.pumpWidget(const SizedBox());
    await pick(
      tester,
      XFile.fromData(
        Uint8List.fromList(utf8.encode('when,what\n2026-12-01,tea\n')),
        name: 'notes.csv',
      ),
    );
    await tester.tap(find.byKey(const ValueKey('src-ask-$kDaylioSourceId')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('src-save')));
    await tester.pumpAndSettle();
    expect(find.text(_en.srcImportSaveStopped), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('src-close')));
    await tester.pumpAndSettle();
    expect(find.byType(SourceImportFlow), findsNothing);
    expect(find.text(_en.importPickFile), findsOneWidget);
  });

  testWidgets(
    'with the way in bound, a Fuelio log goes straight on the '
    'screen\'s own path (vehicle records): nothing asked, nothing read here',
    (tester) async {
      final imp = _Importer();
      SourceFileImports.current = imp;
      await pick(
        tester,
        XFile.fromData(
          Uint8List.fromList(
            utf8.encode('"## Vehicle"\nName\n"Car"\n## Log\n'),
          ),
          name: 'fuelio.csv',
        ),
      );
      tester.takeException();
      expect(find.byType(SourceImportFlow), findsNothing);
      expect(find.text(_en.srcImportAsk), findsNothing);
      expect(imp.calls, isEmpty);
      expect(find.text(_en.importPickFile), findsNothing);
    },
  );
}
