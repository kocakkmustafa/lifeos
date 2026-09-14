import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/widgets/health_connect_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';

Widget _harness() {
  return ProviderScope(
    overrides: [
      // Stub: isAvailable()=false → state.connected=false → "Bağlan" dalı.
      healthPlatformServiceProvider.overrideWithValue(
        HealthPlatformServiceStub(),
      ),
    ],
    child: const MaterialApp(
      locale: Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: HealthConnectCard()),
    ),
  );
}

void main() {
  testWidgets('bağlı değilken değer önerisi + Bağlan CTA gösterir', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pump(const Duration(milliseconds: 50));

    // Primary-feature başlığı + Bağlan butonu (2.5.1 görünürlüğü).
    expect(find.text('Sağlık verilerini bağla'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Bağlan'), findsOneWidget);
    // Değer cümlesi kaynak adını içerir (Health Connect / Apple Health).
    expect(find.textContaining('izin verdiğin adım'), findsOneWidget);
    expect(
      find.textContaining('cihazının sağlık ayarlarından'),
      findsOneWidget,
    );
    expect(find.textContaining('Health Connect'), findsOneWidget);
  });
}
