// Honesty regression test for the bloodwork de-mock.
//
// /health/bloodwork was a hardcoded-empty stub. It now reads the real
// bloodworkEntriesProvider and resolves each entry against the kBloodMarkers
// catalog. These tests lock: empty -> honest EmptyState; a logged entry ->
// the real marker rendered (not hidden behind a stub).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

Widget _harness(List<Map<String, dynamic>> rows) {
  return ProviderScope(
    overrides: [bloodworkEntriesProvider.overrideWith((ref) async => rows)],
    child: const MaterialApp(
      locale: Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BloodworkScreen(),
    ),
  );
}

void main() {
  testWidgets('no entries -> honest empty state', (tester) async {
    await tester.pumpWidget(_harness(const []));
    await tester.pump();

    expect(find.byType(EmptyState), findsOneWidget);
  });

  testWidgets('logged entry -> real catalog marker rendered', (tester) async {
    final marker = kBloodMarkers.first;
    await tester.pumpWidget(
      _harness([
        {
          'markerId': marker.id,
          'value': marker.refLow,
          'date': DateTime(2026, 7, 1).toIso8601String(),
        },
      ]),
    );
    await tester.pump();

    expect(find.byType(EmptyState), findsNothing);
    expect(find.text(marker.name), findsOneWidget);
  });

  testWidgets('unknown marker id is skipped, not fabricated', (tester) async {
    await tester.pumpWidget(
      _harness([
        {
          'markerId': 'not-a-real-marker',
          'value': 5,
          'date': DateTime(2026, 7, 1).toIso8601String(),
        },
      ]),
    );
    await tester.pump();

    // Every entry was unresolvable -> falls back to the honest empty state.
    expect(find.byType(EmptyState), findsOneWidget);
  });
}
