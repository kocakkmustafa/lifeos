// The Day River after the account changes: nothing typed or answered before
// stays. Made-up data only; no network.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/nehir/nehir_screen.dart';
import 'package:lifeos/features/nehir/nehir_taslak.dart';

import 'nehir_test_harness.dart';

final _ask = find.byKey(const ValueKey('nehir-girdi'));

/// Where the input row keeps its answer.
ProviderContainer _answers(WidgetTester t) =>
    ProviderScope.containerOf(t.element(_ask));

void main() {
  setUpAll(() => initializeDateFormatting());

  testWidgets('another account sees neither the typed text nor the answer', (
    t,
  ) async {
    await pumpNehir(t, bellekOrtami());
    await t.enterText(_ask, 'private words');
    _answers(t)
        .read(nehirYanitProvider.notifier)
        .koy(const NehirMesajYaniti('private question', 'private answer'));
    await t.pumpAndSettle();
    expect(find.textContaining('private answer'), findsOneWidget);
    addTearDown(() => ScopeService.setCurrentUserId(null));
    ScopeService.setCurrentUserId('another-account');
    await settleAsync(t);
    expect(find.byType(NehirScreen), findsOneWidget);
    expect(find.textContaining('private'), findsNothing);
    expect(_answers(t).read(nehirYanitProvider), isNull);
  });

  testWidgets('an answer that comes after the account changed reaches nobody', (
    t,
  ) async {
    await pumpNehir(t, bellekOrtami());
    // The input row holds this from the question on, until its answer comes.
    final before = _answers(t).read(nehirYanitProvider.notifier);
    addTearDown(() => ScopeService.setCurrentUserId(null));
    ScopeService.setCurrentUserId('another-account');
    await settleAsync(t);
    before.koy(const NehirMesajYaniti('private question', 'private answer'));
    await settleAsync(t);
    expect(_answers(t).read(nehirYanitProvider), isNull);
    expect(find.textContaining('private'), findsNothing);
    expect(t.takeException(), isNull);
  });
}
