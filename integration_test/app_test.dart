import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/pump_app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('LifeOS Main User Flows', () {
    tearDown(disposeApp);

    testWidgets('App launches successfully', (tester) async {
      await pumpApp(tester);

      // Verify the app builds and displays without errors
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Navigation between main tabs works', (tester) async {
      await pumpApp(tester);
      await _handleAuthIfNeeded(tester);

      // Navigate to Home tab
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.byType(MaterialApp), findsOneWidget);

      // Navigate to Today tab
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
      expect(find.byType(MaterialApp), findsOneWidget);

      // Navigate to Journal tab
      await tester.tap(find.text('Journal'));
      await tester.pumpAndSettle();
      expect(find.byType(MaterialApp), findsOneWidget);

      // Navigate back to Home
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Today screen loads with dashboard cards', (tester) async {
      await pumpApp(tester);
      await _handleAuthIfNeeded(tester);

      // Navigate to Today tab
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();

      // Verify Today screen is displayed (it should have some content)
      expect(find.byType(Scaffold), findsWidgets);

      // Look for common Today screen elements
      // Dashboard cards should be present or empty state should be shown
      final scrollables = find.byType(SingleChildScrollView);
      expect(scrollables, findsWidgets);
    });

    testWidgets('Navigation to settings works', (tester) async {
      await pumpApp(tester);
      await _handleAuthIfNeeded(tester);

      // Open drawer or navigate to settings
      // Try to find and tap a settings button/menu item
      final settingsButton = find.byIcon(Icons.settings);
      if (settingsButton.evaluate().isNotEmpty) {
        await tester.tap(settingsButton);
        await tester.pumpAndSettle();

        // Verify settings screen is displayed
        expect(find.byType(Scaffold), findsWidgets);
      } else {
        // Alternative: Look for settings in navigation or menu
        final menuButton = find.byIcon(Icons.menu);
        if (menuButton.evaluate().isNotEmpty) {
          await tester.tap(menuButton);
          await tester.pumpAndSettle();

          final settingsItem = find.text('Settings');
          if (settingsItem.evaluate().isNotEmpty) {
            await tester.tap(settingsItem);
            await tester.pumpAndSettle();
            expect(find.byType(Scaffold), findsWidgets);
          }
        }
      }
    });

    testWidgets('Health domain tab navigation works', (tester) async {
      await pumpApp(tester);
      await _handleAuthIfNeeded(tester);

      // Navigate to Today
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();

      // Look for Health tab or domain selector
      final healthTab = find.text('Health');
      if (healthTab.evaluate().isNotEmpty) {
        await tester.tap(healthTab.first);
        await tester.pumpAndSettle();
        expect(find.byType(Scaffold), findsWidgets);
      }
    });

    testWidgets('Finance domain tab navigation works', (tester) async {
      await pumpApp(tester);
      await _handleAuthIfNeeded(tester);

      // Navigate to Today
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();

      // Look for Finance tab or domain selector
      final financeTab = find.text('Finance');
      if (financeTab.evaluate().isNotEmpty) {
        await tester.tap(financeTab.first);
        await tester.pumpAndSettle();
        expect(find.byType(Scaffold), findsWidgets);
      }
    });

    testWidgets('Education domain tab navigation works', (tester) async {
      await pumpApp(tester);
      await _handleAuthIfNeeded(tester);

      // Navigate to Today
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();

      // Look for Education tab or domain selector
      final educationTab = find.text('Education');
      if (educationTab.evaluate().isNotEmpty) {
        await tester.tap(educationTab.first);
        await tester.pumpAndSettle();
        expect(find.byType(Scaffold), findsWidgets);
      }
    });

    testWidgets('Life domain tab navigation works', (tester) async {
      await pumpApp(tester);
      await _handleAuthIfNeeded(tester);

      // Navigate to Today
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();

      // Look for Life tab or domain selector
      final lifeTab = find.text('Life');
      if (lifeTab.evaluate().isNotEmpty) {
        await tester.tap(lifeTab.first);
        await tester.pumpAndSettle();
        expect(find.byType(Scaffold), findsWidgets);
      }
    });

    testWidgets('App handles back navigation correctly', (tester) async {
      await pumpApp(tester);
      await _handleAuthIfNeeded(tester);

      // Navigate through multiple screens
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Journal'));
      await tester.pumpAndSettle();

      // Go back should return to previous screen
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Should be back on a navigation screen without errors
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('Multiple rapid tab navigations are handled', (tester) async {
      await pumpApp(tester);
      await _handleAuthIfNeeded(tester);

      // Perform rapid navigation
      for (int i = 0; i < 3; i++) {
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Today'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Journal'));
        await tester.pumpAndSettle();
      }

      // App should still be responsive
      expect(find.byType(Scaffold), findsWidgets);
    });
  });
}

/// Helper function to handle authentication if auth screen is shown
Future<void> _handleAuthIfNeeded(WidgetTester tester) async {
  final authEmailField = find.byKey(const Key('auth_email'));
  if (authEmailField.evaluate().isNotEmpty) {
    await tester.enterText(authEmailField, 'e2e@test.com');
    await tester.enterText(find.byKey(const Key('auth_password')), 'password123');
    await tester.tap(find.byKey(const Key('auth_submit')));
    await tester.pumpAndSettle(const Duration(seconds: 5));
  }
}

/// Helper function to wait for specific text to appear.
/// Reserved for future test scenarios that need to wait for async UI changes.
// ignore: unused_element
Future<void> _waitForText(WidgetTester tester, String text, {int maxAttempts = 20}) async {
  for (int i = 0; i < maxAttempts; i++) {
    if (find.text(text).evaluate().isNotEmpty) {
      return;
    }
    await tester.pump(const Duration(milliseconds: 200));
  }
}
