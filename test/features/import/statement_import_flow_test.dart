// L2-155, L2-160 — a money statement on the import screen: the questions
// stand before the preview and nothing is chosen for the person; every
// amount is seen with its sign before the yes; a movement that may be saved
// already stays as it is unless the person says keep both; a PDF that does
// not read goes on the screen's own path. The way in is a stand-in here (its
// real binding is proved in test/app/di/statement_import_binding_test.dart).
// All files are invented.
import 'dart:convert';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/bank_statement_adapter.dart';
import 'package:lifeos/application/sources/source_file_import.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/domain/compute/import_parsers/bank_statement_parser.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart'
    show todayTransactionsProvider;
import 'package:lifeos/features/import/domain/import_providers.dart';
import 'package:lifeos/features/import/presentation/import_screen.dart';
import 'package:lifeos/features/import/presentation/source_import_flow.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart' show LifeButton;

StripItem _movement(
  int line,
  String day,
  int minor,
  String note, {
  bool income = false,
  bool maybe = false,
  String currency = 'USD',
}) {
  final at = DateTime(2026, 12, 7);
  final ref = SourceRecordRef(
    sourceId: kBankCsvSourceId,
    externalId: 'r$line',
    readAt: at,
    line: line,
  );
  return StripItem(
    itemId: sourceItemId(ref),
    alternatives: [
      StripAlternative(
        SourceExpenseProposal(
          ref: ref,
          base: ExpenseProposal(
            partIndex: -1,
            span: const SourceSpan(0, 0),
            income: income,
            amount: SourcedField(
              key: 'amount',
              spec: const MoneySpec(),
              value: Money(minor, currency),
            ),
            day: SourcedField(key: 'day', spec: const DaySpec(), value: day),
            note: SourcedField(
              key: 'note',
              spec: const TextSpec(),
              value: note,
            ),
            writtenAt: at,
          ),
        ),
        StoryInput(
          inputId: 'src:file',
          text: '',
          ownerRef: 'acct:a',
          writtenAt: at,
        ),
      ),
    ],
    verdict: kSourceVerdict,
    source: ref,
    duplicate: maybe ? SourceDuplicate.likely : SourceDuplicate.none,
    existing: maybe
        ? ExistingRecord(
            recordId: 'typed',
            kindId: ExpenseKind.kindId,
            summary: movementSummary(income, Money(minor, currency), day),
          )
        : null,
  );
}

class _Importer implements SourceFileImport {
  _Importer({this.needs = const StatementNeeds(), this.errors = const []});
  final StatementNeeds needs;

  /// The error of each preview in turn; after them it reads.
  final List<String> errors;
  final previewed = <SourceFile>[];
  FilePreview? saved;

  @override
  List<SourceId> get offered => kFileImportSources;
  @override
  bool get available => true;

  @override
  Future<FileQuestions> questions(SourceId id, SourceFile file) async =>
      FileQuestions(statement: needs);

  @override
  Future<FilePreview> preview(SourceId id, SourceFile file) async {
    previewed.add(file);
    final error = previewed.length <= errors.length
        ? errors[previewed.length - 1]
        : null;
    return FilePreview(
      sourceId: id,
      file: file,
      profileCurrency: 'USD',
      batch: SourceBatch(
        ownerRef: 'acct:a',
        status: SourceStatus(
          sourceId: id,
          state: error == null ? SourceState.ok : SourceState.error,
          errorCode: error,
        ),
        items: error != null
            ? const []
            : [
                _movement(3, '2026-12-02', 150000, 'SALARY', income: true),
                _movement(2, '2026-12-01', 1250, 'MARKET'),
                _movement(4, '2026-12-03', 450, 'CAFE', maybe: true),
                _movement(5, '2026-12-04', 9000, 'HOTEL', currency: 'EUR'),
              ],
      ),
    );
  }

  @override
  Future<FileSaved> save(FilePreview p) async {
    saved = p;
    return FileSaved(batch: p.batch, saved: p.toAdd);
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

final _en = lookupAppLocalizations(const Locale('en'));
const _all = StatementNeeds(
  sign: true,
  dateOrder: true,
  currency: true,
  decimal: true,
  account: true,
  accountMark: 'TR11 0001',
);

void main() {
  tearDown(() => SourceFileImports.current = null);

  void tall(WidgetTester t) {
    t.view.physicalSize = const Size(1170, 3200);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
  }

  Widget app(Widget home, {Locale locale = const Locale('en')}) => MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );

  Widget flow(
    _Importer imp, {
    SourceId id = kBankCsvSourceId,
    Locale locale = const Locale('en'),
  }) => app(
    SourceImportFlow(
      importer: imp,
      fileName: 'statement.csv',
      bytes: Uint8List.fromList(utf8.encode('x')),
      guess: RecognisedFile(FileGuess.source, id),
      routines: () async => const [],
    ),
    locale: locale,
  );

  final show = find.byKey(const ValueKey('src-show-preview'));
  bool open(WidgetTester t) => t.widget<LifeButton>(show).onPressed != null;

  Future<void> choose(WidgetTester t, String option, String label) async {
    await t.tap(find.byKey(ValueKey('src-statement-$option')));
    await t.pumpAndSettle();
    await t.tap(find.text(label).last);
    await t.pumpAndSettle();
  }

  testWidgets('every question stands before the preview; only the account has '
      'a suggestion; the preview opens when all are answered', (t) async {
    tall(t);
    final imp = _Importer(needs: _all);
    await t.pumpWidget(flow(imp));
    await t.pumpAndSettle();
    expect(imp.previewed, isEmpty, reason: 'nothing is read before');
    for (final q in [
      _en.srcErrAccount,
      _en.srcErrSignRule,
      _en.srcErrDateOrder,
      _en.srcErrCurrency,
      _en.srcStatementDecimal,
    ]) {
      expect(find.text(q), findsOneWidget, reason: q);
    }
    expect(find.text('TR11 0001'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(4), reason: 'nothing is chosen');
    expect(open(t), isFalse);

    await choose(t, BankOption.sign, _en.srcStatementSignMinus);
    await choose(t, BankOption.monthFirst, _en.srcStatementDayFirst);
    await choose(t, BankOption.currency, 'TRY');
    expect(open(t), isFalse);
    await choose(t, BankOption.decimal, '1.234,56');
    expect(open(t), isTrue);
    // An emptied account, or one without a letter or digit, is no answer.
    final account = find.byKey(const ValueKey('src-statement-account'));
    await t.enterText(account, ' - ');
    await t.pumpAndSettle();
    expect(open(t), isFalse);
    await t.enterText(account, 'My card');
    await t.pumpAndSettle();
    await t.tap(show);
    await t.pumpAndSettle();
    expect(imp.previewed.single.options, {
      BankOption.sign: 'negative_out',
      BankOption.monthFirst: 'false',
      BankOption.currency: 'TRY',
      BankOption.decimal: 'comma',
      BankOption.account: 'My card',
    });
    expect(find.byKey(const ValueKey('src-count-add')), findsOneWidget);
  });

  testWidgets('every movement is seen with its sign before the yes, in the '
      'order of the file, with the sums', (t) async {
    tall(t);
    final imp = _Importer();
    await t.pumpWidget(flow(imp));
    await t.pumpAndSettle();
    expect(find.text(_en.srcStatementCheck), findsOneWidget);
    expect(find.text('12/1/2026 · MARKET'), findsOneWidget);
    expect(find.text('−\$12.50'), findsOneWidget);
    expect(find.text('+\$1,500.00'), findsOneWidget);
    expect(
      t.getTopLeft(find.text('12/1/2026 · MARKET')).dy,
      lessThan(t.getTopLeft(find.text('12/2/2026 · SALARY')).dy),
    );
    expect(
      find.text(_en.srcStatementTotals('\$1,500.00', '\$12.50')),
      findsOneWidget,
    );
    // Another currency: counted with its reason, not among the movements.
    expect(find.text('1 · ${_en.srcImportReasonCurrency}'), findsOneWidget);
    expect(find.textContaining('HOTEL'), findsNothing);
    expect(imp.saved, isNull);
  });

  testWidgets('a movement that may be saved already stays as it is unless the '
      'person says keep both', (t) async {
    tall(t);
    final imp = _Importer();
    await t.pumpWidget(flow(imp));
    await t.pumpAndSettle();
    expect(find.text(_en.srcStatementMaybe), findsOneWidget);
    expect(find.text(_en.stripKeepExisting), findsOneWidget);
    expect(find.text(_en.srcImportSave(2)), findsOneWidget);
    await t.tap(find.byType(DropdownButton<bool>));
    await t.pumpAndSettle();
    await t.tap(find.text(_en.stripKeepBoth).last);
    await t.pumpAndSettle();
    expect(find.text(_en.srcImportSave(3)), findsOneWidget);
    expect(
      find.text(_en.srcStatementTotals('\$1,500.00', '\$17.00')),
      findsOneWidget,
    );
    await t.tap(find.byKey(const ValueKey('src-save')));
    await t.pumpAndSettle();
    expect(
      [
        for (final i in imp.saved!.batch.items)
          if (i.conflict == ConflictChoice.keepBoth) i.source!.line,
      ],
      [4],
    );
    expect(find.text(_en.srcImportSaved(3)), findsOneWidget);
  });

  testWidgets('an answer the file contradicts brings the questions back with '
      'the reason', (t) async {
    tall(t);
    final imp = _Importer(
      needs: const StatementNeeds(sign: true),
      errors: const [BankReadError.directionUnknown],
    );
    await t.pumpWidget(flow(imp));
    await t.pumpAndSettle();
    await choose(t, BankOption.sign, _en.srcStatementSignMinus);
    await t.tap(show);
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('src-ask-again')), findsOneWidget);
    await choose(t, BankOption.sign, _en.srcStatementSignPlus);
    await t.tap(show);
    await t.pumpAndSettle();
    expect(imp.previewed.last.options, {BankOption.sign: 'positive_out'});
    expect(find.byKey(const ValueKey('src-count-add')), findsOneWidget);
  });

  testWidgets('L2-241: the answer that all of it came in can be chosen, and a '
      'wrong answer is put right from the preview before anything is '
      'saved', (t) async {
    tall(t);
    final imp = _Importer(needs: const StatementNeeds(sign: true));
    await t.pumpWidget(flow(imp));
    await t.pumpAndSettle();
    await choose(t, BankOption.sign, _en.srcStatementSignPlus);
    await t.tap(show);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('src-back-to-questions')));
    await t.pumpAndSettle();
    expect(find.text(_en.srcErrSignRule), findsOneWidget);
    expect(find.text(_en.srcStatementSignPlus), findsOneWidget);
    await choose(t, BankOption.sign, _en.srcStatementSignAllIn);
    await t.tap(show);
    await t.pumpAndSettle();
    expect(
      [for (final f in imp.previewed) f.options[BankOption.sign]],
      ['positive_out', 'all_in'],
    );
    expect(imp.saved, isNull);
    await t.tap(find.byKey(const ValueKey('src-save')));
    await t.pumpAndSettle();
    expect(imp.saved!.file.options, {BankOption.sign: 'all_in'});
  });

  testWidgets('a statement without a question has no way back to one', (
    t,
  ) async {
    tall(t);
    await t.pumpWidget(flow(_Importer()));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('src-count-add')), findsOneWidget);
    expect(find.byKey(const ValueKey('src-back-to-questions')), findsNothing);
  });

  testWidgets('a locked PDF says so', (t) async {
    tall(t);
    await t.pumpWidget(
      flow(
        _Importer(errors: const [BankFileError.encrypted]),
        id: kBankPdfSourceId,
      ),
    );
    await t.pumpAndSettle();
    expect(find.text(_en.srcErrEncrypted), findsOneWidget);
  });

  testWidgets('a picked PDF comes here; one that does not read as a statement '
      'goes on the screen\'s own path when closed', (t) async {
    tall(t);
    SourceFileImports.current = _Importer(
      errors: const [BankReadError.wrongFormat],
    );
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          importFilePickerProvider.overrideWithValue(
            (_) async => XFile.fromData(
              Uint8List.fromList(utf8.encode('%PDF-1.7 made up')),
              name: 'statement.pdf',
            ),
          ),
        ],
        child: app(const ImportScreen()),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text(_en.importPickFile));
    await t.pumpAndSettle();
    expect(find.byType(SourceImportFlow), findsOneWidget);
    expect(find.text(_en.srcErrNotStatement), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('src-close')));
    // The own path reads the PDF in an isolate of its own.
    await t.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
    await t.pumpAndSettle();
    expect(find.byType(SourceImportFlow), findsNothing);
    // It answered in its own words (this made-up file is no PDF).
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
  });

  testWidgets('today\'s movements are read again when the import closes', (
    t,
  ) async {
    tall(t);
    SourceFileImports.current = _Importer();
    var reads = 0;
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          importFilePickerProvider.overrideWithValue(
            (_) async => XFile.fromData(
              Uint8List.fromList(utf8.encode('%PDF-1.7 made up')),
              name: 'statement.pdf',
            ),
          ),
          todayTransactionsProvider.overrideWith((ref) async {
            reads++;
            return const [];
          }),
        ],
        child: app(
          Consumer(
            builder: (_, ref, child) {
              ref.watch(todayTransactionsProvider);
              return child!;
            },
            child: const ImportScreen(),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(reads, 1);
    await t.tap(find.text(_en.importPickFile));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('src-save')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('src-close')));
    await t.pumpAndSettle();
    expect(find.byType(SourceImportFlow), findsNothing);
    expect(reads, 2);
  });

  testWidgets('Monarch says what its export cannot tell', (t) async {
    tall(t);
    await t.pumpWidget(flow(_Importer(), id: kMonarchSourceId));
    await t.pumpAndSettle();
    expect(find.text(_en.srcMonarchNote), findsOneWidget);
    expect(find.text('${_en.srcImportTitle} · Monarch'), findsOneWidget);
  });

  for (final locale in AppLocale.supported) {
    testWidgets('questions and movements fit a small phone in $locale', (
      t,
    ) async {
      t.view.physicalSize = const Size(320, 4000);
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.reset);
      final l = lookupAppLocalizations(locale);
      await t.pumpWidget(flow(_Importer(needs: _all), locale: locale));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.text(l.srcStatementDecimal), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(flow(_Importer(), locale: locale));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.text(l.srcStatementMaybe), findsOneWidget);
    });
  }
}
