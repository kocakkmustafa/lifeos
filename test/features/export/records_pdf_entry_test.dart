// L2-049: the readable PDF is offered free on the full export screen and
// next to CSV and JSON; its words follow the app language; it stays usable
// with very large text on a small screen; the file is gone after sharing.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/core/export/records_pdf_service.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/export/export_screen.dart';
import 'package:lifeos/features/export/full_export_actions.dart';
import 'package:lifeos/features/export/presentation/full_export_screen.dart';
import 'package:lifeos/features/export/records_pdf_labels.dart';
import 'package:lifeos/l10n/app_localizations.dart';

Uint8List _zip() {
  final archive = Archive();
  void add(String path, Object json) {
    final bytes = utf8.encode(jsonEncode(json));
    archive.addFile(ArchiveFile(path, bytes.length, bytes));
  }

  add('db/courses.json', [
    {'id': 1, 'title': 'Piano', 'date': '2026-12-20'},
  ]);
  add('manifest.json', {
    'exported_at': '2026-12-24T09:00:00.000Z',
    'files': [
      {'path': 'db/courses.json', 'type': 'drift_table'},
    ],
    'errors': const [],
  });
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

void main() {
  late Directory tmp;
  setUp(() async => tmp = await Directory.systemTemp.createTemp('rec_pdf'));
  tearDown(() async {
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  Future<bool> outputExists() =>
      Directory('${tmp.path}/${RealFullExportActions.outputDirName}').exists();

  test('the real action writes a PDF from the readable export and the '
      'file is gone after sharing', () async {
    var sharedName = '';
    var sharedHead = '';
    final actions = RealFullExportActions(
      buildZip: (_) async => _zip(),
      tempDir: () async => tmp,
      clock: () => DateTime(2026, 12, 24),
      shareFile: (file, _) async {
        sharedName = file.path.split('/').last;
        sharedHead = ascii.decode((await file.readAsBytes()).sublist(0, 5));
      },
    );
    final file = await actions.createPdf(labels: RecordsPdfLabels.english);
    await actions.shareAndCleanup(file);
    expect(sharedName, 'lifeos-kayitlar-2026-12-24.pdf');
    expect(sharedHead, '%PDF-');
    expect(await outputExists(), isFalse);
  });

  test('a failure while drawing leaves no file behind', () async {
    final actions = RealFullExportActions(
      buildZip: (_) async => Uint8List.fromList([1, 2, 3]),
      tempDir: () async => tmp,
      shareFile: (_, _) async {},
    );
    await expectLater(
      actions.createPdf(labels: RecordsPdfLabels.english),
      throwsA(anything),
    );
    expect(await outputExists(), isFalse);
  });

  test('an account switch while the PDF is drawn cancels it and leaves no '
      'file', () async {
    ScopeService.setCurrentUserId('user-A');
    addTearDown(() => ScopeService.setCurrentUserId(null));
    final actions = RealFullExportActions(
      buildZip: (_) async => _zip(),
      buildPdf: (_) async {
        ScopeService.setCurrentUserId('user-B');
        return Uint8List.fromList(ascii.encode('%PDF-1.4'));
      },
      tempDir: () async => tmp,
      shareFile: (_, _) async => fail('nothing may be shared'),
    );
    await expectLater(
      actions.createPdf(labels: RecordsPdfLabels.english),
      throwsA(isA<BackupOperationCancelled>()),
    );
    expect(await outputExists(), isFalse);
  });

  test('words of the PDF follow the app language; scripts the font cannot '
      'draw get the English frame', () {
    expect(recordsPdfLabelsOf(const Locale('tr')).title, 'Kayıtlarım');
    expect(recordsPdfLabelsOf(const Locale('tr')).recordCount(3), '3 kayıt');
    expect(recordsPdfLabelsOf(const Locale('de')).recordCount(1), '1 Eintrag');
    for (final code in recordsPdfEnglishFrame) {
      expect(
        recordsPdfLabelsOf(Locale(code)).title,
        'My records',
        reason: code,
      );
    }
  });

  Widget fullScreen(
    FullExportActions actions, {
    Locale locale = const Locale('en'),
  }) => ProviderScope(
    overrides: [
      fullExportActionsProvider.overrideWithValue(actions),
      premiumServiceProvider.overrideWith(
        (ref) => throw StateError('the PDF has no paywall'),
      ),
    ],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const FullExportScreen(),
    ),
  );

  testWidgets('full export screen: the PDF button is free, makes the PDF in '
      'the app language and shares it', (tester) async {
    RecordsPdfLabels? used;
    var shared = 0;
    final actions = RealFullExportActions(
      buildZip: (_) async => _zip(),
      buildPdf: (labels) async {
        used = labels;
        return Uint8List.fromList(ascii.encode('%PDF-1.4'));
      },
      tempDir: () async => tmp,
      shareFile: (_, _) async => shared++,
    );
    await tester.pumpWidget(fullScreen(actions, locale: const Locale('tr')));
    final l10n = AppLocalizations.of(
      tester.element(find.byType(FullExportScreen)),
    )!;
    expect(find.text(l10n.recordsPdfButton), findsOneWidget);
    expect(find.byIcon(Icons.lock), findsNothing);
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('records-pdf-button')));
    });
    // The file is removed after sharing: wait until the screen has finished,
    // not only until the share was called.
    final working = find.byType(LinearProgressIndicator);
    for (var i = 0; i < 400; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump();
      if (shared > 0 && working.evaluate().isEmpty) break;
    }
    await tester.pumpAndSettle();
    expect(shared, 1);
    expect(used?.title, 'Kayıtlarım');
    expect(await tester.runAsync(outputExists), isFalse);
    expect(find.byKey(const ValueKey('full-export-error')), findsNothing);
  });

  testWidgets('full export screen: very large text on a small screen keeps '
      'both buttons reachable without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final actions = RealFullExportActions(
      buildZip: (_) async => _zip(),
      tempDir: () async => tmp,
      shareFile: (_, _) async {},
    );
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 568),
          textScaler: TextScaler.linear(3),
        ),
        child: fullScreen(actions),
      ),
    );
    await tester.pumpAndSettle();
    for (final key in ['full-export-button', 'records-pdf-button']) {
      final button = find.byKey(ValueKey(key));
      await tester.scrollUntilVisible(
        button,
        150,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(button).bottom, lessThanOrEqualTo(568));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('export screen: a row next to CSV and JSON opens the full '
      'export screen', (tester) async {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      initialLocation: '/settings/export',
      routes: [
        GoRoute(
          path: '/settings/export',
          builder: (_, _) => const ExportScreen(),
        ),
        GoRoute(
          path: '/settings/export-all',
          builder: (_, _) => const Scaffold(body: Text('full export')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pump();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(ExportScreen)),
    )!;
    expect(find.text('CSV'), findsOneWidget);
    expect(find.text(l10n.recordsPdfExportRow), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('export-records-pdf-row')));
    await tester.pumpAndSettle();
    expect(find.text('full export'), findsOneWidget);
  });
}
