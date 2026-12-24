import 'dart:io';
import 'package:hive_ce/hive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/today/today_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/today/domain/services/today_compute_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';

import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/domain/today/entities/today_view_model.dart';
import 'package:lifeos/domain/today/entities/today_card_type.dart';
import 'package:lifeos/domain/today/entities/card_completion_status.dart';

void main() {
  setUpAll(() {
    final tempDir = Directory.systemTemp.createTempSync('hive_test');
    Hive.init(tempDir.path);
  });

  group('UI Compute Isolation Smoke Test', () {
    testWidgets('Scrolling the TodayScreen does not re-compute daily health totals', (
      WidgetTester tester,
    ) async {
      TodayComputeService.debugComputeCount = 0;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authUserProvider.overrideWith((ref) => Stream.value(null)),
            // Today artık HealthConnectCard nudge'ı için healthSync'i izliyor;
            // stub (isAvailable=false) → bağlı-değil dalı, compute'a dokunmaz.
            healthPlatformServiceProvider.overrideWithValue(
              HealthPlatformServiceStub(),
            ),
            todayViewModelProvider.overrideWith(
              (ref) => const TodayViewModel(
                cards: [
                  TodayCardViewModel(
                    configId: 'test',
                    type: TodayCardType.routine,
                    module: 'health',
                    title: 'Test Card',
                    position: 0,
                    status: CardCompletionStatus.notStarted,
                  ),
                ],
                overallProgress: 0.0,
                dayCompleted: false,
                dateKey: '2024-01-01',
                requiredCount: 0,
                completedCount: 0,
                routineCards: [],
                hasAnyHealth: true,
                hasEducation: false,
                hasFinance: false,
                hasLife: false,
              ),
            ),
          ],
          child: const MaterialApp(
            locale: Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: TodayScreen(),
          ),
        ),
      );

      // Use short pumps instead of pumpAndSettle to avoid infinite animation timeouts
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      final initialCount = TodayComputeService.debugComputeCount;
      expect(initialCount, greaterThan(0));

      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      final currentCount = TodayComputeService.debugComputeCount;
      expect(
        currentCount,
        equals(initialCount),
        reason:
            'UI Rebuilds MUST NOT re-trigger business metric aggregations. Use ViewModels.',
      );

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  });
}
