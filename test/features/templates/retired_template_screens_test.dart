import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/domain/models/cross_module/routine_log.dart';
import 'package:lifeos/features/routines/routine_detail_screen.dart';
import 'package:lifeos/features/templates/data/template_registry.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';
import 'package:lifeos/features/templates/screens/template_library_screen.dart';
import 'package:lifeos/features/templates/screens/template_player_screen.dart';
import 'package:lifeos/features/templates/screens/template_preview_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

class _ReadOnlyRoutines implements RoutineRepository {
  _ReadOnlyRoutines(this.routine);
  final Routine routine;

  @override
  Future<Routine?> byId(String id) async => routine;

  @override
  Future<List<RoutineLog>> logsForRoutine(
    String routineId, {
    int days = 365,
  }) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected write: ${invocation.memberName}');
}

class _FailingRoutines implements RoutineRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw StateError('no write');
}

Widget _app(
  Widget home, {
  RoutineRepository? routines,
  Brightness brightness = Brightness.light,
}) => ProviderScope(
  overrides: [
    if (routines != null) routineRepositoryProvider.overrideWithValue(routines),
  ],
  child: MaterialApp(
    theme: ThemeData(brightness: brightness),
    locale: const Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 7000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  final tr = lookupAppLocalizations(const Locale('tr'));

  testWidgets('the old routine still opens under its own name', (tester) async {
    _tall(tester);
    final now = DateTime.now();
    final routine = Routine(
      id: 'old-ginger',
      moduleType: 'health',
      name: 'Dismenore için Zencefil',
      frequency: 'Adetin ilk 3-4 günü',
      frequencyType: 'daily',
      specificDays: '[]',
      critical: false,
      streakType: 'flexible',
      metadataJson: jsonEncode({
        'templateSource': {'templateId': 'period_ginger', 'dose': '750-2000mg'},
      }),
      createdAt: now,
      updatedAt: now,
    );
    await tester.pumpWidget(
      _app(
        const RoutineDetailScreen(routineId: 'old-ginger'),
        routines: _ReadOnlyRoutines(routine),
      ),
    );
    await tester.pumpAndSettle();
    // The hero card writes its label in Turkish upper case.
    expect(find.text('DİSMENORE İÇİN ZENCEFİL'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a retired template opens read-only', (tester) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(const TemplatePreviewScreen(templateId: 'period_ginger')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kaldırılan Şablon'), findsOneWidget);
    expect(find.text(tr.templatesUseCta), findsNothing);
    expect(find.text(tr.templatesCustomizeFirst), findsNothing);
    expect(find.text(tr.templatesStartStepByStep), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      _app(const TemplatePlayerScreen(templateId: 'period_ginger')),
    );
    await tester.pumpAndSettle();
    expect(find.text(tr.templatesNoSteps), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a kept template shows the neutral text and can be used', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(const TemplatePreviewScreen(templateId: 'magnesium')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Magnezyum Takibi'), findsOneWidget);
    expect(find.text('Yalnızca zaten kullanıyorsan'), findsOneWidget);
    expect(find.text('Doktoruna ya da eczacına danış'), findsOneWidget);
    expect(find.text(tr.templatesUseCta), findsOneWidget);

    await tester.pumpWidget(
      _app(const TemplatePlayerScreen(templateId: 'magnesium')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Yalnızca zaten kullanıyorsan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark mode: only kept templates have a level and buttons', (
    tester,
  ) async {
    _tall(tester);
    for (final level in TemplateDifficulty.values) {
      final template = TemplateRegistry.all.firstWhere(
        (t) => t.difficulty == level,
      );
      await tester.pumpWidget(
        _app(
          TemplatePreviewScreen(templateId: template.id),
          brightness: Brightness.dark,
        ),
      );
      await tester.pumpAndSettle();
      final palette = LifePalette.of(
        tester.element(find.byType(TemplatePreviewScreen)),
      );
      expect(palette.isDark, isTrue);
      final icon = tester.widget<Icon>(find.byIcon(Icons.flag));
      expect(icon.color, switch (level) {
        TemplateDifficulty.beginner => palette.success,
        TemplateDifficulty.intermediate => palette.warning,
        TemplateDifficulty.advanced => palette.accent,
        TemplateDifficulty.expert => palette.danger,
      }, reason: template.id);
      expect(find.text(tr.templatesUseCta), findsOneWidget);
    }

    await tester.tap(find.text(tr.templatesCustomizeFirst));
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);

    await tester.pumpWidget(
      _app(
        const TemplatePreviewScreen(templateId: 'pms_aerobic'),
        brightness: Brightness.dark,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.flag), findsNothing);
    expect(find.text(tr.templatesUseCta), findsNothing);
    expect(find.text(tr.templatesCustomizeFirst), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping "use" reports a save that failed', (tester) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        const TemplatePreviewScreen(templateId: 'magnesium'),
        routines: _FailingRoutines(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(tr.templatesUseCta));
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      find.text(tr.templatesAddedToList('Magnezyum Takibi')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the library lists the kept supplements only', (tester) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        const TemplateLibraryScreen(initialDomain: TemplateDomain.supplement),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Magnezyum Takibi'), findsOneWidget);
    expect(find.text('Kaldırılan Şablon'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
