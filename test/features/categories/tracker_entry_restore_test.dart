import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/tracker_mutations.dart';
import 'package:lifeos/features/trackers/tracker_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_varlik_b.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  registerTrackerEntryRestoreTests();
}

void registerTrackerEntryRestoreTests({
  bool useSyntheticViewport = true,
  bool includeWriterTests = true,
  Future<void> Function(WidgetTester tester, String name)? onEvidence,
}) {
  late Directory fixture;
  late String trackerId;
  ProviderContainer? container;
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 13 + 5) % 256));
  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (call) async {
            expect(call.method, 'read');
            return 'synthetic-restore-qa-device';
          },
        );
    debugPrint('RESTORE_PHASE setup');
    ScopeService.setCurrentUserId(null);
    fixture = await Directory.systemTemp.createTemp('lifeos_restore_qa_');
    // LIFE-234: açıcı anahtarsız kutuyu düz açmaz; bu testin güvenli depo
    // taklidi geçerli anahtar vermez (Linux CI'da kısayol yok), aynı anahtar.
    // initForTesting kutuları açtığı için sağlayıcı ONDAN ÖNCE bağlanır.
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting(fixture.path, cipher: cipher);
    trackerId = await TrackerWriter.createTracker(
      title: 'Synthetic restore tracker',
      unit: 'unit',
      valueType: TrackerValueType.numeric,
    );
    expect(SyncService.isEnabled, isFalse);
    debugPrint('RESTORE_PHASE setup ready');
  });
  tearDown(() async {
    container?.dispose();
    container = null;
    SyncService.stopBackground();
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    HiveService.debugResetInitializedForTesting();
    EncryptedBoxOpener.debugCipherProvider = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          null,
        );
    debugPrint('RESTORE_FIXTURE_CLOSED ${fixture.path}');
  });

  Future<String> seed({
    TrackerValueType type = TrackerValueType.numeric,
  }) async {
    await TrackerWriter.updateTracker(
      id: trackerId,
      title: 'Synthetic restore tracker',
      valueType: type,
      scaleMin: type == TrackerValueType.scale ? 0 : null,
      scaleMax: type == TrackerValueType.scale ? 10 : null,
    );
    final id = await TrackerEntryWriter.addEntryWithId(
      trackerId: trackerId,
      occurredAt: DateTime(2026, 10, 10, 8, 15),
      valueNum:
          type == TrackerValueType.numeric || type == TrackerValueType.scale
          ? 7.25
          : null,
      valueBool: type == TrackerValueType.boolean ? false : null,
      valueText: type == TrackerValueType.text ? 'Synthetic text' : null,
      note: 'Synthetic saved note',
      meta: {
        'source': 'quick_add',
        'classification': {
          'area': 'health',
          'tags': ['synthetic'],
        },
      },
    );
    await TrackerEntryWriter.deleteEntry(id);
    return id;
  }

  Future<void> reopen() async {
    await Hive.close();
    HiveService.debugResetInitializedForTesting();
    await HiveService.initForTesting(fixture.path, cipher: cipher);
  }

  if (includeWriterTests) {
    for (final type in TrackerValueType.values) {
      test(
        '$type restores content once under fresh ID and preserves tombstone on disk',
        () async {
          final id = await seed(type: type);
          final original = HiveService.readEntry(id)!;
          final cursor = DateTime.now()
              .add(const Duration(minutes: 1))
              .millisecondsSinceEpoch;
          await HiveService.updateScopedMeta({'lastSyncAtEpochMs': cursor});
          final copies = await Future.wait(
            List.generate(
              4,
              (_) =>
                  TrackerEntryWriter.restoreEntry(id: id, trackerId: trackerId),
            ),
          );
          expect(copies.toSet(), hasLength(1));
          expect(copies.first, isNot(id));
          final restored = HiveService.readEntry(copies.first)!;
          for (final key in [
            'trackerId',
            'occurredAtEpochMs',
            'entryDateEpochMs',
            'valueNum',
            'valueBool',
            'valueText',
            'note',
          ]) {
            expect(restored[key], original[key], reason: key);
          }
          expect(restored['meta'], {
            ...original['meta'] as Map,
            trackerEntryRestoreSourceKey: id,
          });
          expect(restored['isDeleted'], false);
          expect(restored['createdAtEpochMs'], greaterThan(cursor));
          expect(HiveService.readEntry(id), original);
          container = ProviderContainer();
          expect(
            container!
                .read(deletedTrackerEntriesProvider(trackerId))
                .requireValue,
            isEmpty,
          );
          await reopen();
          expect(HiveService.readEntry(id), original);
          expect(HiveService.readEntry(copies.first), restored);
          expect(HiveService.readTrackerEntries(), hasLength(2));
        },
      );
    }
    for (final invalid in [
      'missing',
      'live',
      'wrong tracker',
      'archived',
      'erased entry',
      'erased tracker',
      'foreign scope',
    ]) {
      test(
        'restore rejects $invalid without writing or resurrecting source',
        () async {
          final id = await seed();
          if (invalid == 'live') {
            final row = HiveService.readEntry(id)!..['isDeleted'] = false;
            await HiveService.writeTrackerEntry(id, row);
          } else if (invalid == 'archived') {
            await TrackerWriter.archiveTracker(trackerId);
          } else if (invalid.startsWith('erased')) {
            await HiveService.writePermanentErasures({
              invalid == 'erased entry' ? id : trackerId:
                  invalid == 'erased entry' ? 'entry' : 'tracker',
            });
          } else if (invalid == 'foreign scope') {
            ScopeService.setCurrentUserId('synthetic-other-account');
          }
          final before = HiveService.readTrackerEntries();
          await expectLater(
            TrackerEntryWriter.restoreEntry(
              id: invalid == 'missing' ? 'missing-id' : id,
              trackerId: invalid == 'wrong tracker' ? 'wrong-id' : trackerId,
            ),
            throwsStateError,
          );
          expect(HiveService.readTrackerEntries(), before);
          ScopeService.setCurrentUserId(null);
          expect(HiveService.readTrackerEntries(), hasLength(1));
        },
      );
    }
    test(
      'queued restore is cancelled after account switch and provider hides old scope',
      () async {
        final id = await seed();
        container = ProviderContainer();
        expect(
          container!
              .read(deletedTrackerEntriesProvider(trackerId))
              .requireValue,
          hasLength(1),
        );
        final entered = Completer<void>();
        final release = Completer<void>();
        final hold = TrackerMutations.run((_) async {
          entered.complete();
          await release.future;
        });
        await entered.future;
        final pending = TrackerEntryWriter.restoreEntry(
          id: id,
          trackerId: trackerId,
        );
        final assertion = expectLater(
          pending,
          throwsA(isA<BackupOperationCancelled>()),
        );
        ScopeService.setCurrentUserId('synthetic-other-account');
        release.complete();
        // The blocker itself also loses its scope lease.
        await expectLater(hold, throwsA(isA<BackupOperationCancelled>()));
        await assertion;
        expect(HiveService.readTrackerEntries(), isEmpty);
        expect(
          container!
              .read(deletedTrackerEntriesProvider(trackerId))
              .requireValue,
          isEmpty,
        );
        ScopeService.setCurrentUserId(null);
        expect(HiveService.readTrackerEntries(), hasLength(1));
        expect(HiveService.readEntry(id)?['isDeleted'], true);
      },
    );
  }

  Future<void> io(WidgetTester tester, Future<void> Function() action) async {
    var done = false;
    Object? error;
    StackTrace? stack;
    await tester.runAsync(() async {
      unawaited(
        action().then<void>(
          (_) => done = true,
          onError: (Object e, StackTrace s) {
            error = e;
            stack = s;
            done = true;
          },
        ),
      );
    });
    final clock = Stopwatch()..start();
    while (!done && clock.elapsed < const Duration(seconds: 5)) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(done, true);
    if (error != null) Error.throwWithStackTrace(error!, stack!);
  }

  for (final language in ['en', 'tr']) {
    testWidgets(
      '$language deleted list handles disk error, double tap and restart without changing another tracker',
      (tester) async {
        if (useSyntheticViewport) {
          tester.view.physicalSize = const Size(430, 1000);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
        }
        late String id;
        late String protectedId;
        await io(tester, () async {
          id = await seed();
          final other = await TrackerWriter.createTracker(
            title: 'Protected synthetic tracker',
            unit: 'unit',
            valueType: TrackerValueType.text,
          );
          protectedId = await TrackerEntryWriter.addEntryWithId(
            trackerId: other,
            occurredAt: DateTime(2026, 10, 9),
            valueText: 'Protected synthetic row',
          );
          await TrackerEntryWriter.deleteEntry(protectedId);
        });
        debugPrint('RESTORE_PHASE seeded');
        final source = HiveService.readEntry(id)!;
        final protectedRow = HiveService.readEntry(protectedId)!;
        container = ProviderContainer();
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container!,
            child: MaterialApp(
              locale: Locale(language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: TrackerDetailScreen(trackerId: trackerId),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final labels = AppLocalizations.of(
          tester.element(find.byType(TrackerDetailScreen)),
        )!;
        debugPrint('RESTORE_PHASE mounted');
        await tester.tap(find.byKey(const Key('tracker_deleted_entries')));
        await tester.pumpAndSettle();
        expect(
          find.text(LifeStrings(language == 'tr').trkDeletedTitle),
          findsOneWidget,
        );
        expect(find.text('7.25 unit'), findsOneWidget);
        expect(find.textContaining('2026-10-10 08:15'), findsOneWidget);
        expect(find.textContaining('Synthetic saved note'), findsOneWidget);
        expect(find.byKey(Key('deleted_entry_$protectedId')), findsNothing);
        if (onEvidence != null) {
          await onEvidence(tester, '${language}_deleted_preview');
        }
        await io(tester, () async {
          await Hive.close();
          HiveService.debugResetInitializedForTesting();
        });
        await tester.tap(find.byKey(Key('restore_entry_$id')));
        debugPrint('RESTORE_PHASE failed tap');
        final failureClock = Stopwatch()..start();
        while (find
                .textContaining(labels.categoriesActionFailed)
                .evaluate()
                .isEmpty &&
            failureClock.elapsed < const Duration(seconds: 5)) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump(const Duration(milliseconds: 10));
        }
        await tester.pumpAndSettle();
        debugPrint('RESTORE_PHASE failure visible');
        expect(
          find.textContaining(labels.categoriesActionFailed),
          findsOneWidget,
        );
        expect(find.byKey(Key('deleted_entry_$id')), findsOneWidget);
        expect(tester.takeException(), isNull);
        await io(
          tester,
          () => HiveService.initForTesting(fixture.path, cipher: cipher),
        );
        debugPrint('RESTORE_PHASE reopened');
        final refresh = container!.read(appRefreshProvider);
        await tester.tap(find.byKey(Key('restore_entry_$id')));
        await tester.tap(find.byKey(Key('restore_entry_$id')));
        final clock = Stopwatch()..start();
        while (container!.read(appRefreshProvider) == refresh &&
            clock.elapsed < const Duration(seconds: 5)) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump(const Duration(milliseconds: 10));
        }
        expect(container!.read(appRefreshProvider), greaterThan(refresh));
        await tester.pumpAndSettle();
        expect(
          find.text(LifeStrings(language == 'tr').trkDeletedEmpty),
          findsOneWidget,
        );
        final restored = HiveService.readTrackerEntries()
            .where((row) => row['isDeleted'] == false)
            .single;
        expect(HiveService.readEntry(id), source);
        expect(HiveService.readEntry(protectedId), protectedRow);
        await tester.tap(
          find.byTooltip(
            MaterialLocalizations.of(
              tester.element(find.byType(Scaffold).first),
            ).backButtonTooltip,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('7.25 unit'), findsOneWidget);
        if (onEvidence != null) {
          await onEvidence(tester, '${language}_restored_record');
        }
        await tester.pumpWidget(const SizedBox.shrink());
        container!.dispose();
        container = null;
        debugPrint('RESTORE_PHASE unmounted');
        await io(tester, reopen);
        debugPrint('RESTORE_PHASE persisted');
        expect(HiveService.readEntry(id), source);
        expect(HiveService.readEntry(protectedId), protectedRow);
        expect(HiveService.readEntry(restored['id'] as String), restored);
        expect(HiveService.readTrackerEntries(), hasLength(3));
        expect(tester.takeException(), isNull);
        // Leave the shared mutation tail in the real IO zone, not this test's
        // FakeAsync zone, before the next fixture queues another writer.
        await io(tester, () => TrackerMutations.run((_) async {}));
        await io(tester, () async {
          await Hive.close();
          HiveService.debugResetInitializedForTesting();
        });
      },
    );
  }
}
