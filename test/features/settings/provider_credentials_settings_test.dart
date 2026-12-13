import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/features/settings/settings_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../helpers/provider_credential_test_fakes.dart';

final class ProviderSettingsHarness {
  const ProviderSettingsHarness(this.fixture);
  final CredentialFixture fixture;

  Future<void> openDelete(WidgetTester tester, ProviderId provider) async {
    await openProviderKeys(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('provider-${provider.name}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('providerKeyRemove')));
    await tester.pumpAndSettle();
  }
}

/// scrollUntilVisible stops as soon as the row enters the viewport; its
/// center may still be clipped above the bottom tab bar, so bring it fully
/// into view before tapping.
Future<void> openProviderKeys(WidgetTester tester) async {
  final row = find.text('Provider keys');
  await tester.scrollUntilVisible(
    row,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tester.tap(row);
}

Future<ProviderSettingsHarness> pumpProviderSettings(
  WidgetTester tester,
) async {
  final fixture = CredentialFixture.onlineAccepted();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        providerCredentialServiceProvider.overrideWithValue(fixture.service),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderSettingsHarness(fixture);
}

void main() {
  testWidgets('entry is masked and cancel does not persist', (tester) async {
    final harness = await pumpProviderSettings(tester);
    final before = Map<String, String>.from(harness.fixture.driver.values);
    await openProviderKeys(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hugging Face'));
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(
      find.byKey(const Key('providerKeyInput')),
    );
    expect(field.obscureText, isTrue);
    await tester.enterText(
      find.byKey(const Key('providerKeyInput')),
      'hf_user_value_123456',
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(harness.fixture.driver.values, before);
  });

  for (final action in ['Save unverified', 'Verify']) {
    testWidgets('ledger write failure on "$action" shows a message and '
        'closes the dialog', (tester) async {
      final harness = await pumpProviderSettings(tester);
      harness.fixture.ledger
        ..currentBinding = null
        ..failOperation = 'writeBinding';
      await openProviderKeys(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hugging Face'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('providerKeyInput')),
        'hf_user_value_123456',
      );
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('providerKeyInput')), findsNothing);
      expect(find.text('Storage unavailable'), findsOneWidget);
      expect(harness.fixture.ledger.faultTriggered, isTrue);
    });
  }

  testWidgets('partial delete never claims key removed', (tester) async {
    final harness = await pumpProviderSettings(tester);
    await harness.fixture.activate(
      ProviderId.huggingFace,
      'hf_user_value_123456',
    );
    harness.fixture.driver.failOperation = 'delete';
    await harness.openDelete(tester, ProviderId.huggingFace);
    expect(
      find.text('Provider access disabled; secure removal incomplete'),
      findsOneWidget,
    );
    expect(find.text('Key removed'), findsNothing);
  });
}
