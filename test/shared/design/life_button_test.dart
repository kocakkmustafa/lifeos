// Widget tests for the LifeButton atom, including the new `danger` variant
// (FAZ 4.6/D7 — the design system now has a destructive button style).
//
// NB: full-screen / typography golden tests were attempted but are blocked in
// this sandbox — the app uses runtime-fetched GoogleFonts (Inter/Fraunces, not
// bundled), and google_fonts THROWS on the network fetch during a golden
// raster (no network in the test env). These behavioural widget tests use
// find/tap (no raster), so they run cleanly and guard the button contract.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/shared/design/atoms.dart';

Widget _frame(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  testWidgets('LifeButton.danger renders its label and fires onPressed',
      (tester) async {
    var tapped = false;
    await tester.pumpWidget(_frame(
      LifeButton.danger(label: 'Delete account', onPressed: () => tapped = true),
    ));
    await tester.pump();

    expect(find.text('Delete account'), findsOneWidget);
    await tester.tap(find.text('Delete account'));
    expect(tapped, isTrue);
  });

  testWidgets('a null onPressed disables the button (dimmed, no tap)',
      (tester) async {
    var tapped = false;
    await tester.pumpWidget(_frame(
      LifeButton.danger(label: 'Reset', onPressed: null),
    ));
    await tester.pump();

    // Disabled buttons render at 0.5 opacity (see LifeButton.build).
    final opacity = tester.widget<Opacity>(
      find
          .ancestor(of: find.text('Reset'), matching: find.byType(Opacity))
          .first,
    );
    expect(opacity.opacity, 0.5);

    await tester.tap(find.text('Reset'), warnIfMissed: false);
    expect(tapped, isFalse);
  });

  testWidgets('all four variants build without error', (tester) async {
    await tester.pumpWidget(_frame(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LifeButton(label: 'Primary', onPressed: () {}),
          LifeButton.accent(label: 'Accent', onPressed: () {}),
          LifeButton.ghost(label: 'Ghost', onPressed: () {}),
          LifeButton.danger(label: 'Danger', onPressed: () {}),
        ],
      ),
    ));
    await tester.pump();

    expect(find.byType(LifeButton), findsNWidgets(4));
    expect(tester.takeException(), isNull);
  });
}
