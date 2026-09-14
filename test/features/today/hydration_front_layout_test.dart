import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/today_viewmodels_provider.dart';
import 'package:lifeos/features/today/presentation/screens/hydration_front_screen.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final date = DateTime(2026, 9, 14);
  late Directory fixture;
  late DailyEntryRepository repo;
  late DailyEntry seed;

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_hydration_layout_');
    Hive.init(fixture.path);
    EncryptedBoxOpener.debugCipherProvider = () async =>
        HiveAesCipher(List.generate(32, (i) => (i * 9 + 7) % 256));
    repo = DailyEntryRepository();
    await repo.ensureBoxOpen();
    seed = await repo.addEntry(
      DailyEntry(
        date: date,
        createdAt: DateTime(2026, 9, 14, 0, 42),
        trackerType: TrackerTypes.hydrationMl,
        value: 500,
        unit: 'ml',
      ),
    );
  });

  tearDown(() async {
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    await fixture.delete(recursive: true);
  });

  ProviderContainer makeContainer() => ProviderContainer(
    overrides: [
      todayDateProvider.overrideWith((ref) => date),
      dailyEntryRepositoryProvider.overrideWithValue(repo),
      hydrationGoalMlProvider.overrideWith((ref) => 2500),
    ],
  );

  Future<void> waitForEntries(
    WidgetTester tester,
    ProviderContainer container,
    int count,
  ) async {
    final elapsed = Stopwatch()..start();
    while (container.read(healthEntriesProvider(date)).length != count) {
      if (elapsed.elapsed > const Duration(seconds: 10)) {
        throw TestFailure(
          'Timed out waiting for $count real hydration entries',
        );
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pumpAndSettle();
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  for (final language in ['en', 'tr']) {
    for (final brightness in Brightness.values) {
      for (final width in [320.0, 393.0, 440.0]) {
        for (final scale in [1.0, 2.0, 2.35, 3.2]) {
          testWidgets(
            '$language $brightness width$width scale$scale full hydration fits and persists exact taps',
            (tester) async {
              tester.view.physicalSize = Size(width, 900);
              tester.view.devicePixelRatio = 1;
              addTearDown(tester.view.resetPhysicalSize);
              addTearDown(tester.view.resetDevicePixelRatio);
              debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
              ProviderContainer? container = makeContainer();
              Widget app() => UncontrolledProviderScope(
                container: container!,
                child: MaterialApp(
                  locale: Locale(language),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  theme: buildAppTheme(brightness: brightness),
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(scale),
                      disableAnimations: true,
                    ),
                    child: child!,
                  ),
                  home: const HydrationFrontScreen(),
                ),
              );
              try {
                await tester.pumpWidget(app());
                await tester.pumpAndSettle();
                expect(tester.takeException(), isNull);
                var count = 1;
                for (final ml in [250, 500, 750]) {
                  // The first label is the quick button, not an existing log.
                  final amount = find.text('+$ml ml').first;
                  await reveal(tester, amount);
                  final text = tester.widget<Text>(amount);
                  final paragraph = tester.renderObject<RenderParagraph>(
                    amount,
                  );
                  expect(text.maxLines, isNull);
                  expect(paragraph.didExceedMaxLines, isFalse);
                  expect(
                    paragraph.textScaler.scale(13),
                    closeTo(13 * scale, .001),
                  );
                  final card = find
                      .ancestor(of: amount, matching: find.byType(GlassSection))
                      .first;
                  final rect = tester.getRect(amount);
                  final bounds = tester.getRect(card);
                  expect(rect.left, greaterThanOrEqualTo(bounds.left));
                  expect(rect.right, lessThanOrEqualTo(bounds.right));
                  expect(amount.hitTestable(), findsOneWidget);
                  expect(tester.takeException(), isNull);
                  await tester.runAsync(() => tester.tap(amount));
                  await waitForEntries(tester, container, ++count);
                  expect(tester.takeException(), isNull);
                }
                final custom = find.byType(TextField);
                await reveal(tester, custom);
                await tester.enterText(custom, '125');
                final l10n = lookupAppLocalizations(Locale(language));
                final add = find.widgetWithText(
                  ElevatedButton,
                  l10n.todayHydrationAddButton,
                );
                await reveal(tester, add);
                await tester.runAsync(() => tester.tap(add));
                await waitForEntries(tester, container, ++count);
                final vm = container.read(hydrationFrontVMProvider(date));
                expect(vm.totalMl, 2125);
                expect(vm.targetMl, 2500);
                expect(vm.entries, hasLength(5));
                expect(vm.entries.map((e) => e.id).toSet(), hasLength(5));
                expect(
                  vm.entries.map((e) => e.value),
                  unorderedEquals([500, 250, 500, 750, 125]),
                );
                expect(
                  vm.entries.every((e) => e.source == EntrySources.manual),
                  isTrue,
                );
                expect(
                  vm.entries.singleWhere((e) => e.id == seed.id).createdAt,
                  seed.createdAt,
                );
                final history = find.text(l10n.todayHydrationTodaysLogHeader);
                await reveal(tester, history);
                for (final ml in [250, 500, 750, 125]) {
                  await reveal(tester, find.text('+$ml ml').last);
                  expect(tester.takeException(), isNull);
                }
                await tester.pumpWidget(const SizedBox.shrink());
                container.dispose();
                container = null;
                await tester.runAsync(() async {
                  await Hive.close();
                  repo = DailyEntryRepository();
                  await repo.ensureBoxOpen();
                });
                container = makeContainer();
                await tester.pumpWidget(app());
                await tester.pumpAndSettle();
                expect(find.text('2125'), findsOneWidget);
                expect(
                  container.read(hydrationFrontVMProvider(date)).entries,
                  hasLength(5),
                );
                expect(tester.takeException(), isNull);
              } finally {
                await tester.pumpWidget(const SizedBox.shrink());
                container?.dispose();
                debugDefaultTargetPlatformOverride = null;
              }
            },
          );
        }
      }
    }
  }
}
