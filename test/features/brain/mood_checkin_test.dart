import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/brain/presentation/mood_checkin.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

Widget _harness(Override override) => ProviderScope(
  overrides: [override],
  child: const MaterialApp(
    locale: Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: MoodCheckInCard(),
      ),
    ),
  ),
);

void main() {
  testWidgets(
    'anxiety-only data leaves check-in form open and is preserved on save',
    (tester) async {
      final repo = InMemoryBrainRepository();
      final controller = MoodBrainController(
        BrainService(
          repo: repo,
          index: InMemorySemanticIndex(),
          ai: const LocalAiServiceStub(),
        ),
      );
      final now = DateTime.now();
      final anxiety = Cell(
        id: 'standalone-anxiety',
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: 'anxiety',
        label: 'synthetic anxiety',
        occurredAt: now,
        recordedAt: now,
        provenance: Provenance.userStated,
        data: const {'value': 7},
      );
      await repo.upsertCell(anxiety);
      final entry = (await controller.entryFor(now))!;
      expect(entry.mood, 0);
      expect(entry.energy, 0);
      expect(entry.anxiety, 7);
      await tester.pumpWidget(
        _harness(moodBrainControllerProvider.overrideWithValue(controller)),
      );
      await tester.pumpAndSettle();
      expect(find.text('BUGÜN NASILSIN?'), findsOneWidget);
      expect(find.byType(MetricRow), findsNothing);
      final save = find.widgetWithText(LifeButton, 'Kaydet');
      expect(tester.widget<LifeButton>(save).onPressed, isNull);

      // Neither dimension starts selected; the user supplies both explicitly.
      await tester.tap(find.text('4').first);
      await tester.pumpAndSettle();
      expect(tester.widget<LifeButton>(save).onPressed, isNull);
      await tester.tap(find.text('3').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      final recorded = (await controller.entryFor(now))!;
      expect(recorded.mood, 4);
      expect(recorded.energy, 3);
      expect(recorded.anxiety, 7);
      final kept = (await repo.cellById(anxiety.id))!;
      expect(kept.data, anxiety.data);
      expect(kept.occurredAt, anxiety.occurredAt);
      expect(kept.recordedAt, anxiety.recordedAt);
      expect(find.text('BUGÜN'), findsOneWidget);
      expect(find.byType(MetricRow), findsNWidgets(2));
    },
  );

  testWidgets('bugün girilmemiş → giriş formu (ruh hali + enerji + Kaydet)', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(moodTodayProvider.overrideWith((ref) async => null)),
    );
    await tester.pump();

    expect(find.text('BUGÜN NASILSIN?'), findsOneWidget);
    expect(find.text('Ruh hali'), findsOneWidget);
    expect(find.text('Enerji'), findsOneWidget);
    expect(find.widgetWithText(LifeButton, 'Kaydet'), findsOneWidget);
  });

  testWidgets('bugün girilmiş → özet (BUGÜN + okunur etiket + düzenle)', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        moodTodayProvider.overrideWith(
          (ref) async => MoodEntry(
            mood: 4,
            energy: 3,
            factors: const ['uyku'],
            date: DateTime(2026, 6, 1),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('BUGÜN'), findsOneWidget);
    expect(find.text('Ruh halin'), findsOneWidget);
    expect(find.text('Enerji'), findsOneWidget);
    expect(find.textContaining('iyi'), findsWidgets); // mood 4 → "iyi"
    expect(find.text('düzenle'), findsOneWidget);
  });
}
