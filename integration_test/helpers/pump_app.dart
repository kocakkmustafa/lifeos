import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/app/app.dart';
import 'package:lifeos/app/di/health_integration_providers.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/home/home_screen.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

Directory? _tempDir;

Future<void> pumpApp(WidgetTester tester) async {
  _tempDir ??= await Directory.systemTemp.createTemp('lifeos_e2e_');
  await HiveService.initForTesting(_tempDir!.path);
  // Exercise the same fail-closed health composition used by production.
  // Pumping LifeOSApp without the composition-root override intentionally
  // throws, so the integration harness must not bypass that contract.
  await tester.pumpWidget(
    ProviderScope(
      overrides: healthIntegrationOverrides,
      child: const LifeOSApp(),
    ),
  );
  await pumpFor(tester, const Duration(seconds: 3));

  // The navigation suites exercise the post-onboarding shell. Seed only the
  // two durable gates needed to reach it; onboarding itself has dedicated
  // widget and persistence coverage. The seed must happen after boot because
  // MigrationRunner owns the authoritative onboarding-version calculation
  // and can legitimately rewrite `onboardingCompleted` during startup.
  await HiveService.writeMedicalDisclaimerAccepted(true);
  await HiveService.writeOnboardingCompleted(true);
  router.go('/home');
  router.refresh();
  await pumpFor(tester);
}

/// Advances enough real frames for navigation and async startup without
/// waiting for every animation to stop. LifeOS intentionally has continuous
/// animations, so `pumpAndSettle` can never be a valid E2E readiness gate.
Future<void> pumpFor(
  WidgetTester tester, [
  Duration duration = const Duration(seconds: 1),
]) async {
  const frame = Duration(milliseconds: 100);
  final frameCount = duration.inMilliseconds ~/ frame.inMilliseconds;
  for (var i = 0; i < frameCount; i++) {
    await tester.pump(frame);
  }
}

/// Taps one of the current four top-level tabs by stable id while still
/// exercising the rendered, localized tab label. This keeps the E2E suite
/// independent from the host locale without bypassing the navigation UI.
Future<void> tapMainTab(WidgetTester tester, String id) async {
  final barFinder = find.byType(LifeBottomTabBar);
  expect(barFinder, findsOneWidget);

  final bar = tester.widget<LifeBottomTabBar>(barFinder);
  final label = bar.items.singleWhere((item) => item.id == id).label;
  final tabFinder = find.descendant(of: barFinder, matching: find.text(label));
  expect(tabFinder, findsOneWidget);

  await tester.tap(tabFinder);
  await pumpFor(tester);
}

/// Opens a current life-domain row from the Areas tab using the active
/// localization. Domain labels are user-visible navigation contracts; using
/// them here catches missing rows while remaining locale-independent.
Future<void> tapDomain(WidgetTester tester, String domain) async {
  await tapMainTab(tester, 'home');
  final context = tester.element(find.byType(LifeMainTabs));
  final l10n = AppLocalizations.of(context)!;
  final label = switch (domain) {
    'health' => l10n.homeDomainHealth,
    'finance' => l10n.homeDomainFinance,
    'education' => l10n.homeDomainEducation,
    'life' => l10n.homeDomainLife,
    _ => throw ArgumentError.value(domain, 'domain', 'Unsupported domain'),
  };
  // Rows render their localized labels as supplied by AppLocalizations. Some
  // can be outside the initial lazy ListView viewport while the Health
  // Connect nudge is visible, so scroll through the actual Areas list.
  final domainFinder = find.text(label);
  if (domainFinder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      domainFinder,
      180,
      scrollable: find.descendant(
        of: find.byType(HomeScreen),
        matching: find.byType(Scrollable),
      ).first,
      maxScrolls: 12,
    );
  }
  expect(domainFinder, findsOneWidget);

  final rowFinder = find
      .ancestor(of: domainFinder, matching: find.byType(InkWell))
      .first;
  await tester.ensureVisible(rowFinder);
  await pumpFor(tester, const Duration(milliseconds: 300));
  await tester.tap(rowFinder);
  await pumpFor(tester);
}

Future<void> disposeApp() async {
  await Hive.close();

  if (_tempDir case final tempDir?) {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
    _tempDir = null;
  }
}
