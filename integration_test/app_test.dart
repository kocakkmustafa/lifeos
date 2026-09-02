// ignore_for_file: unused_local_variable, unused_element

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/features/health/health_screen.dart';
import 'package:lifeos/features/home/home_screen.dart';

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

      // Navigate through the current four-tab shell.
      await tapMainTab(tester, 'home');
      expect(find.byType(MaterialApp), findsOneWidget);

      await tapMainTab(tester, 'today');
      expect(find.byType(MaterialApp), findsOneWidget);

      await tapMainTab(tester, 'insights');
      expect(find.byType(MaterialApp), findsOneWidget);

      await tapMainTab(tester, 'me');
      expect(find.byType(MaterialApp), findsOneWidget);

      await tapMainTab(tester, 'home');
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Today screen loads with dashboard cards', (tester) async {
      await pumpApp(tester);

      await tapMainTab(tester, 'today');

      // Verify Today screen is displayed (it should have some content)
      expect(find.byType(Scaffold), findsWidgets);

      // Look for common Today screen elements
      // Dashboard cards should be present or empty state should be shown
      final scrollables = find.byType(ListView);
      expect(scrollables, findsWidgets);
    });

    testWidgets('Navigation to settings works', (tester) async {
      await pumpApp(tester);

      await tapMainTab(tester, 'me');
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('Health domain tab navigation works', (tester) async {
      await pumpApp(tester);

      await tapDomain(tester, 'health');
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('Finance domain tab navigation works', (tester) async {
      await pumpApp(tester);

      await tapDomain(tester, 'finance');
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('Education domain tab navigation works', (tester) async {
      await pumpApp(tester);

      await tapDomain(tester, 'education');
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('Life domain tab navigation works', (tester) async {
      await pumpApp(tester);

      await tapDomain(tester, 'life');
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('App handles back navigation correctly', (tester) async {
      await pumpApp(tester);

      // Domain rows use push navigation, unlike top-level tabs which
      // intentionally replace the current location with context.go.
      await tapDomain(tester, 'health');
      expect(find.byType(HealthScreen), findsOneWidget);

      // Back must return to the Areas screen that owns the pushed row.
      router.pop();
      await pumpFor(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('Multiple rapid tab navigations are handled', (tester) async {
      await pumpApp(tester);

      // Perform rapid navigation
      for (int i = 0; i < 3; i++) {
        await tapMainTab(tester, 'home');
        await tapMainTab(tester, 'today');
        await tapMainTab(tester, 'insights');
      }

      // App should still be responsive
      expect(find.byType(Scaffold), findsWidgets);
    });
  });
}

/// Helper function to wait for specific text to appear
Future<void> _waitForText(
  WidgetTester tester,
  String text, {
  int maxAttempts = 20,
}) async {
  for (int i = 0; i < maxAttempts; i++) {
    if (find.text(text).evaluate().isNotEmpty) {
      return;
    }
    await tester.pump(const Duration(milliseconds: 200));
  }
}
