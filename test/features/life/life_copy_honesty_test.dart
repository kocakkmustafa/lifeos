import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/life/screens/breathing_screen.dart';
import 'package:lifeos/features/life/screens/gratitude_journal_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  Future<void> mount(
    WidgetTester tester,
    Widget screen,
    String language,
    Brightness brightness,
  ) async {
    tester.view.physicalSize = const Size(900, 1900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAppTheme(brightness: brightness),
          home: screen,
        ),
      ),
    );
    // Breathing has an intentionally repeating animation; never settle it.
    await tester.pump(const Duration(milliseconds: 100));
  }

  for (final language in ['en', 'tr']) {
    for (final brightness in Brightness.values) {
      testWidgets(
        '$language ${brightness.name} gratitude has no fabricated personal analysis and saves normally',
        (tester) async {
          try {
            await mount(
              tester,
              const GratitudeJournalScreen(),
              language,
              brightness,
            );
            await tester.pumpAndSettle();
            final l10n = lookupAppLocalizations(Locale(language));
            expect(find.textContaining('47'), findsNothing);
            expect(find.textContaining('+1.2'), findsNothing);
            expect(find.textContaining('5/7'), findsNothing);
            expect(find.textContaining('Çoğunluk'), findsNothing);
            expect(find.text(l10n.lifeGratitudeLast7DaysPattern), findsNothing);
            expect(
              find.text(
                language == 'en'
                    ? 'You can leave lines empty. Save when you are ready.'
                    : 'Satırları boş bırakabilirsin. Hazır olduğunda kaydet.',
              ),
              findsOneWidget,
            );
            expect(find.byType(TextField), findsNWidgets(3));
            const ownWords = 'User words remain unchanged — şükran';
            await tester.enterText(find.byType(TextField).first, ownWords);
            await tester.tap(find.widgetWithText(FilledButton, l10n.lifeSave));
            await tester.pumpAndSettle();
            expect(find.text(l10n.lifeGratitudeSaved), findsOneWidget);
            final day = DateTime.now().toIso8601String().substring(0, 10);
            expect(
              await const FlutterSecureStorage().read(
                key: 'gratitude_${day}_l1',
              ),
              ownWords,
            );
            await tester.pumpWidget(const SizedBox.shrink());
            await mount(
              tester,
              const GratitudeJournalScreen(),
              language,
              brightness,
            );
            await tester.pumpAndSettle();
            expect(
              tester
                  .widget<TextField>(find.byType(TextField).first)
                  .controller!
                  .text,
              ownWords,
            );
            expect(find.textContaining('+1.2'), findsNothing);
            expect(tester.takeException(), isNull);
          } finally {
            await tester.pumpWidget(const SizedBox.shrink());
          }
        },
      );

      testWidgets(
        '$language ${brightness.name} breathing reports only the actual timer',
        (tester) async {
          try {
            await mount(tester, const BreathingScreen(), language, brightness);
            final l10n = lookupAppLocalizations(Locale(language));
            expect(find.textContaining('64 → 58'), findsNothing);
            expect(find.textContaining('90 saniye'), findsNothing);
            expect(find.textContaining('stresin bugün'), findsNothing);
            expect(
              find.text(
                language == 'en' ? 'Breathing timer.' : 'Nefes zamanlayıcısı.',
              ),
              findsOneWidget,
            );
            expect(
              find.text(
                language == 'en'
                    ? 'Choose a rhythm and follow the timer. You can pause at any time.'
                    : 'Bir ritim seç ve zamanlayıcıyı takip et. İstediğin zaman duraklatabilirsin.',
              ),
              findsOneWidget,
            );
            expect(find.text(l10n.lifeBreathingPhaseInhale), findsOneWidget);
            expect(find.text('4'), findsOneWidget);
            await tester.pump(const Duration(seconds: 1));
            expect(find.text('3'), findsOneWidget);
            await tester.tap(
              find.widgetWithText(FilledButton, l10n.lifeBreathingPause),
            );
            await tester.pump(const Duration(seconds: 2));
            expect(find.text('3'), findsOneWidget);
            await tester.tap(
              find.widgetWithText(FilledButton, l10n.lifeBreathingResume),
            );
            await tester.pump(const Duration(seconds: 1));
            expect(find.text('2'), findsOneWidget);
            await tester.tap(find.text('5–5'));
            await tester.pump();
            expect(find.text('5'), findsOneWidget);
            await tester.pump(const Duration(seconds: 5));
            expect(find.text(l10n.lifeBreathingPhaseExhale), findsOneWidget);
            expect(find.text('5'), findsOneWidget);
            expect(tester.takeException(), isNull);
          } finally {
            await tester.pumpWidget(const SizedBox.shrink());
          }
        },
      );
    }
  }
}
