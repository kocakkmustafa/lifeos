// L2-224 c: the Day River shown as the start screen inside the app shell has
// no bar of its own (the shell's bar is the one bar); on its own route it
// keeps its bar. Made-up data only; no network.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'nehir_test_harness.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  testWidgets('on its own route the river keeps its bar', (t) async {
    await pumpNehir(t, bellekOrtami(), boyut: const Size(375, 667));
    expect(find.byKey(const ValueKey('nehir-sekme-home')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('embedded: no bar of its own, no overflow on a small phone', (
    t,
  ) async {
    await pumpNehir(
      t,
      bellekOrtami(),
      gomulu: true,
      boyut: const Size(375, 667),
    );
    for (final id in ['today', 'home', 'insights', 'me']) {
      expect(find.byKey(ValueKey('nehir-sekme-$id')), findsNothing);
    }
    expect(t.takeException(), isNull);
  });
}
