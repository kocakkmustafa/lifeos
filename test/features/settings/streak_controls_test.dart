import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/features/settings/streak_controls.dart';
import 'package:lifeos/l10n/app_localizations.dart';

// D5 (LIFE-128): "Serileri göster" anahtarı tercihi yazar.
void main() {
  testWidgets(
    'anahtar aç/kapa tercihi yazar; duraklat yalnız açıkken görünür',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            locale: Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: StreakControls()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final showSwitch = find.byKey(const ValueKey('streak-show-switch'));
      final pauseSwitch = find.byKey(const ValueKey('streak-pause-switch'));
      expect(find.text('Serileri göster'), findsOneWidget);
      expect(tester.widget<SwitchListTile>(showSwitch).value, isFalse);
      expect(pauseSwitch, findsNothing);

      await tester.tap(showSwitch);
      await tester.pumpAndSettle();
      var raw = await SharedPreferences.getInstance();
      expect(raw.getBool(StreakPreferencesNotifier.enabledKey), isTrue);
      expect(pauseSwitch, findsOneWidget);

      await tester.tap(pauseSwitch);
      await tester.pumpAndSettle();
      raw = await SharedPreferences.getInstance();
      expect(
        raw.getString(StreakPreferencesNotifier.pausedSinceKey),
        isNotNull,
      );

      await tester.tap(pauseSwitch);
      await tester.pumpAndSettle();
      raw = await SharedPreferences.getInstance();
      expect(raw.getString(StreakPreferencesNotifier.pausedSinceKey), isNull);

      await tester.tap(showSwitch);
      await tester.pumpAndSettle();
      raw = await SharedPreferences.getInstance();
      expect(raw.getBool(StreakPreferencesNotifier.enabledKey), isFalse);
    },
  );
}
