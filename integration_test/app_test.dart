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

    testWidgets('Today tab opens with scrollable content', (tester) async {
      await pumpApp(tester);

      await tapMainTab(tester, 'today');

      // The current Today contract guarantees a rendered scaffold and at
      // least one scrollable content list, regardless of populated state.
      expect(find.byType(Scaffold), findsWidgets);
      final scrollables = find.byType(ListView);
      expect(scrollables, findsWidgets);
    });

    testWidgets('Me tab opens', (tester) async {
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
