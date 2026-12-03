import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/tracker_erasure_service.dart';
import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/archive_center/presentation/archive_center_provider.dart';
import 'package:lifeos/features/archive_center/archive_center_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../../helpers/pump_until.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late ProviderContainer container;
  late List<Tracker> trackers;

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_archive_erasure_');
    ScopeService.setCurrentUserId('archive-owner');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 19 + 3) % 256)),
    );
    // Replace-restore first writes a safety export. Keep it inside the
    // fixture: otherwise it lands in the real ~/Documents on macOS and has
    // no export path at all on Linux CI ("Export not supported").
    final exports = await Directory('${fixture.path}/exports').create();
    HiveService.debugBackupExportDirectory = exports.path;
    container = ProviderContainer();
    trackers = [];
    for (var i = 0; i < 3; i++) {
      final tracker = Tracker(
        id: 'tracker-$i',
        title: 'Private tracker $i',
        icon: 'category',
        colorHex: '#5B8DEF',
        sortOrder: i,
        isArchived: i < 2,
        valueType: TrackerValueType.numeric,
        unit: 'count',
        createdAtEpochMs: 100,
        updatedAtEpochMs: 200,
      );
      trackers.add(tracker);
      await HiveService.writeTracker(tracker.id, tracker.toMap());
      await HiveService.writeTrackerEntry(
        'entry-$i',
        TrackerEntry(
          id: 'entry-$i',
          trackerId: tracker.id,
          occurredAt: DateTime(2026, 9, 13),
          entryDate: DateTime(2026, 9, 13),
          valueNum: 7,
          note: 'Private note $i',
          createdAtEpochMs: 100,
          updatedAtEpochMs: 200,
          isDeleted: false,
        ).toMap(),
      );
      await HiveService.writeTrackerPlan('plan-$i', {
        'id': 'plan-$i',
        'trackerId': tracker.id,
        'cadence': 'weekly',
        'title': 'Private plan $i',
        'body': 'Private plan detail $i',
        'createdAtEpochMs': 100,
        'updatedAtEpochMs': 200,
      });
    }
  });
  tearDown(() async {
    HiveService.debugBackupExportDirectory = null;
    container.dispose();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  for (final bulk in [false, true]) {
    test(
      'archive erasure bulk=$bulk retains minimal intent and removes all content',
      () async {
        final untouched = jsonEncode([
          HiveService.readTracker('tracker-2'),
          HiveService.readEntry('entry-2'),
          HiveService.readTrackerPlan('plan-2'),
        ]);
        final controller = container.read(
          archiveCenterControllerProvider.notifier,
        );
        if (bulk) {
          await controller.deleteMany(trackers.take(2).toList());
        } else {
          await controller.deleteOne(trackers.first);
        }
        for (var i = 0; i < (bulk ? 2 : 1); i++) {
          expect(HiveService.readTracker('tracker-$i'), isNull);
          expect(HiveService.readEntry('entry-$i'), isNull);
          expect(HiveService.readTrackerPlan('plan-$i'), isNull);
          for (final (type, id) in [
            ('tracker', 'tracker-$i'),
            ('entry', 'entry-$i'),
            ('plan', 'plan-$i'),
          ]) {
            final marker = HiveService.readTombstone(id);
            expect(
              marker,
              isNotNull,
              reason: 'Durable deletion intent for $id',
            );
            expect(marker!['entityType'], type);
            expect(marker['permanent'], isTrue);
            expect(jsonEncode(marker), isNot(contains('Private')));
            expect(marker['deletedAtEpochMs'], isA<int>());
          }
        }
        expect(
          jsonEncode([
            HiveService.readTracker('tracker-2'),
            HiveService.readEntry('entry-2'),
            HiveService.readTrackerPlan('plan-2'),
          ]),
          untouched,
        );
      },
    );
  }

  test(
    'stale archived object cannot erase a newly active stored tracker',
    () async {
      final raw = {
        ...HiveService.readTracker('tracker-0')!,
        'isArchived': false,
      };
      await HiveService.writeTracker('tracker-0', raw);
      await container
          .read(archiveCenterControllerProvider.notifier)
          .deleteOne(trackers.first);
      expect(HiveService.readTracker('tracker-0'), raw);
      expect(HiveService.readEntry('entry-0'), isNotNull);
      expect(HiveService.readTrackerPlan('plan-0'), isNotNull);
      expect(HiveService.readTombstones(), isEmpty);
    },
  );

  test('ordinary active input is not erased', () async {
    await container.read(archiveCenterControllerProvider.notifier).deleteMany([
      trackers.last,
    ]);
    expect(HiveService.readTracker('tracker-2'), isNotNull);
    expect(HiveService.readEntry('entry-2'), isNotNull);
    expect(HiveService.readTrackerPlan('plan-2'), isNotNull);
  });

  test(
    'an older backup cannot clear permanent intent or resurrect erased content',
    () async {
      final backup = jsonEncode(await HiveService.exportBackupMap());
      await TrackerErasureService.deleteArchived(['tracker-0']);
      await HiveService.restoreBackupFromJson(
        backup,
        mode: RestoreMode.replace,
      );
      expect(HiveService.readTombstone('tracker-0')?['permanent'], true);
      expect(HiveService.readTracker('tracker-0'), isNull);
      expect(HiveService.readEntry('entry-0'), isNull);
      expect(HiveService.readTrackerPlan('plan-0'), isNull);
      expect(HiveService.readTracker('tracker-2'), isNotNull);
    },
  );

  test(
    'late local writes and tombstone downgrade cannot resurrect permanent IDs',
    () async {
      final raw = HiveService.readTracker('tracker-0')!;
      final e = HiveService.readEntry('entry-0')!;
      final p = HiveService.readTrackerPlan('plan-0')!;
      await TrackerErasureService.deleteArchived(['tracker-0']);
      for (final action in <Future<void> Function()>[
        () => HiveService.writeTracker('tracker-0', raw),
        () => HiveService.writeCategory('tracker-0', raw),
        () => HiveService.writeTrackers({'tracker-0': raw}),
        () => HiveService.writeTrackerEntry('entry-0', e),
        () => HiveService.writeTrackerEntry('new-entry', {
          ...e,
          'id': 'new-entry',
        }),
        () => HiveService.writeTrackerPlan('plan-0', p),
        () =>
            HiveService.writeTrackerPlan('new-plan', {...p, 'id': 'new-plan'}),
      ]) {
        await expectLater(action(), throwsStateError);
      }
      await HiveService.writeTombstone(
        id: 'tracker-0',
        entityType: 'tracker',
        deviceId: 'old',
      );
      await HiveService.writeTombstoneRaw({
        'id': 'tracker-0',
        'entityType': 'tracker',
        'deletedAtEpochMs': DateTime.now().millisecondsSinceEpoch + 999999,
        'deviceId': 'old',
      });
      await HiveService.deleteTombstone('tracker-0');
      expect(HiveService.readTombstone('tracker-0')?['permanent'], true);
      expect(
        HiveService.readTrackerEntries().where(
          (r) => r['trackerId'] == 'tracker-0',
        ),
        isEmpty,
      );
    },
  );

  for (final deleteFirst in [true, false]) {
    test(
      'activation and deletion use one queue, deleteFirst=$deleteFirst',
      () async {
        if (deleteFirst) {
          final erased = TrackerErasureService.deleteArchived(['tracker-0']);
          final restored = TrackerWriter.unarchiveTrackers(['tracker-0']);
          await Future.wait([erased, restored]);
          expect(HiveService.readTracker('tracker-0'), isNull);
        } else {
          final restored = TrackerWriter.unarchiveTrackers(['tracker-0']);
          final erased = TrackerErasureService.deleteArchived(['tracker-0']);
          await Future.wait([restored, erased]);
          expect(HiveService.readTracker('tracker-0')?['isArchived'], false);
          expect(HiveService.readTombstone('tracker-0'), isNull);
        }
      },
    );
  }

  test(
    'untrusted raw tombstone cannot authorize permanent remote erasure',
    () async {
      await HiveService.writeTombstoneRaw({
        'id': 'tracker-2',
        'entityType': 'tracker',
        'deletedAtEpochMs': 999,
        'deviceId': 'backup',
        'permanent': true,
        'title': 'untrusted',
      });
      expect(HiveService.readTombstone('tracker-2')!.keys.toSet(), {
        'id',
        'entityType',
        'deletedAtEpochMs',
        'deviceId',
      });
      expect(HiveService.isPermanentlyErased('tracker-2'), false);
    },
  );

  test(
    'clearing a cache does not cancel an offline permanent erasure',
    () async {
      await TrackerErasureService.deleteArchived(['tracker-0']);
      await HiveService.clearLocalCache();
      expect(HiveService.readTombstone('tracker-0')?['permanent'], true);
      expect(HiveService.readTombstone('entry-0')?['permanent'], true);
    },
  );

  test(
    'legacy isDeleted archive state follows the same erasure boundary',
    () async {
      final raw = {...HiveService.readTracker('tracker-0')!};
      raw.remove('isArchived');
      raw['isDeleted'] = true;
      await HiveService.writeTracker('tracker-0', raw);
      final result = await TrackerErasureService.deleteArchived(['tracker-0']);
      expect(result.deletedCount, 1);
      expect(HiveService.readTracker('tracker-0'), isNull);
      expect(HiveService.readTombstone('plan-0')?['permanent'], true);
    },
  );

  test(
    'offline erasure intent survives closing and reopening encrypted storage',
    () async {
      await TrackerErasureService.deleteArchived(['tracker-0']);
      await Hive.close();
      await HiveService.initForTesting(
        fixture.path,
        cipher: HiveAesCipher(List.generate(32, (i) => (i * 19 + 3) % 256)),
      );
      expect(HiveService.readTombstone('tracker-0')?['permanent'], true);
      expect(HiveService.readTombstone('entry-0')?['permanent'], true);
      expect(TrackerErasureService.isPending, true);
      expect(HiveService.readTracker('tracker-0'), isNull);
      expect(HiveService.readTrackerPlan('plan-0'), isNull);
    },
  );

  for (final language in ['en', 'tr']) {
    for (final bulk in [false, true]) {
      for (final outcome in ['offline', 'guest', 'storage-error']) {
        testWidgets('archive UI $language bulk=$bulk outcome=$outcome', (
          tester,
        ) async {
          tester.view.physicalSize = const Size(430, 960);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          if (outcome == 'guest') {
            await tester.runAsync(() async {
              final roots = HiveService.readTrackers();
              final entries = HiveService.readTrackerEntries();
              final plans = HiveService.readTrackerPlans();
              ScopeService.setCurrentUserId(null);
              for (final r in roots) {
                await HiveService.writeTracker(r['id'] as String, r);
              }
              for (final r in entries) {
                await HiveService.writeTrackerEntry(r['id'] as String, r);
              }
              for (final r in plans) {
                await HiveService.writeTrackerPlan(r['id'] as String, r);
              }
            });
          }
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                locale: Locale(language),
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                theme: buildAppTheme(),
                home: const ArchiveCenterScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final l10n = AppLocalizations.of(
            tester.element(find.byType(ArchiveCenterScreen)),
          )!;
          expect(l10n.localeName, language);
          await tester.runAsync(() async {
            if (bulk) {
              await tester.tap(find.text(l10n.archiveActionSelect));
              await tester.pumpAndSettle();
              for (final checkbox
                  in find.byType(Checkbox).evaluate().toList()) {
                await tester.tap(find.byWidget(checkbox.widget));
                await tester.pump();
              }
              await tester.tap(find.text(l10n.archiveBulkDelete));
            } else {
              await tester.tap(
                find.byWidgetPredicate((w) => w is PopupMenuButton).first,
              );
              await tester.pumpAndSettle();
              await tester.tap(find.text(l10n.archiveMenuDeletePermanently));
            }
            await tester.pumpAndSettle();
            expect(
              find.text(
                bulk ? l10n.archiveDeleteManyBody : l10n.archiveDeleteOneBody,
              ),
              findsOneWidget,
            );
            if (outcome == 'storage-error') {
              await Hive.box<Map>('lifeos_tombstones').close();
            }
            await tester.tap(find.text(l10n.archiveDialogDeletePermanently));
          });
          // LIFE-185: wait for the END of the erasure, not an assumed IO speed.
          // While `_erasing` is true the screen shows an endless
          // LinearProgressIndicator, so `pumpAndSettle` never settles by itself:
          // it only "works" by burning virtual time until the real IO happens
          // to finish. The old fixed 100 ms + pumpAndSettle therefore raced the
          // real erasure IO and, under load, timed out (and the expectations
          // below saw half-finished state). The end is the final snackbar
          // message AND the progress indicator being gone. (The persistent
          // `archiveRemotePending` banner is NOT an end signal: it is already
          // visible while the erasure is still running.)
          final outcomeText = switch (outcome) {
            'offline' => l10n.archiveDeletedLocally,
            'guest' =>
              bulk ? l10n.archiveSnackDeletedMany(2) : l10n.archiveSnackDeleted,
            _ => l10n.genericError,
          };
          await pumpUntil(
            tester,
            () =>
                find.text(outcomeText).evaluate().isNotEmpty &&
                find.byType(LinearProgressIndicator).evaluate().isEmpty,
            description:
                'archive erasure end "$outcomeText" '
                '($language bulk=$bulk $outcome)',
          );
          await tester.pumpAndSettle();
          if (outcome == 'storage-error') {
            expect(find.text(l10n.genericError), findsOneWidget);
            expect(HiveService.readTracker('tracker-0'), isNotNull);
            expect(HiveService.readEntry('entry-0'), isNotNull);
            expect(HiveService.readTrackerPlan('plan-0'), isNotNull);
          } else {
            expect(HiveService.readTracker('tracker-0'), isNull);
            expect(HiveService.readTrackerPlan('plan-0'), isNull);
            if (outcome == 'offline') {
              expect(find.text(l10n.archiveDeletedLocally), findsOneWidget);
              expect(find.text(l10n.archiveRemotePending), findsOneWidget);
              expect(find.text(l10n.retry), findsOneWidget);
              expect(find.text(l10n.archiveSnackDeleted), findsNothing);
            } else {
              expect(
                find.text(
                  bulk
                      ? l10n.archiveSnackDeletedMany(2)
                      : l10n.archiveSnackDeleted,
                ),
                findsOneWidget,
              );
              expect(find.text(l10n.archiveRemotePending), findsNothing);
            }
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
