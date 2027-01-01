// The person's own food target: they set it on the nutrition screen, it is
// kept for the active owner only, and the food figures are measured against
// it. Nobody set one: none is shown. Invented values only.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/nutrition_targets_store.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/screens/diet_detail_screen.dart';
import 'package:lifeos/features/today/domain/providers/journal_food_provider.dart';
import 'package:lifeos/features/today/domain/providers/plan_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  late Directory dir;
  final key = List<int>.generate(32, (i) => (i * 5 + 1) % 256);

  var withKey = true;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_food_target_');
    if (withKey) {
      EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
      await HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));
    } else {
      await HiveService.initForTesting(dir.path);
    }
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  test('a stored value out of range reads as not set', () {
    expect(
      NutritionTargets.fromStored({
        'kcal': 2100,
        'protein': 0,
        'carbs': -4,
        'fat': 'x',
      }),
      const NutritionTargets(kcal: 2100),
    );
    expect(NutritionTargets.fromStored('x').isEmpty, isTrue);
    expect(NutritionTargets.fromStored({'kcal': 999999}).isEmpty, isTrue);
  });

  test('kept over a restart, for the owner who set it only, and gone when '
      'cleared', () async {
    const mine = NutritionTargets(kcal: 2100, proteinG: 120);
    ScopeService.setCurrentUserId('acct-a');
    expect(NutritionTargetsStore.read().isEmpty, isTrue);
    await NutritionTargetsStore.write(mine);
    expect(NutritionTargetsStore.read(), mine);
    ScopeService.setCurrentUserId('acct-b');
    expect(NutritionTargetsStore.read().isEmpty, isTrue);
    await NutritionTargetsStore.write(const NutritionTargets(kcal: 1900));
    ScopeService.setCurrentUserId('acct-a');
    await Hive.box<dynamic>(PersonalMetaBox.boxName).close();
    await PersonalMetaBox.ensureOpen();
    expect(NutritionTargetsStore.read(), mine);
    await NutritionTargetsStore.write(const NutritionTargets());
    expect(NutritionTargetsStore.read().isEmpty, isTrue);
  });

  test('the plan of the day carries the own target and no other', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(dietPlanProvider).targetKcal, 0);
    c.read(nutritionTargetsProvider.notifier).state = const NutritionTargets(
      kcal: 1800,
    );
    expect(c.read(dietPlanProvider).targetKcal, 1800);
    expect(c.read(dietPlanProvider).targetProtein, 0);
    expect(c.read(calorieTargetProvider), 1800);
    expect(c.read(proteinTargetProvider), isNull);
  });

  Future<void> show(WidgetTester t, {double scale = 1}) async {
    t.view.physicalSize = const Size(390, 1800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          nutritionRecordsProvider.overrideWith(
            (ref) async => [
              NutritionRecord(
                date: DateTime(2026, 12, 31),
                mealType: MealType.lunch,
                calories: 500,
                proteinG: 30,
                carbsG: 60,
                fatG: 10,
              ),
            ],
          ),
          journalFoodProvider.overrideWith((ref) async => const []),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const DietDetailScreen(),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Finder field(String name) => find.byKey(Key('nutrition_target_$name'));
  final row = find.byKey(const Key('nutrition_target_row'));
  final save = find.byKey(const Key('nutrition_target_save'));

  /// Opened outside the test clock: the box write behind it is a real one.
  Future<void> open(WidgetTester t) async {
    await t.runAsync(() => t.tap(row));
    await t.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester t) async {
    await t.runAsync(() async {
      await t.tap(save);
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await t.pumpAndSettle();
  }

  testWidgets('set, seen against the food of the day, cleared again', (
    t,
  ) async {
    await show(t);
    expect(
      find.descendant(of: row, matching: find.text('No target')),
      findsOneWidget,
    );
    expect(find.textContaining('Target 2,000 kcal'), findsNothing);
    await open(t);
    await t.enterText(field('kcal'), '2000');
    await t.enterText(field('protein'), '120');
    await tapSave(t);
    expect(find.textContaining('Target 2000 kcal'), findsOneWidget);
    expect(find.text('30/120 g'), findsOneWidget);
    expect(find.text('60 g'), findsOneWidget, reason: 'no carbs target');
    expect(
      NutritionTargetsStore.read(),
      const NutritionTargets(kcal: 2000, proteinG: 120),
    );
    await open(t);
    expect(find.widgetWithText(TextField, '2000'), findsOneWidget);
    await t.enterText(field('kcal'), '');
    await t.enterText(field('protein'), '');
    await tapSave(t);
    expect(find.text('No target'), findsOneWidget);
    expect(NutritionTargetsStore.read().isEmpty, isTrue);
  });

  testWidgets('a number that is none is told and nothing is saved; cancel '
      'changes nothing', (t) async {
    await show(t, scale: 2);
    await open(t);
    await t.enterText(field('kcal'), '0');
    await tapSave(t);
    expect(find.text('Invalid target value'), findsOneWidget);
    expect(save, findsOneWidget, reason: 'the dialog stays');
    await t.enterText(field('kcal'), '1500');
    await t.pump();
    expect(find.text('Invalid target value'), findsNothing);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(find.text('No target'), findsOneWidget);
    expect(NutritionTargetsStore.read().isEmpty, isTrue);
  });

  group('without the data key', () {
    setUpAll(() => withKey = false);
    tearDownAll(() => withKey = true);

    testWidgets('a write that fails says so and shows the old target', (
      t,
    ) async {
      await show(t);
      await open(t);
      await t.enterText(field('kcal'), '1500');
      await tapSave(t);
      expect(find.textContaining('nothing changed'), findsOneWidget);
      expect(find.text('No target'), findsOneWidget);
    });
  });
}
