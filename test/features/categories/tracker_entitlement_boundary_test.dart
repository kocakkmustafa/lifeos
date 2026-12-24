import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/archive_center/archive_center_screen.dart';
import 'package:lifeos/features/archive_center/presentation/archive_center_provider.dart';
import 'package:lifeos/features/categories/archived_categories_screen.dart';
import 'package:lifeos/features/categories/categories_screen.dart';
import 'package:lifeos/features/categories/category_detail_screen.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/features/trackers/trackers_screen.dart';
import 'package:lifeos/features/categories/varlik_b_parts.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_varlik_b.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../../helpers/pump_until.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late ProviderContainer container;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('lifeos_tracker_limit_');
    ScopeService.setCurrentUserId(null);
    await HiveService.initForTesting(
      directory.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 13 + 7) % 256)),
    );
    container = ProviderContainer(
      overrides: [subscriptionProductsProvider.overrideWith((ref) async => [])],
    );
  });
  tearDown(() async {
    container.dispose();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await directory.delete(recursive: true);
  });

  // Seed through raw storage: existing/imported over-cap data must be preserved.
  Future<List<Tracker>> seed(int active, [int archived = 1]) async {
    final items = <Tracker>[];
    for (var i = 0; i < active + archived; i++) {
      final item = Tracker(
        id: 't$i',
        title: 'Stored $i',
        icon: 'category',
        colorHex: '#5B8DEF',
        sortOrder: i,
        isArchived: i >= active,
        pinnedRank: i,
        targetValue: 7,
        targetDirection: 'atMost',
        aggregation: 'avg',
        valueType: TrackerValueType.numeric,
        unit: 'count',
        scaleMin: 1,
        scaleMax: 9,
        createdAtEpochMs: 100,
        updatedAtEpochMs: 200,
      );
      await HiveService.writeTracker(item.id, item.toMap());
      items.add(item);
    }
    return items;
  }

  int activeCount() => HiveService.readTrackers()
      .map(Tracker.fromMap)
      .where((t) => !t.isArchived)
      .length;

  final activators = <String, Future<void> Function(Tracker)>{
    'updateTracker': (t) => TrackerWriter.updateTracker(
      id: t.id,
      title: t.title,
      isArchived: false,
    ),
    'setTrackerArchived': (t) => TrackerWriter.setTrackerArchived(t.id, false),
    'updateCategory alias': (t) => CategoryWriter.updateCategory(
      id: t.id,
      title: t.title,
      unit: t.unit,
      isActive: true,
    ),
    'setCategoryActive alias': (t) =>
        CategoryWriter.setCategoryActive(t.id, true),
  };

  for (final entry in activators.entries) {
    test(
      '${entry.key} rejects sixth activation without modifying data',
      () async {
        final items = await seed(5);
        final before = jsonEncode(HiveService.readTrackers());
        await expectLater(
          entry.value(items.last),
          throwsA(isA<TrackerLimitReached>()),
        );
        expect(activeCount(), 5);
        expect(jsonEncode(HiveService.readTrackers()), before);
      },
    );
    test('${entry.key} permits fifth activation', () async {
      final items = await seed(4);
      await entry.value(items.last);
      expect(activeCount(), 5);
      expect(HiveService.readTracker(items.last.id)!['targetValue'], 7);
    });
  }

  test('create cannot bypass the same writer policy', () async {
    await seed(5);
    await expectLater(
      TrackerWriter.createTracker(title: 'Sixth'),
      throwsA(isA<TrackerLimitReached>()),
    );
    await expectLater(
      CategoryWriter.createCategory(title: 'Alias sixth', unit: ''),
      throwsA(isA<TrackerLimitReached>()),
    );
    expect(activeCount(), 5);
  });

  test(
    'archive create restore cycle cannot accumulate active trackers',
    () async {
      final items = await seed(5, 0);
      await TrackerWriter.setTrackerArchived(items.first.id, true);
      await TrackerWriter.createTracker(title: 'Replacement');
      await expectLater(
        TrackerWriter.setTrackerArchived(items.first.id, false),
        throwsA(isA<TrackerLimitReached>()),
      );
      expect(activeCount(), 5);
    },
  );

  test('bulk restore at four rejects both and retains selection', () async {
    final items = await seed(4, 2);
    final controller = container.read(archiveCenterControllerProvider.notifier);
    for (final item in items.skip(4)) {
      controller.toggleSelection(item.id);
    }
    final before = jsonEncode(HiveService.readTrackers());
    await expectLater(
      controller.unarchiveMany(items.skip(4).toList()),
      throwsA(isA<TrackerLimitReached>()),
    );
    expect(jsonEncode(HiveService.readTrackers()), before);
    expect(container.read(archiveCenterControllerProvider).selectedIds, {
      't4',
      't5',
    });
  });

  test('single archive controller shares the policy', () async {
    final items = await seed(5);
    await expectLater(
      container
          .read(archiveCenterControllerProvider.notifier)
          .unarchiveOne(items.last),
      throwsA(isA<TrackerLimitReached>()),
    );
    expect(activeCount(), 5);
  });

  test('concurrent create and restore reserve the last slot once', () async {
    final items = await seed(4);
    final outcomes = await Future.wait([
      TrackerWriter.createTracker(
        title: 'Concurrent',
      ).then((_) => true, onError: (Object _) => false),
      TrackerWriter.setTrackerArchived(
        items.last.id,
        false,
      ).then((_) => true, onError: (Object _) => false),
    ]);
    expect(outcomes.where((v) => v), hasLength(1));
    expect(activeCount(), 5);
  });

  for (final tier in ['plus', 'pro', null]) {
    test('paid/legacy tier $tier restores over five', () async {
      final items = await seed(5, 2);
      await HiveService.writeEntitlement({
        'isPremium': true,
        'subscriptionTier': tier,
        'premiumVerified': true,
        'premiumExpiresAt': DateTime.now()
            .add(const Duration(days: 20))
            .toIso8601String(),
      });
      expect(
        const PremiumService().hasAccess(PremiumFeature.unlimitedTrackers),
        isTrue,
      );
      await container
          .read(archiveCenterControllerProvider.notifier)
          .unarchiveMany(items.skip(5).toList());
      expect(activeCount(), 7);
    });
  }

  test('expired paid tier does not bypass free limit', () async {
    final items = await seed(5);
    await HiveService.writeEntitlement({
      'isPremium': true,
      'subscriptionTier': 'pro',
      'premiumVerified': true,
      'premiumExpiresAt': DateTime.now()
          .subtract(const Duration(days: 10))
          .toIso8601String(),
    });
    await expectLater(
      TrackerWriter.setTrackerArchived(items.last.id, false),
      throwsA(isA<TrackerLimitReached>()),
    );
    expect(activeCount(), 5);
  });

  test('existing over-cap data remains editable and archivable', () async {
    final items = await seed(7);
    await TrackerWriter.updateTracker(id: items.first.id, title: 'Edited');
    await TrackerWriter.setTrackerArchived(items[1].id, false);
    await TrackerWriter.setTrackerArchived(items[2].id, true);
    expect(activeCount(), 6);
    expect(HiveService.readTracker(items.first.id)!['title'], 'Edited');
    expect(HiveService.readTrackers(), hasLength(8));
  });

  test(
    'bulk deduplicates and preserves fresh metadata and missing/active records',
    () async {
      final items = await seed(3, 2);
      final activeBefore = HiveService.readTracker('t0');
      await HiveService.writeTracker('t4', {
        ...HiveService.readTracker('t4')!,
        'title': 'Newer stored title',
      });
      await container
          .read(archiveCenterControllerProvider.notifier)
          .unarchiveMany([...items, items.last]);
      expect(activeCount(), 5);
      expect(HiveService.readTracker('t0'), activeBefore);
      expect(HiveService.readTracker('t4')!['title'], 'Newer stored title');
      expect(HiveService.readTracker('t4')!['pinnedRank'], isNull);
      expect(HiveService.readTracker('t4')!['targetValue'], 7);
      await TrackerWriter.unarchiveTrackers(['missing', 't0']);
      expect(HiveService.readTracker('missing'), isNull);
      expect(activeCount(), 5);
    },
  );

  test('queued mutation does not rebind to another account', () async {
    final items = await seed(4);
    final pending = TrackerWriter.setTrackerArchived(items.last.id, false);
    final expectation = expectLater(
      pending,
      throwsA(isA<BackupOperationCancelled>()),
    );
    ScopeService.setCurrentUserId('other-account');
    await expectation;
    expect(HiveService.readTrackers(), isEmpty);
    ScopeService.setCurrentUserId(null);
    expect(activeCount(), 4);
  });

  test(
    'bulk and create compete without partial restore or a poisoned queue',
    () async {
      await seed(3, 3);
      final results = await Future.wait([
        TrackerWriter.unarchiveTrackers(['t3', 't4']).then(
          (_) => true,
          onError: (Object error) {
            expect(error, isA<TrackerLimitReached>());
            return false;
          },
        ),
        TrackerWriter.createTracker(title: 'Concurrent').then(
          (_) => true,
          onError: (Object error) {
            expect(error, isA<TrackerLimitReached>());
            return false;
          },
        ),
      ]);
      expect(results, [true, false]);
      expect(activeCount(), 5);
      expect(HiveService.readTracker('t5')!['isArchived'], isTrue);
      await TrackerWriter.setTrackerArchived('t0', true);
      await TrackerWriter.unarchiveTrackers(['t5']);
      expect(activeCount(), 5);
    },
  );

  testWidgets(
    'bulk publishes one complete local change and survives storage reopen',
    (tester) async {
      final observed = <int>[];
      await tester.runAsync(() async {
        await seed(3, 2);
        await HiveService.getOrCreateDeviceId();
        HiveService.setOnDataChanged(() => observed.add(activeCount()));
        await TrackerWriter.unarchiveTrackers(['t3', 't4']);
      });
      await tester.pumpWidget(const SizedBox.shrink());
      expect(observed, [5]);
      final before = jsonEncode(HiveService.readTrackers());
      HiveService.debugClearOnDataChangedForTesting();
      await tester.runAsync(
        () => HiveService.initForTesting(
          directory.path,
          cipher: HiveAesCipher(List.generate(32, (i) => (i * 13 + 7) % 256)),
        ),
      );
      expect(jsonEncode(HiveService.readTrackers()), before);
      expect(activeCount(), 5);
    },
  );

  test('queued and newly started writes cannot cross a wipe', () async {
    final items = await seed(4);
    final pending = TrackerWriter.setTrackerArchived(items.last.id, false);
    final rejected = expectLater(
      pending,
      throwsA(isA<BackupOperationCancelled>()),
    );
    await BackupLifecycle.wipe(() async {
      await expectLater(
        TrackerWriter.createTracker(title: 'During wipe'),
        throwsA(isA<BackupOperationCancelled>()),
      );
    });
    await rejected;
    expect(activeCount(), 4);
    await TrackerWriter.setTrackerArchived(items.last.id, false);
    expect(activeCount(), 5);
  });

  for (final language in ['en', 'tr']) {
    for (final atLimit in [true, false]) {
      for (final path in [
        'trackers',
        'archive-single',
        'archive-bulk',
        'legacy-archive',
        'legacy-switch',
        'legacy-detail',
      ]) {
        testWidgets(
          '$language $path atLimit=$atLimit honors restore authorization',
          (tester) async {
            tester.view.physicalSize = const Size(430, 960);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final bulk = path == 'archive-bulk';
            final active = (bulk ? 4 : 5) - (atLimit ? 0 : 1);
            await tester.runAsync(() => seed(active, bulk ? 2 : 1));
            final before = jsonEncode(HiveService.readTrackers());
            final Widget home = switch (path) {
              'trackers' => const TrackersScreen(),
              'legacy-archive' => const ArchivedCategoriesScreen(),
              'legacy-switch' => const CategoriesScreen(),
              'legacy-detail' => CategoryDetailScreen(categoryId: 't$active'),
              _ => const ArchiveCenterScreen(),
            };
            await tester.pumpWidget(
              UncontrolledProviderScope(
                container: container,
                child: MaterialApp(
                  locale: Locale(language),
                  supportedLocales: const [Locale('en'), Locale('tr')],
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  theme: buildAppTheme(),
                  home: home,
                ),
              ),
            );
            await tester.pumpAndSettle();
            final screen = find.byType(home.runtimeType);
            final l10n = AppLocalizations.of(tester.element(screen))!;
            expect(l10n.localeName, language);
            await tester.runAsync(() async {
              if (path == 'trackers') {
                await tester.tap(
                  find.text(LifeStrings(language == 'tr').trkArchived),
                );
                await tester.pumpAndSettle();
                await tester.tap(find.byKey(Key('tracker_menu_t$active')));
                await tester.pumpAndSettle();
                await tester.tap(find.text(l10n.trackersMenuUnarchive));
                await tester.pumpAndSettle();
              } else if (path == 'legacy-archive') {
                await tester.tap(find.text(LifeStrings(language == 'tr').undo));
              } else if (path == 'legacy-switch') {
                final target = find.ancestor(
                  of: find.text('Stored $active'),
                  matching: find.byType(VarlikBRow),
                );
                await tester.ensureVisible(target);
                await tester.tap(
                  find.descendant(of: target, matching: find.byType(Switch)),
                );
              } else if (path == 'legacy-detail') {
                final toggle = find.byType(Switch);
                await tester.ensureVisible(toggle);
                await tester.tap(toggle);
              } else {
                if (bulk) {
                  await tester.tap(find.text(l10n.archiveActionSelect));
                  await tester.pumpAndSettle();
                  for (final checkbox
                      in find.byType(Checkbox).evaluate().toList()) {
                    await tester.tap(find.byWidget(checkbox.widget));
                    await tester.pump();
                  }
                  await tester.tap(find.text(l10n.archiveBulkUnarchive(2)));
                } else {
                  await tester.tap(
                    find.byWidgetPredicate((w) => w is PopupMenuButton),
                  );
                  await tester.pumpAndSettle();
                  await tester.tap(find.text(l10n.archiveMenuUnarchive));
                }
                await tester.pumpAndSettle();
                await tester.tap(
                  find.widgetWithText(
                    FilledButton,
                    l10n.archiveDialogUnarchive,
                  ),
                );
                await tester.pumpAndSettle();
              }
              await tester.pumpAndSettle();
            });
            // The restore is real storage I/O followed by more real I/O (the
            // archive controller appends its log entry before it shows the
            // snackbar), so wait for the observable outcome instead of fixed
            // delays: the paywall at the limit, otherwise the restored tracker
            // and, on the archive screens, the confirmation snackbar.
            await pumpUntil(
              tester,
              () => atLimit
                  ? find.byType(PaywallScreen).evaluate().isNotEmpty
                  : activeCount() == 5 &&
                        (!path.startsWith('archive-') ||
                            find
                                .text(l10n.archiveSnackRestored)
                                .evaluate()
                                .isNotEmpty),
              description: atLimit
                  ? 'paywall at the tracker limit ($language $path)'
                  : 'restored tracker and confirmation ($language $path)',
            );
            await tester.pumpAndSettle();
            expect(
              find.byType(PaywallScreen),
              atLimit ? findsOneWidget : findsNothing,
            );
            if (atLimit) {
              expect(find.text(l10n.archiveSnackRestored), findsNothing);
              expect(jsonEncode(HiveService.readTrackers()), before);
              expect(activeCount(), active);
              if (bulk) {
                expect(
                  container.read(archiveCenterControllerProvider).selectedIds,
                  {'t$active', 't${active + 1}'},
                );
              }
            } else {
              expect(activeCount(), 5);
              expect(
                HiveService.readTracker('t$active')!['isArchived'],
                isFalse,
              );
              if (path.startsWith('archive-')) {
                expect(find.text(l10n.archiveSnackRestored), findsOneWidget);
              }
              if (bulk) {
                expect(
                  container.read(archiveCenterControllerProvider).selectedIds,
                  isEmpty,
                );
              }
            }
            expect(tester.takeException(), isNull);
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pumpAndSettle();
          },
        );
      }
    }
  }
}
