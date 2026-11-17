import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/platform_accessibility_provider.dart';
import 'package:lifeos/core/services/platform_accessibility_service.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart';
import 'package:lifeos/features/system/presentation/safe_recovery_screen.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/tokens.dart';

class _OS extends PlatformAccessibilityController {
  _OS() : super(enabled: false);
  void change(PlatformAccessibilityState value) => state = value;
}

void main() {
  testWidgets(
    'OS settings select high contrast theme and restore glass without overwriting preferences or draft',
    (tester) async {
      final os = _OS();
      var writes = 0;
      final prefs = AppearanceController(
        initial: const AppearancePreferences(themeMode: ThemeMode.dark),
        persist: (_) async {
          writes++;
        },
      );
      late LifePalette palette;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            platformAccessibilityProvider.overrideWith((ref) => os),
            appearancePreferencesProvider.overrideWith((ref) => prefs),
          ],
          child: AppearanceScope(
            child: MaterialApp(
              themeMode: ThemeMode.dark,
              theme: buildAppTheme(),
              darkTheme: buildAppTheme(brightness: Brightness.dark),
              highContrastDarkTheme: buildAppTheme(
                brightness: Brightness.dark,
                highContrast: true,
              ),
              themeAnimationDuration: Duration.zero,
              home: Scaffold(
                body: Builder(
                  builder: (context) {
                    palette = LifePalette.of(context);
                    return const LifeGlass(
                      level: GlassLevel.hero,
                      child: TextField(key: ValueKey('draft')),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'Keep my draft');
      expect(
        find.byWidgetPredicate(
          (widget) => widget is BackdropFilter && widget.enabled,
        ),
        findsOneWidget,
      );
      expect(palette.highContrast, isFalse);
      os.change(
        const PlatformAccessibilityState(
          reduceMotion: true,
          reduceTransparency: true,
          highContrast: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(palette.highContrast, isTrue);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is BackdropFilter && widget.enabled,
        ),
        findsNothing,
      );
      expect(
        AuroraSettings.still(tester.element(find.byType(TextField))),
        isTrue,
      );
      expect(find.text('Keep my draft'), findsOneWidget);
      os.change(const PlatformAccessibilityState());
      await tester.pumpAndSettle();
      expect(palette.highContrast, isFalse);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is BackdropFilter && widget.enabled,
        ),
        findsOneWidget,
      );
      expect(prefs.state.reduceGlass, isFalse);
      expect(prefs.state.reduceMotion, isFalse);
      expect(writes, 0);
      await prefs.update(reduceGlass: true);
      await tester.pump();
      expect(
        find.byWidgetPredicate(
          (widget) => widget is BackdropFilter && widget.enabled,
        ),
        findsNothing,
      );
      expect(writes, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'fatal recovery can render dark before any storage is available',
    (tester) async {
      await tester.pumpWidget(
        const SafeRecoveryScreen(themeMode: ThemeMode.dark),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(Scaffold));
      expect(Theme.of(context).brightness, Brightness.dark);
      expect(
        Theme.of(context).scaffoldBackgroundColor,
        LifePalette.dark.bgPrimary,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
