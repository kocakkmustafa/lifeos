// L2-177 — the privacy screen says where sync and crash reports go, from
// the one table of places.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/consent/data_destinations.dart';
import 'package:lifeos/features/privacy/privacy_data_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/data_destination_text.dart';

void main() {
  testWidgets('sync and crash report sections name their places', (t) async {
    t.view.physicalSize = const Size(900, 8000);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PrivacyDataScreen(),
        ),
      ),
    );
    await t.pumpAndSettle();
    final l = lookupAppLocalizations(const Locale('en'));
    expect(
      find.textContaining(dataFlowLine(l, DataFlow.cloudSync)),
      findsOneWidget,
    );
    expect(
      dataFlowLine(l, DataFlow.cloudSync),
      'Where it goes: the LifeOS server (Supabase).',
    );
    final crash = find.byKey(const ValueKey('privacy-crash-destination'));
    expect(crash, findsOneWidget);
    expect(
      (crash.evaluate().single.widget as Text).data,
      'Where it goes: Sentry, the crash report service.',
    );
  });
}
