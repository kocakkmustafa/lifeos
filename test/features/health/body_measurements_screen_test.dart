// Honesty regression test for the FAZ (health de-mock) fix.
//
// The /health/body-measurements screen was a hardcoded-empty stub that never
// read its real provider. These tests lock in that it now reflects real data:
//   - empty provider  -> honest EmptyState, no fabricated rows.
//   - seeded provider -> the actual logged value is rendered.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/screens/body_measurements_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

Widget _harness(List<BodyMeasurementRecord> records) {
  return ProviderScope(
    overrides: [
      bodyMeasurementsProvider.overrideWith((ref) async => records),
    ],
    child: const MaterialApp(
      locale: Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BodyMeasurementsScreen(),
    ),
  );
}

void main() {
  testWidgets('no measurements -> honest empty state, no fabricated rows',
      (tester) async {
    await tester.pumpWidget(_harness(const []));
    await tester.pump(); // resolve the FutureProvider

    expect(find.byType(EmptyState), findsOneWidget);
    // No measurement rows are rendered (each row is a Wrap of values).
    expect(find.byType(Wrap), findsNothing);
  });

  testWidgets('logged measurement -> real value rendered, no empty state',
      (tester) async {
    await tester.pumpWidget(_harness([
      BodyMeasurementRecord(date: DateTime(2026, 7, 1), waistCm: 82),
    ]));
    await tester.pump();

    expect(find.byType(EmptyState), findsNothing);
    // The real logged value (82.0) is surfaced, not hidden behind a stub.
    expect(find.textContaining('82.0'), findsOneWidget);
  });
}
