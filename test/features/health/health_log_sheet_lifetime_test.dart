import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/data/repositories/health_repository_v2.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/widgets/health_log_sheets.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

// UI lifecycle test double, not a persistence/Health Connect acceptance claim.
class _Repository extends Fake implements HealthRepositoryV2 {
  final writes = <Object>[];
  bool fail = false;

  Future<void> _save(Object record) async {
    if (fail) throw StateError('controlled write failure');
    writes.add(record);
  }

  @override
  Future<void> saveBiometric(BiometricReading reading) => _save(reading);
  @override
  Future<void> saveWorkout(WorkoutRecord record) => _save(record);
  @override
  Future<void> saveCardioSession(CardioRecord record) => _save(record);
  @override
  Future<void> saveNutritionRecord(NutritionRecord record) => _save(record);
}

typedef _OpenSheet = Future<void> Function(BuildContext, WidgetRef);

const _sheets = <String, (_OpenSheet, List<String>)>{
  'vital': (showVitalLogSheet, ['72']),
  'workout': (showWorkoutLogSheet, ['QA workout', '25', '120']),
  'cardio': (showCardioLogSheet, ['QA walk', '30', '2.5', '110']),
  'meal': (showMealLogSheet, ['QA meal', '400', '20', '40', '12']),
};

class _Fixture {
  final repository = _Repository();
  final navigation = GlobalKey<NavigatorState>();
  bool returned = false;

  Future<void> mount(
    WidgetTester tester,
    _OpenSheet open,
    String language, {
    double scale = 1,
  }) async {
    tester.view.physicalSize = const Size(400, 820);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [healthRepoV2Provider.overrideWithValue(repository)],
        child: MaterialApp(
          navigatorKey: navigation,
          theme: buildAppTheme(),
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () async {
                  await open(context, ref);
                  returned = true;
                },
                child: const Text('Open test form'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open test form'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  Future<List<TextEditingController>> fill(
    WidgetTester tester,
    List<String> values,
  ) async {
    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(values.length));
    final controllers = <TextEditingController>[];
    for (var index = 0; index < values.length; index++) {
      final field = fields.at(index);
      await tester.ensureVisible(field);
      await tester.enterText(field, values[index]);
      controllers.add(tester.widget<TextField>(field).controller!);
    }
    // A real native IME changes viewInsets while the popped route is still
    // closing. Keep the text field focused and reproduce that window.
    tester.view.viewInsets = const FakeViewPadding(bottom: 250);
    await tester.pumpAndSettle();
    return controllers;
  }

  Future<void> save(WidgetTester tester, String language) async {
    final button = find.text(language == 'tr' ? 'Kaydet' : 'Save');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pump();
  }
}

void _expectAlive(List<TextEditingController> controllers) {
  void listener() {}
  for (final controller in controllers) {
    expect(() => controller.addListener(listener), returnsNormally);
    controller.removeListener(listener);
  }
}

void _expectDisposed(List<TextEditingController> controllers) {
  for (final controller in controllers) {
    expect(() => controller.addListener(() {}), throwsFlutterError);
  }
}

void main() {
  for (final language in ['en', 'tr']) {
    for (final entry in _sheets.entries) {
      for (final save in [true, false]) {
        testWidgets(
          '${entry.key} $language ${save ? 'save' : 'dismiss'} keeps controllers until route unmount',
          (tester) async {
            final fixture = _Fixture();
            await fixture.mount(tester, entry.value.$1, language);
            final controllers = await fixture.fill(tester, entry.value.$2);
            if (save) {
              await fixture.save(tester, language);
            } else {
              fixture.navigation.currentState!.pop();
              await tester.pump();
            }
            expect(fixture.returned, isTrue);
            expect(fixture.repository.writes, hasLength(save ? 1 : 0));
            // The popped Future has completed, but the closing text fields
            // still exist and may rebuild for the IME inset animation.
            expect(find.byType(TextField), findsWidgets);
            _expectAlive(controllers);
            tester.view.viewInsets = const FakeViewPadding(bottom: 100);
            await tester.pump(const Duration(milliseconds: 40));
            expect(tester.takeException(), isNull);
            tester.view.viewInsets = const FakeViewPadding();
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            expect(find.byType(TextField), findsNothing);
            _expectDisposed(controllers);
            await tester.pumpWidget(const SizedBox.shrink());
          },
        );
      }
    }

    testWidgets(
      'vital $language failed write retains input and retries at 2x text',
      (tester) async {
        final fixture = _Fixture();
        await fixture.mount(tester, showVitalLogSheet, language, scale: 2);
        final controllers = await fixture.fill(tester, ['72']);
        fixture.repository.fail = true;
        await fixture.save(tester, language);
        await tester.pumpAndSettle();
        expect(fixture.returned, isFalse);
        expect(fixture.repository.writes, isEmpty);
        expect(controllers.single.text, '72');
        _expectAlive(controllers);
        expect(tester.takeException(), isNull);
        fixture.repository.fail = false;
        await fixture.save(tester, language);
        tester.view.viewInsets = const FakeViewPadding();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(fixture.returned, isTrue);
        final saved = fixture.repository.writes.single as BiometricReading;
        expect(saved.metricKey, 'resting_hr');
        expect(saved.value, 72);
        expect(saved.unit, 'bpm');
        _expectDisposed(controllers);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
