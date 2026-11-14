@Timeout(Duration(minutes: 3))
library;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/cycle_brain_controller.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/brain/presentation/brain_settings_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Ekran mentör hafızası için tercih okur; kanal yoksa hata test
  // bittikten sonra raporlanıp testi düşürebiliyordu.
  setUp(() => SharedPreferences.setMockInitialValues({}));
  TestWidgetsFlutterBinding.ensureInitialized();
  late BrainDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = BrainDatabase(NativeDatabase.memory());
    container = ProviderContainer(overrides: persistentBrainOverrides(db));
    final repo = container.read(brainRepositoryProvider);
    final now = DateTime.now();
    final dayKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    for (final (id, kind, family, data)
        in <(String, String, CellFamily, Map<String, Object?>)>[
          (
            'mood:$dayKey',
            'mood',
            CellFamily.measurement,
            {
              'value': 4,
              'note': 'synthetic-private-diary',
              'gratitude': 'synthetic-private-gratitude',
            },
          ),
          ('energy:$dayKey', 'energy', CellFamily.measurement, {'value': 3}),
          (
            'cycle:profile',
            'menstrual_cycle',
            CellFamily.entity,
            {
              'cycleLength': 28,
              'lastPeriodStart': now.toIso8601String(),
              'regularity': 'synthetic-private-cycle',
              'status': 'synthetic-private-status',
            },
          ),
        ]) {
      await repo.upsertCell(
        Cell(
          id: id,
          family: family,
          domain: LifeDomain.health,
          kind: kind,
          label: 'synthetic-private-label',
          occurredAt: now,
          recordedAt: now,
          provenance: Provenance.userStated,
          data: data,
        ),
      );
    }
    await db.customStatement(
      'INSERT INTO edges '
      '(id,from_cell_id,to_cell_id,type,weight,confidence,provenance) '
      "VALUES ('edge','mood:$dayKey','energy:$dayKey','temporal',1,1,'userStated')",
    );
    final index = container.read(semanticIndexProvider);
    await index.put('mood:$dayKey', [1, 0]);
    await index.put('orphan-vector', [0, 1]);
    expect(
      (await container.read(moodHistoryProvider.future)).single.note,
      'synthetic-private-diary',
    );
    expect(
      (await container.read(moodTodayProvider.future))?.gratitude,
      'synthetic-private-gratitude',
    );
    expect(
      (await container.read(cycleProfileProvider.future))?.regularity,
      'synthetic-private-cycle',
    );
    expect(
      (await container.read(brainCrossMetricInsightsProvider.future)).series,
      isNotEmpty,
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  for (final language in ['en', 'tr']) {
    for (final target in [
      'stores',
      'mood',
      'today',
      'cycle',
      'insights',
      'failure',
      'cancel',
    ]) {
      testWidgets('confirmed Brain reset $language clears $target', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(430, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        if (target == 'failure') {
          await tester.runAsync(
            () => db.customStatement(
              "CREATE TRIGGER deny_brain_delete BEFORE DELETE ON cells "
              "BEGIN SELECT RAISE(ABORT, 'synthetic delete failure'); END;",
            ),
          );
        }
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              locale: Locale(language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: buildAppTheme(),
              home: const BrainSettingsScreen(),
            ),
          ),
        );
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          await tester.pumpAndSettle();
          final l10n = AppLocalizations.of(
            tester.element(find.byType(BrainSettingsScreen)),
          )!;
          expect(l10n.localeName, language);
          final button = find.widgetWithText(
            LifeButton,
            l10n.brainSettingsResetButton,
          );
          await tester.scrollUntilVisible(button, 250);
          // scrollUntilVisible may stop with the button's center still
          // clipped at the viewport edge; the tap would then miss it.
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          await tester.tap(button);
          // Reset is locked while its confirmation is open; do not wait for
          // the progress animation behind the dialog to stop by itself.
          await tester.pump(const Duration(milliseconds: 300));
          await tester.tap(
            target == 'cancel'
                ? find.widgetWithText(TextButton, l10n.brainSettingsCancel)
                : find.byType(ElevatedButton),
          );
          await Future<void>.delayed(const Duration(milliseconds: 100));
          await tester.pumpAndSettle();
          if (target == 'failure') {
            expect(find.text(l10n.brainSettingsResetDone), findsNothing);
            expect(find.text(l10n.genericError), findsOneWidget);
            expect(
              await container.read(brainRepositoryProvider).cellCount(),
              3,
            );
          } else if (target == 'cancel') {
            expect(
              await container.read(brainRepositoryProvider).cellCount(),
              3,
            );
            expect(await container.read(semanticIndexProvider).size(), 2);
            expect(find.text(l10n.brainSettingsResetDone), findsNothing);
          } else {
            expect(find.text(l10n.brainSettingsResetDone), findsOneWidget);
            switch (target) {
              case 'stores':
                expect(await db.select(db.cells).get(), isEmpty);
                expect(await db.select(db.edges).get(), isEmpty);
                expect(await db.select(db.vectors).get(), isEmpty);
              case 'mood':
                expect(
                  await container.read(moodHistoryProvider.future),
                  isEmpty,
                );
              case 'today':
                expect(await container.read(moodTodayProvider.future), isNull);
              case 'cycle':
                expect(
                  await container.read(cycleProfileProvider.future),
                  isNull,
                );
              case 'insights':
                expect(
                  (await container.read(
                    brainCrossMetricInsightsProvider.future,
                  )).series,
                  isEmpty,
                );
            }
          }
        });
        expect(tester.takeException(), isNull);
      });
    }
  }
}
