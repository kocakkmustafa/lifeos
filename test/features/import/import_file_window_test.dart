// L2-156: "Choose file" through the plugin of each phone, up to the message
// that opens the file window. On iOS a group without identifiers threw there
// and no window opened.
import 'dart:convert';
import 'dart:io';

// ignore: depend_on_referenced_packages, the plugin class of the phone is the thing under test
import 'package:file_selector_android/file_selector_android.dart';
// ignore: depend_on_referenced_packages, the plugin class of the phone is the thing under test
import 'package:file_selector_ios/file_selector_ios.dart';
// ignore: depend_on_referenced_packages, the plugin class of the phone is the thing under test
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/dayone_adapter.dart';
import 'package:lifeos/application/sources/file_adapters.dart';
import 'package:lifeos/application/sources/source_file_import.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/features/import/domain/import_file_guard.dart';
import 'package:lifeos/features/import/domain/import_file_types.dart';
import 'package:lifeos/features/import/domain/import_providers.dart';
import 'package:lifeos/features/import/domain/pdf_text_extraction.dart';
import 'package:lifeos/features/import/presentation/import_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _On implements SourceFileImport {
  _On(this.offered);

  @override
  final List<SourceId> offered;

  @override
  bool get available => offered.isNotEmpty;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoText implements PdfPageTextReader {
  const _NoText();

  @override
  Future<List<String>> readPages(
    Uint8List bytes, {
    required int maxPages,
  }) async =>
      throw const PdfTextExtractionFailure(PdfExtractFailure.noText, 'no text');
}

/// Opens the import screen, taps the button and returns what the platform was
/// asked, or null when it was never asked. The person closes the window.
Future<String?> _ask(
  WidgetTester tester,
  FileSelectorPlatform platform,
  String channel,
  Object? closed,
) async {
  final before = FileSelectorPlatform.instance;
  FileSelectorPlatform.instance = platform;
  addTearDown(() => FileSelectorPlatform.instance = before);
  String? asked;
  final name = 'dev.flutter.pigeon.$channel.FileSelectorApi.openFile';
  tester.binding.defaultBinaryMessenger.setMockMessageHandler(name, (m) async {
    asked = latin1.decode(
      m!.buffer.asUint8List(m.offsetInBytes, m.lengthInBytes),
    );
    return const StandardMessageCodec().encodeMessage([closed]);
  });
  addTearDown(
    () =>
        tester.binding.defaultBinaryMessenger.setMockMessageHandler(name, null),
  );
  await tester.pumpWidget(
    const ProviderScope(
      child: MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ImportScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final en = lookupAppLocalizations(const Locale('en'));
  await tester.tap(find.text(en.importPickFile));
  await tester.pumpAndSettle();
  expect(find.textContaining(en.appFailureUnknownWhat), findsNothing);
  expect(find.text(en.importPickFile), findsOneWidget);
  return asked;
}

void main() {
  tearDown(() => SourceFileImports.current = null);

  testWidgets('iPhone: the file window opens, with every offered format', (
    tester,
  ) async {
    final asked = await _ask(
      tester,
      FileSelectorIOS(),
      'file_selector_ios',
      const <String>[],
    );
    expect(asked, isNotNull);
    for (final id in [
      'public.comma-separated-values-text',
      'public.zip-archive',
      'public.plain-text',
      'com.adobe.pdf',
    ]) {
      expect(asked, contains(id));
    }
    expect(asked, isNot(contains('public.json')));
  });

  testWidgets('iPhone: a journal file is offered while its source is on', (
    tester,
  ) async {
    SourceFileImports.current = _On(const [kDaylioSourceId]);
    expect(
      await _ask(tester, FileSelectorIOS(), 'file_selector_ios', <String>[]),
      isNot(contains('public.json')),
      reason: 'another source reads no journal',
    );
    SourceFileImports.current = _On(const [kDayOneSourceId]);
    await tester.pumpWidget(const SizedBox());
    final asked = await _ask(
      tester,
      FileSelectorIOS(),
      'file_selector_ios',
      const <String>[],
    );
    expect(asked, contains('public.json'));
  });

  testWidgets('Android: a table is asked for by each of its names, and a file '
      'of unknown type stays open to choose', (tester) async {
    final asked = await _ask(
      tester,
      FileSelectorAndroid(),
      'file_selector_android',
      null,
    );
    for (final type in [
      'text/csv',
      'text/comma-separated-values',
      'application/csv',
      'application/vnd.ms-excel',
      'application/zip',
      'application/x-zip-compressed',
      'text/plain',
      'application/pdf',
      'application/octet-stream',
    ]) {
      expect(asked, contains(type));
    }
  });

  test('every offered format has the name Apple gives it, or any file', () {
    // developer.apple.com, Uniform Type Identifiers, system-declared types.
    const apple = {
      'csv': 'public.comma-separated-values-text',
      'zip': 'public.zip-archive',
      'txt': 'public.plain-text',
      'pdf': 'com.adobe.pdf',
      'json': 'public.json',
    };
    final group = importTypeGroup(withJournal: true);
    expect(group.extensions, unorderedEquals(apple.keys));
    for (final t in [...kImportFileTypes, kImportJsonFileType]) {
      expect(t.uniformTypeIdentifier, apple[t.extension] ?? 'public.data');
      expect(t.mimeTypes, isNotEmpty, reason: t.extension);
    }
  });

  final en = lookupAppLocalizations(const Locale('en'));

  /// Picks [file] on the screen, sources off.
  Future<void> pick(WidgetTester tester, XFile file) async {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          importFilePickerProvider.overrideWithValue((_) async => file),
          pdfTextExtractionServiceProvider.overrideWithValue(
            const PdfTextExtractionService(_NoText()),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ImportScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.importPickFile));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  XFile named(String name, List<int> bytes) => XFile.fromData(
    Uint8List.fromList(bytes),
    name: name,
    path: '/nonexistent/$name',
  );

  testWidgets('a PDF and an archive of unknown type are known by their '
      'content, not taken for a table', (tester) async {
    await pick(tester, named('statement.bin', latin1.encode('%PDF-1.7 x')));
    expect(find.text(en.importPdfNoText), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await pick(tester, named('Loop.bin', [0x50, 0x4B, 3, 4, 0, 0]));
    expect(find.text(en.srcImportFileError), findsOneWidget);
    expect(find.text(en.importPickFile), findsOneWidget);
  });

  testWidgets('a wrong file is refused in words, and another can be chosen', (
    tester,
  ) async {
    for (final (name, bytes) in [
      ('book.xls', [0xD0, 0xCF, 0x11, 0xE0, 0, 0, 44, 10]),
      ('empty.csv', <int>[]),
      ('settings.json', latin1.encode('{"a": 1, "b": 2}')),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await pick(tester, named(name, bytes));
      expect(find.text(en.srcImportFileError), findsOneWidget, reason: name);
      expect(find.text(en.importPickFile), findsOneWidget, reason: name);
    }
  });

  testWidgets('a file over the limit is called too large', (tester) async {
    await pick(
      tester,
      named('big.csv', Uint8List(ImportFileGuard.maxFileBytes + 1)),
    );
    expect(find.text(en.srcImportTooLarge), findsOneWidget);
    expect(find.textContaining(en.appFailureUnknownWhat), findsNothing);
  });

  testWidgets('iPhone: a table that is not UTF-8, on disk, is read', (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('import_window');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    final f = File('${dir.path}/bank.csv')
      ..writeAsBytesSync(latin1.encode('date,note\n2026-01-02,caf\xe9\n'));
    await pick(tester, XFile(f.path));
    expect(find.textContaining(en.appFailureUnknownWhat), findsNothing);
    expect(find.textContaining('2026-01-02'), findsWidgets);
  });
}
