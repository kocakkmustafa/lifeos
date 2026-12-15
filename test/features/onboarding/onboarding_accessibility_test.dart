import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/features/onboarding/domain/onboarding_v2_seeder.dart';
import 'package:lifeos/features/onboarding/onboarding_v2_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _FakeSeeder implements OnboardingV2Seeder {
  int routineCalls = 0;
  OnboardingIntent? seededIntent;
  String? seededName;
  final waterCalls = <int>[];

  @override
  Future<String> seedRoutine({
    required OnboardingIntent intent,
    required String localizedName,
  }) async {
    routineCalls++;
    seededIntent = intent;
    seededName = localizedName;
    return 'accessibility-test-routine';
  }

  @override
  Future<void> logFirstWater({required int cups}) async {
    waterCalls.add(cups);
  }
}

Widget _harness(String language, _FakeSeeder seeder) => ProviderScope(
  overrides: [
    onboardingV2SeederProvider.overrideWithValue(seeder),
    subscriptionProductsProvider.overrideWith(
      (ref) async => const <SubscriptionProduct>[],
    ),
  ],
  child: MaterialApp(
    locale: Locale(language),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const OnboardingV2Screen(),
  ),
);

// Fixed pumps let the PageView finish without waiting for Twin's repeating
// animation. No database, notification service, purchase, or completion path
// is initialized: routine and water writes go only to the fake above.
Future<AppLocalizations> _mount(
  WidgetTester tester,
  String language,
  _FakeSeeder seeder,
) async {
  tester.view.physicalSize = const Size(900, 1900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_harness(language, seeder));
  await tester.pump(const Duration(milliseconds: 50));
  return AppLocalizations.of(tester.element(find.byType(OnboardingV2Screen)))!;
}

Future<void> _pumpTransition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));
  await tester.pump(const Duration(milliseconds: 120));
}

List<SemanticsNode> _accessibleNodes(WidgetTester tester) =>
    tester.semantics.simulatedAccessibilityTraversal().toList();

SemanticsNode _nodeWithLabel(WidgetTester tester, String label) {
  final matches = _accessibleNodes(
    tester,
  ).where((node) => node.getSemanticsData().label == label).toList();
  expect(
    matches,
    hasLength(1),
    reason: 'Expected one accessible node with the exact label: $label',
  );
  return matches.single;
}

SemanticsNode _nodeContaining(WidgetTester tester, String fragment) {
  final matches = _accessibleNodes(
    tester,
  ).where((node) => node.getSemanticsData().label.contains(fragment)).toList();
  expect(
    matches,
    hasLength(1),
    reason: 'Expected one accessible node containing: $fragment',
  );
  return matches.single;
}

SemanticsNode _sliderNode(WidgetTester tester, String label) {
  final sliders = _accessibleNodes(
    tester,
  ).where((node) => node.getSemanticsData().flagsCollection.isSlider).toList();
  expect(sliders, hasLength(1));
  expect(sliders.single.getSemanticsData().label, label);
  return sliders.single;
}

void _expectButton(SemanticsNode node, {bool? selected, bool enabled = true}) {
  final data = node.getSemanticsData();
  expect(data.flagsCollection.isButton, isTrue);
  expect(
    data.flagsCollection.isEnabled,
    enabled ? Tristate.isTrue : Tristate.isFalse,
  );
  expect(data.hasAction(SemanticsAction.tap), enabled);
  if (selected != null) {
    expect(
      data.flagsCollection.isSelected,
      selected ? Tristate.isTrue : Tristate.isFalse,
    );
  }
}

Future<void> _perform(
  WidgetTester tester,
  SemanticsNode node,
  SemanticsAction action,
) async {
  expect(node.getSemanticsData().hasAction(action), isTrue);
  tester.binding.performSemanticsAction(
    SemanticsActionEvent(
      viewId: tester.view.viewId,
      nodeId: node.id,
      type: action,
    ),
  );
  await _pumpTransition(tester);
}

Future<void> _tapLabel(WidgetTester tester, String label) =>
    _perform(tester, _nodeWithLabel(tester, label), SemanticsAction.tap);

String _ackLabel(AppLocalizations labels) =>
    '${labels.onb2Disclaimer} — ${labels.onb2DisclaimerAck}';

// Setup deliberately uses the existing visual acknowledgment/card controls.
// Every case can reach its own regression before the production fix exists,
// instead of all cases failing at the acknowledgment's missing semantics.
Future<void> _start(WidgetTester tester, AppLocalizations labels) async {
  final acknowledgment = find.text(_ackLabel(labels));
  await tester.ensureVisible(acknowledgment);
  await tester.tap(acknowledgment);
  await tester.pump();
  await _tapLabel(tester, labels.onb2Start);
  expect(find.text(labels.onb2IntentTitle).hitTestable(), findsOneWidget);
}

Future<void> _chooseVisually(
  WidgetTester tester,
  OnboardingIntent intent,
) async {
  final card = find.byKey(ValueKey('onb2-intent-${intent.name}'));
  await tester.ensureVisible(card);
  await tester.tap(card);
  await tester.pump();
}

void main() {
  for (final language in ['en', 'tr']) {
    testWidgets('$language acknowledgment exposes one enabled toggle', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        final seeder = _FakeSeeder();
        final labels = await _mount(tester, language, seeder);
        final label = _ackLabel(labels);
        await tester.ensureVisible(find.text(label));
        await tester.pump();

        void expectAcknowledgment(bool checked) {
          final node = _nodeContaining(tester, labels.onb2Disclaimer);
          final data = node.getSemanticsData();
          expect(data.flagsCollection.isEnabled, Tristate.isTrue);
          expect(data.label, label, reason: 'Do not announce the child twice.');
          expect(
            data.flagsCollection.isChecked,
            checked ? CheckedState.isTrue : CheckedState.isFalse,
          );
          _expectButton(node);
          expect(
            tester
                .widget<FilledButton>(
                  find.widgetWithText(FilledButton, labels.onb2Start),
                )
                .onPressed,
            checked ? isNotNull : isNull,
          );
        }

        expectAcknowledgment(false);
        await _perform(
          tester,
          _nodeContaining(tester, labels.onb2Disclaimer),
          SemanticsAction.tap,
        );
        expectAcknowledgment(true);
        await _perform(
          tester,
          _nodeContaining(tester, labels.onb2Disclaimer),
          SemanticsAction.tap,
        );
        expectAcknowledgment(false);
        expect(seeder.routineCalls, 0);
        expect(seeder.waterCalls, isEmpty);
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('$language intent selection and Back skip unused sleep step', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        final seeder = _FakeSeeder();
        final labels = await _mount(tester, language, seeder);
        await _start(tester, labels);
        final intents = [
          (labels.onb2IntentSleep, labels.onb2IntentSleepD),
          (labels.onb2IntentEnergy, labels.onb2IntentEnergyD),
          (labels.onb2IntentMoney, labels.onb2IntentMoneyD),
          (labels.onb2IntentFocus, labels.onb2IntentFocusD),
          (labels.onb2IntentHabit, labels.onb2IntentHabitD),
          (labels.onb2IntentBalance, labels.onb2IntentBalanceD),
        ];
        for (final (title, subtitle) in intents) {
          final node = _nodeContaining(tester, title);
          _expectButton(node, selected: false);
          expect(node.getSemanticsData().label, contains(subtitle));
        }

        await _perform(
          tester,
          _nodeContaining(tester, labels.onb2IntentSleep),
          SemanticsAction.tap,
        );
        _expectButton(
          _nodeContaining(tester, labels.onb2IntentSleep),
          selected: true,
        );
        await _perform(
          tester,
          _nodeContaining(tester, labels.onb2IntentBalance),
          SemanticsAction.tap,
        );
        for (final (title, _) in intents) {
          _expectButton(
            _nodeContaining(tester, title),
            selected: title == labels.onb2IntentBalance,
          );
        }
        await _tapLabel(tester, labels.onb2Continue);
        expect(find.text(labels.onb2TwinForming).hitTestable(), findsOneWidget);
        expect(seeder.routineCalls, 1);
        expect(seeder.seededIntent, OnboardingIntent.balance);
        expect(seeder.seededName, labels.onb2RoutineBalance);
        expect(
          find
              .text(
                language == 'en'
                    ? 'Quick add and manual entries'
                    : 'Hızlı ekleme ve manuel kayıtlar',
              )
              .hitTestable(),
          findsOneWidget,
        );
        expect(find.textContaining('HealthKit').hitTestable(), findsNothing);

        final back = _nodeWithLabel(tester, labels.onboardingBack);
        _expectButton(back);
        await _perform(tester, back, SemanticsAction.tap);
        expect(find.text(labels.onb2IntentTitle).hitTestable(), findsOneWidget);
        expect(find.text(labels.onb2ContextTitle).hitTestable(), findsNothing);
        _expectButton(
          _nodeContaining(tester, labels.onb2IntentBalance),
          selected: true,
        );
        await _tapLabel(tester, labels.onb2Continue);
        expect(find.text(labels.onb2TwinForming).hitTestable(), findsOneWidget);
        expect(seeder.routineCalls, 1);
        expect(seeder.waterCalls, isEmpty);
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    });

    testWidgets(
      '$language sleep pills and slider dispatch accessible choices',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          final seeder = _FakeSeeder();
          final labels = await _mount(tester, language, seeder);
          await _start(tester, labels);
          await _chooseVisually(tester, OnboardingIntent.sleep);
          await _tapLabel(tester, labels.onb2Continue);
          expect(
            find.text(labels.onb2ContextTitle).hitTestable(),
            findsOneWidget,
          );
          final bedtimes = [
            labels.onb2BedBefore22,
            '23:00',
            '00:00',
            labels.onb2BedAfter01,
          ];
          final wakeTimes = [
            '06:00',
            '07:00',
            '08:00',
            labels.onb2WakeVariable,
          ];
          for (final option in [...bedtimes, ...wakeTimes]) {
            _expectButton(_nodeWithLabel(tester, option), selected: false);
          }
          await _tapLabel(tester, '23:00');
          await _tapLabel(tester, '07:00');
          await _tapLabel(tester, '00:00');
          for (final option in bedtimes) {
            _expectButton(
              _nodeWithLabel(tester, option),
              selected: option == '00:00',
            );
          }
          for (final option in wakeTimes) {
            _expectButton(
              _nodeWithLabel(tester, option),
              selected: option == '07:00',
            );
          }

          final spokenUnit = language == 'en' ? 'hours' : 'saat';
          final visibleUnit = language == 'en' ? 'h' : 'sa';
          final sliderNode = _sliderNode(tester, labels.onb2SleepTargetLabel);
          final sliderData = sliderNode.getSemanticsData();
          expect(sliderData.flagsCollection.isEnabled, Tristate.isTrue);
          expect(sliderData.value, '7.5 $spokenUnit');
          expect(sliderData.increasedValue, '8.0 $spokenUnit');
          expect(sliderData.decreasedValue, '7.0 $spokenUnit');
          expect(sliderData.hasAction(SemanticsAction.increase), isTrue);
          expect(sliderData.hasAction(SemanticsAction.decrease), isTrue);
          await _perform(tester, sliderNode, SemanticsAction.increase);
          expect(tester.widget<Slider>(find.byType(Slider)).value, 8.0);
          expect(
            _sliderNode(
              tester,
              labels.onb2SleepTargetLabel,
            ).getSemanticsData().value,
            '8.0 $spokenUnit',
          );
          expect(find.text('8.0 $visibleUnit').hitTestable(), findsOneWidget);
          await _perform(
            tester,
            _sliderNode(tester, labels.onb2SleepTargetLabel),
            SemanticsAction.decrease,
          );
          expect(tester.widget<Slider>(find.byType(Slider)).value, 7.5);
          expect(seeder.routineCalls, 0);
          expect(seeder.waterCalls, isEmpty);
          expect(tester.takeException(), isNull);
        } finally {
          semantics.dispose();
        }
      },
    );

    testWidgets(
      '$language five cup amounts select one and log once on Continue',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          final seeder = _FakeSeeder();
          final labels = await _mount(tester, language, seeder);
          await _start(tester, labels);
          await _chooseVisually(tester, OnboardingIntent.balance);
          await _tapLabel(tester, labels.onb2Continue);
          await _tapLabel(tester, labels.onb2Ready);
          expect(
            find.text(labels.onb2FirstTouchTitle).hitTestable(),
            findsOneWidget,
          );
          final cupLabels = language == 'en'
              ? [
                  'Water, 250 ml',
                  'Water, 500 ml',
                  'Water, 750 ml',
                  'Water, 1,000 ml',
                  'Water, 1,250 ml',
                ]
              : [
                  'Su, 250 ml',
                  'Su, 500 ml',
                  'Su, 750 ml',
                  'Su, 1.000 ml',
                  'Su, 1.250 ml',
                ];
          for (final label in cupLabels) {
            _expectButton(_nodeWithLabel(tester, label), selected: false);
          }
          final initialContinue = _nodeWithLabel(
            tester,
            labels.onb2Continue,
          ).getSemanticsData();
          expect(initialContinue.flagsCollection.isEnabled, Tristate.isFalse);
          expect(initialContinue.hasAction(SemanticsAction.tap), isFalse);
          expect(seeder.waterCalls, isEmpty);
          await _tapLabel(tester, cupLabels[2]);
          for (var i = 0; i < cupLabels.length; i++) {
            _expectButton(
              _nodeWithLabel(tester, cupLabels[i]),
              selected: i == 2,
            );
          }
          expect(seeder.waterCalls, isEmpty);
          await _tapLabel(tester, cupLabels[0]);
          for (var i = 0; i < cupLabels.length; i++) {
            _expectButton(
              _nodeWithLabel(tester, cupLabels[i]),
              selected: i == 0,
            );
          }
          expect(seeder.waterCalls, isEmpty);
          await _tapLabel(tester, cupLabels[4]);
          for (var i = 0; i < cupLabels.length; i++) {
            _expectButton(
              _nodeWithLabel(tester, cupLabels[i]),
              selected: i == 4,
            );
          }
          expect(seeder.waterCalls, isEmpty);
          await _tapLabel(tester, labels.onb2Continue);
          expect(seeder.waterCalls, [5]);
          expect(
            find.text(labels.onb2NotifTitle).hitTestable(),
            findsOneWidget,
          );

          // Returning to this step must preserve the chosen quantity and avoid
          // a second water write. We never activate either notification action.
          await _tapLabel(tester, labels.onboardingBack);
          expect(
            find.text(labels.onb2FirstTouchTitle).hitTestable(),
            findsOneWidget,
          );
          // A saved amount is read-only, including its screen-reader action.
          for (var i = 0; i < cupLabels.length; i++) {
            _expectButton(
              _nodeWithLabel(tester, cupLabels[i]),
              selected: i == 4,
              enabled: false,
            );
          }
          await _tapLabel(tester, labels.onb2Continue);
          expect(seeder.waterCalls, [5]);
          expect(seeder.routineCalls, 1);
          expect(tester.takeException(), isNull);
        } finally {
          semantics.dispose();
        }
      },
    );
  }

  for (final entry in {'ar': 'مل', 'zh': '毫升'}.entries) {
    testWidgets('${entry.key} cup labels use the localized unit, not "ml"', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        final seeder = _FakeSeeder();
        final labels = await _mount(tester, entry.key, seeder);
        await _start(tester, labels);
        await _chooseVisually(tester, OnboardingIntent.balance);
        await _tapLabel(tester, labels.onb2Continue);
        await _tapLabel(tester, labels.onb2Ready);
        final material = MaterialLocalizations.of(
          tester.element(find.byType(OnboardingV2Screen)),
        );
        final comma = entry.key == 'ar' ? '،' : '，';
        final space = entry.key == 'ar' ? ' ' : '';
        final first =
            '${labels.water}$comma$space${material.formatDecimal(250)} ${entry.value}';
        final node = _nodeWithLabel(tester, first);
        expect(node.getSemanticsData().label, isNot(contains(' ml')));
        expect(node.getSemanticsData().label, endsWith(entry.value));
      } finally {
        semantics.dispose();
      }
    });
  }
}
