// L2-156: "Choose file" through the plugin of each phone, up to the message
// that opens the file window. On iOS a group without identifiers threw there
// and no window opened.
import 'dart:convert';

// ignore: depend_on_referenced_packages
import 'package:file_selector_android/file_selector_android.dart';
// ignore: depend_on_referenced_packages
import 'package:file_selector_ios/file_selector_ios.dart';
// ignore: depend_on_referenced_packages
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/source_file_import.dart';
import 'package:lifeos/features/import/domain/import_file_types.dart';
import 'package:lifeos/features/import/presentation/import_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _On implements SourceFileImport {
  @override
  bool get available => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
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
    SourceFileImports.current = _On();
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
      'application/zip',
      'text/plain',
      'application/pdf',
      'application/octet-stream',
    ]) {
      expect(asked, contains(type));
    }
  });

  test('every offered format has a name on every platform', () {
    for (final t in [...kImportFileTypes, kImportJsonFileType]) {
      expect(t.uniformTypeIdentifier, contains('.'), reason: t.extension);
      expect(t.mimeTypes, isNotEmpty, reason: t.extension);
    }
    for (final on in [true, false]) {
      final group = importTypeGroup(withSources: on);
      expect(group.uniformTypeIdentifiers, hasLength(group.extensions!.length));
    }
  });
}
