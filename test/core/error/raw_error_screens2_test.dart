import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/brain/presentation/brain_settings_screen.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/import/domain/import_providers.dart';
import 'package:lifeos/features/import/presentation/import_screen.dart';
import 'package:lifeos/features/templates/data/template_registry.dart';
import 'package:lifeos/features/templates/screens/template_player_screen.dart';
import 'package:lifeos/features/templates/screens/template_preview_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _raw = 'RAW_BOOM_9042_internal_path';

AppLocalizations get _en => lookupAppLocalizations(const Locale('en'));

Widget _app(Widget home, {List<Override> overrides = const []}) =>
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 7000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void _mappedNoRaw() {
  expect(find.textContaining(_raw), findsNothing);
  expect(find.textContaining(_en.appFailureUnknownWhat), findsOneWidget);
}

/// A repository whose every call fails with the unique raw text.
class _FailingRoutines implements RoutineRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw StateError(_raw);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'ImportScreen: picker failure shows mapped text, raw in details',
    (tester) async {
      _tall(tester);
      await tester.pumpWidget(
        _app(
          const ImportScreen(),
          overrides: [
            importFilePickerProvider.overrideWithValue(
              (XTypeGroup _) async => throw StateError(_raw),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(_en.importPickFile));
      await tester.pumpAndSettle();
      // L2-156: its own sentence; "your last change may not have been saved"
      // was not true here.
      expect(find.textContaining(_raw), findsNothing);
      expect(find.text(_en.importPickerFailed), findsOneWidget);
      expect(find.textContaining(_en.appFailureUnknownSafe), findsNothing);
      await tester.tap(find.text(_en.appFailureDetailsLabel));
      await tester.pump();
      expect(find.textContaining(_raw), findsOneWidget);
    },
  );

  testWidgets('BrainSettingsScreen: cell count failure -> mapped text', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        const BrainSettingsScreen(),
        overrides: [
          brainStoreProvider.overrideWithValue(
            BrainStore.memory(repository: InMemoryBrainRepository()),
          ),
          brainStorageModeProvider.overrideWithValue(
            BrainStorageMode.encrypted,
          ),
          brainCellCountProvider.overrideWith(
            (ref) async => throw StateError(_raw),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    _mappedNoRaw();
    await tester.tap(find.text(_en.appFailureDetailsLabel));
    await tester.pump();
    expect(find.textContaining(_raw), findsOneWidget);
  });

  testWidgets('BrainInsightsScreen: insights failure -> mapped text', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        const BrainInsightsScreen(),
        overrides: [
          brainRepositoryProvider.overrideWithValue(InMemoryBrainRepository()),
          brainCrossMetricInsightsProvider.overrideWith(
            (ref) async => throw StateError(_raw),
          ),
        ],
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.textContaining(_raw), findsNothing);
    expect(find.textContaining(_en.appFailureUnknownWhat), findsWidgets);
  });

  testWidgets(
    'TemplatePreviewScreen: save failure -> mapped snack, raw in dialog',
    (tester) async {
      _tall(tester);
      await tester.pumpWidget(
        _app(
          TemplatePreviewScreen(templateId: TemplateRegistry.all.first.id),
          overrides: [
            routineRepositoryProvider.overrideWithValue(_FailingRoutines()),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ElevatedButton).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      _mappedNoRaw();
      await tester.tap(find.text(_en.appFailureDetailsLabel));
      await tester.pumpAndSettle();
      expect(find.textContaining(_raw), findsOneWidget);
    },
  );

  testWidgets(
    'TemplatePlayerScreen: add failure -> mapped snack, raw in dialog',
    (tester) async {
      _tall(tester);
      final template = TemplateRegistry.all.first;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            routineRepositoryProvider.overrideWithValue(_FailingRoutines()),
          ],
          child: MaterialApp.router(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, _) =>
                      TemplatePlayerScreen(templateId: template.id),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (var i = 0; i < template.items.length; i++) {
        await tester.tap(find.byType(ElevatedButton).last);
        await tester.pump(const Duration(milliseconds: 400));
      }
      await tester.pump(const Duration(milliseconds: 400));
      _mappedNoRaw();
      await tester.tap(find.text(_en.appFailureDetailsLabel));
      await tester.pumpAndSettle();
      expect(find.textContaining(_raw), findsOneWidget);
    },
  );

  test(
    'health dashboard state gets mapper text, never the raw error',
    () async {
      final container = ProviderContainer(
        overrides: [
          uhiV2Provider.overrideWith((ref) async => throw StateError(_raw)),
        ],
      );
      addTearDown(container.dispose);
      container.read(healthDashboardProvider);
      await container.read(uhiV2Provider.future).then((_) {}, onError: (_) {});
      await Future<void>.delayed(Duration.zero);
      final message = container.read(healthDashboardProvider).errorMessage;
      expect(message, isNotNull);
      expect(message, isNotEmpty);
      expect(message, isNot(contains(_raw)));
    },
  );
}
