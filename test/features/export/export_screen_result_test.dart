// What the person sees after "Export to file": the failure, the success, and
// nothing at all when the screen was left before the export ended.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/export/export_screen.dart';
import 'package:lifeos/features/export/presentation/export_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _Controller extends ExportController {
  _Controller(this.result);
  final Future<bool> Function() result;

  @override
  Future<bool> exportToFile() => result();
}

void main() {
  final navigator = GlobalKey<NavigatorState>();

  Future<void> show(WidgetTester tester, Future<bool> Function() result) async {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          exportControllerProvider.overrideWith(() => _Controller(result)),
        ],
        child: MaterialApp(
          navigatorKey: navigator,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ExportScreen(),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('a failed export says so and does not claim success', (
    tester,
  ) async {
    await show(tester, () async => false);
    await tester.tap(find.text('Export to file'));
    await tester.pump();
    expect(find.text('Export failed'), findsOneWidget);
    expect(find.text('Exported'), findsNothing);
  });

  testWidgets('a finished export says it is done', (tester) async {
    await show(tester, () async => true);
    await tester.tap(find.text('Export to file'));
    await tester.pump();
    expect(find.text('Exported'), findsOneWidget);
    expect(find.text('Export failed'), findsNothing);
  });

  testWidgets('an export that ends after the screen was left shows nothing', (
    tester,
  ) async {
    final done = Completer<bool>();
    await show(tester, () => done.future);
    await tester.tap(find.text('Export to file'));
    await tester.pump();
    unawaited(
      navigator.currentState!.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('elsewhere')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ExportScreen), findsNothing);
    done.complete(false);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Export failed'), findsNothing);
    expect(find.text('elsewhere'), findsOneWidget);
  });
}
