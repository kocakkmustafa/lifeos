// The Day River on its own route keeps its bar. Made-up data only; no network.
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
}
