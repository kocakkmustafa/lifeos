// Owner rule 2026-10-23: the Z-Report entry (online AI processing) appears in
// Settings only while the AI provider is live.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/features/settings/settings_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../helpers/provider_credential_test_fakes.dart';

void main() {
  for (final aiAvailable in [false, true]) {
    testWidgets(
      'Settings Z-Report row follows AI availability ($aiAvailable)',
      (tester) async {
        tester.view.physicalSize = const Size(900, 6000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              aiAvailableProvider.overrideWith((ref) async => aiAvailable),
              providerCredentialServiceProvider.overrideWithValue(
                CredentialFixture.onlineAccepted().service,
              ),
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
        final l10n = AppLocalizations.of(
          tester.element(find.byType(SettingsScreen)),
        )!;
        expect(find.text(l10n.settingsRowBrainInsightsTitle), findsOneWidget);
        expect(
          find.text(l10n.settingsRowZReportTitle),
          aiAvailable ? findsOneWidget : findsNothing,
        );
      },
    );
  }
}
