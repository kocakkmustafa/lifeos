// K6-A ekranı: K3'te kapalı kategori seçilemez; sunucu yokken dürüst mesaj.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/features/settings/mcp_connect_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';

void main() {
  testWidgets('kapalı hassas kategori seçilemez; sunucu yok mesajı', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      MemoryCategoryPreferences.key('health'): false,
    });
    tester.view.physicalSize = const Size(402, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          locale: Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: McpConnectScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final health = tester.widget<LifeChip>(
      find.byKey(const ValueKey('mcp-category-health')),
    );
    expect(health.onTap, isNull);
    expect(find.text('Mentör hafızasında kapalı'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('mcp-category-life')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('mcp-connect')));
    await tester.pumpAndSettle();
    expect(find.text('Bağlantı sunucusu henüz hazır değil.'), findsOneWidget);
    expect(find.byKey(const ValueKey('mcp-token-once')), findsNothing);
  });
}
