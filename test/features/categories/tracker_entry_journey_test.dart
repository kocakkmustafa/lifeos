import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/trackers/tracker_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 13 + 7) % 256));
  setUp(() async {
    directory = await Directory.systemTemp.createTemp(
      'lifeos_tracker_journey_',
    );
    await HiveService.initForTesting(directory.path, cipher: cipher);
    expect(SyncService.isEnabled, isFalse);
  });
  tearDown(() async {
    await Hive.close();
    HiveService.debugResetInitializedForTesting();
    await directory.delete(recursive: true);
  });

  for (final language in ['en', 'tr']) {
    testWidgets('$language tracker add edit delete survives store reopen', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(430, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final ids = (await tester.runAsync(() async {
        final target = await TrackerWriter.createTracker(
          title: 'Synthetic tracker',
          unit: 'unit',
          valueType: TrackerValueType.numeric,
        );
        final other = await TrackerWriter.createTracker(
          title: 'Protected synthetic tracker',
          unit: 'unit',
          valueType: TrackerValueType.numeric,
        );
        await TrackerEntryWriter.addEntry(
          trackerId: other,
          occurredAt: DateTime(2026, 10, 1),
          valueNum: 4,
          note: 'Protected synthetic record',
        );
        return [target, other];
      }))!;
      final protected = jsonEncode(HiveService.readTrackerEntries());
      debugPrint('TRACKER_JOURNEY $language seed complete');
      ProviderContainer? container;
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        container?.dispose();
      });
      List<Map<String, dynamic>> rows() => HiveService.readTrackerEntries()
          .where((row) => row['trackerId'] == ids.first)
          .toList();
      Future<void> mount() async {
        container = ProviderContainer();
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container!,
            child: MaterialApp(
              theme: buildAppTheme(),
              locale: Locale(language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: TrackerDetailScreen(trackerId: ids.first),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      Future<void> reopen() async {
        await tester.pumpWidget(const SizedBox.shrink());
        container!.dispose();
        container = null;
        await tester.runAsync(() async {
          await Hive.close();
          HiveService.debugResetInitializedForTesting();
          await HiveService.initForTesting(directory.path, cipher: cipher);
        });
        await mount();
      }

      Future<void> commit(Finder button, bool Function() done) async {
        final before = container!.read(appRefreshProvider);
        // A Hive put updates its memory cache before disk IO is complete.
        // Wait for the real writer's final refresh before closing any box.
        await tester.runAsync(() async {
          await tester.tap(button);
          for (
            var i = 0;
            i < 100 && container!.read(appRefreshProvider) == before;
            i++
          ) {
            await Future<void>.delayed(const Duration(milliseconds: 10));
          }
          expect(container!.read(appRefreshProvider), greaterThan(before));
        });
        await tester.pumpAndSettle();
        expect(done(), isTrue);
        expect(tester.takeException(), isNull);
        expect(SyncService.isEnabled, isFalse);
      }

      await mount();
      debugPrint('TRACKER_JOURNEY $language mount complete');
      final labels = AppLocalizations.of(
        tester.element(find.byType(TrackerDetailScreen)),
      )!;
      expect(find.text(labels.trackerDetailEmptyEntries), findsOneWidget);
      await tester.runAsync(
        () => tester.tap(find.byKey(const Key('tracker_add_entry'))),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('entry_value_input')),
        '12,5',
      );
      await tester.enterText(
        find.byKey(const Key('entry_note_input')),
        'Synthetic initial note',
      );
      await commit(
        find.byKey(const Key('entry_save_button')),
        () => rows().length == 1,
      );
      debugPrint('TRACKER_JOURNEY $language add complete');
      final first = Map<String, dynamic>.of(rows().single);
      expect(first['valueNum'], 12.5);
      expect(first['note'], 'Synthetic initial note');
      expect(find.text('12.50 unit'), findsOneWidget);
      await reopen();
      expect(rows().single, first);
      expect(find.text('12.50 unit'), findsOneWidget);

      Finder menu() => find.byWidgetPredicate((w) => w is PopupMenuButton);
      await tester.runAsync(() => tester.tap(menu()));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => tester.tap(find.text(labels.trackerDetailMenuEdit)),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('entry_note_input')))
            .controller!
            .text,
        'Synthetic initial note',
      );
      await tester.enterText(
        find.byKey(const Key('entry_value_input')),
        '7.25',
      );
      await tester.enterText(
        find.byKey(const Key('entry_note_input')),
        'Synthetic edited note',
      );
      await commit(
        find.byKey(const Key('entry_save_button')),
        () => rows().single['valueNum'] == 7.25,
      );
      debugPrint('TRACKER_JOURNEY $language edit complete');
      final edited = Map<String, dynamic>.of(rows().single);
      expect(edited['id'], first['id']);
      expect(edited['createdAtEpochMs'], first['createdAtEpochMs']);
      expect(edited['note'], 'Synthetic edited note');
      await reopen();
      expect(rows().single, edited);
      expect(find.text('7.25 unit'), findsOneWidget);

      // A canceled delete preserves the exact stored record.
      Future<void> askDelete() async {
        await tester.runAsync(() => tester.tap(menu()));
        await tester.pumpAndSettle();
        await tester.runAsync(
          () => tester.tap(find.text(labels.trackerDetailMenuDelete)),
        );
        await tester.pumpAndSettle();
      }

      await askDelete();
      await tester.tap(
        find.widgetWithText(TextButton, labels.trackerDetailButtonCancel),
      );
      await tester.pumpAndSettle();
      expect(rows().single, edited);
      await askDelete();
      await commit(
        find.widgetWithText(FilledButton, labels.trackerDetailButtonDelete),
        () => rows().single['isDeleted'] == true,
      );
      debugPrint('TRACKER_JOURNEY $language delete complete');
      expect(find.text(labels.trackerDetailEmptyEntries), findsOneWidget);
      await reopen();
      expect(rows().single['isDeleted'], isTrue);
      expect(find.text('7.25 unit'), findsNothing);
      expect(find.text(labels.trackerDetailEmptyEntries), findsOneWidget);
      expect(
        jsonEncode(
          HiveService.readTrackerEntries()
              .where((row) => row['trackerId'] == ids.last)
              .toList(),
        ),
        protected,
      );
    });
  }
}
