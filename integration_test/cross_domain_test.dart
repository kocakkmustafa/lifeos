import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:lifeos/features/education/education_screen.dart';
import 'package:lifeos/features/finance/finance_screen.dart';
import 'package:lifeos/features/health/health_screen.dart';
import 'package:lifeos/features/life/life_dashboard_screen.dart';
import 'package:lifeos/features/today/today_screen.dart';

import 'helpers/pump_app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('LifeOS cross-domain navigation', () {
    tearDown(disposeApp);

    testWidgets('Health domain is reachable from Areas', (tester) async {
      await pumpApp(tester);

      await tapDomain(tester, 'health');

      expect(find.byType(HealthScreen), findsOneWidget);
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('Finance domain is reachable from Areas', (tester) async {
      await pumpApp(tester);

      await tapDomain(tester, 'finance');

      expect(find.byType(FinanceScreen), findsOneWidget);
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('Education domain is reachable from Areas', (tester) async {
      await pumpApp(tester);

      await tapDomain(tester, 'education');

      expect(find.byType(EducationScreen), findsOneWidget);
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('Life domain is reachable from Areas', (tester) async {
      await pumpApp(tester);

      await tapDomain(tester, 'life');

      expect(find.byType(LifeDashboardScreen), findsOneWidget);
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('All domains return to the Today summary', (tester) async {
      await pumpApp(tester);

      for (final domain in ['health', 'finance', 'education', 'life']) {
        await tapDomain(tester, domain);
        await tapMainTab(tester, 'today');
        expect(find.byType(TodayScreen), findsOneWidget);
      }
    });

    testWidgets('Domain traversal keeps the app shell responsive', (
      tester,
    ) async {
      await pumpApp(tester);

      await tapDomain(tester, 'health');
      await tapDomain(tester, 'finance');
      await tapDomain(tester, 'education');
      await tapDomain(tester, 'life');
      await tapMainTab(tester, 'today');

      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}
