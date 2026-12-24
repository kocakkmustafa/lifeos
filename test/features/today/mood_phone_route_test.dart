import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/today/presentation/screens/mood_tracker_screen.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

// Whole production route/theme/controller/session/SQLite. Only the storage
// owner and MediaQuery text scaler are fixture inputs. Default no-model path;
// no provider/controller/history answer is overridden. Flutter's normal error
// handler is retained: no takeException, onError replacement, clipping wrapper
// or scale reduction. Keyboard insets are a widget simulation, not native input.
const _profiles = [
  (width: 375.0, height: 812.0, scale: 1.0, inset: 0.0),
  (width: 375.0, height: 812.0, scale: 2.0, inset: 0.0),
  (width: 390.0, height: 844.0, scale: 1.0, inset: 0.0),
  (width: 390.0, height: 844.0, scale: 2.0, inset: 0.0),
  (width: 375.0, height: 812.0, scale: 2.0, inset: 300.0),
];

String _dayKey(DateTime day) =>
    '${day.year}-${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

String _dateLabel(DateTime day) =>
    '${day.day.toString().padLeft(2, '0')}.'
    '${day.month.toString().padLeft(2, '0')}.${day.year}';

final _save = find.byKey(const ValueKey('mood-form-save'));
final _journal = find.byKey(const ValueKey('mood-form-journal'));
final _gratitude = find.byKey(const ValueKey('mood-form-gratitude'));
final _trend = find.byKey(const ValueKey('mood-week-trend'));
final _list = find.byType(ListView);

bool _canSave(WidgetTester tester) =>
    _save.evaluate().isNotEmpty &&
    tester.widget<ElevatedButton>(_save).onPressed != null;

String _fieldText(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).controller!.text;

Finder _historyText(String value) =>
    find.byWidgetPredicate((widget) => widget is Text && widget.data == value);

class _PhoneFixture {
  _PhoneFixture(this.db, this.repo, this.store, this.container, this.today);

  final BrainDatabase db;
  final DriftBrainRepository repo;
  final BrainStore store;
  final ProviderContainer container;
  final DateTime today;
  int scrollGestures = 0;

  DateTime get yesterday => DateTime(today.year, today.month, today.day - 1);

  static Future<_PhoneFixture> open() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final db = BrainDatabase(NativeDatabase.memory());
    final repo = DriftBrainRepository(db);
    final store = BrainStore(
      repository: repo,
      index: DriftSemanticIndex(db),
      erase: db.eraseAll,
    );
    final container = ProviderContainer(
      overrides: [
        // The fixture owns disposal after unmount; the real store/session and
        // repository remain production implementations throughout the journey.
        brainStoreProvider.overrideWithValue(store),
      ],
    );
    final fixture = _PhoneFixture(db, repo, store, container, today);
    try {
      final controller = container.read(moodBrainControllerProvider);
      await controller
          .submit(
            MoodEntry(
              mood: 2,
              energy: 2,
              date: fixture.yesterday,
              note: 'synthetic previous phone journal',
              gratitude: 'synthetic previous phone gratitude',
            ),
          )
          .timeout(const Duration(seconds: 8));
      await controller
          .submit(
            MoodEntry(
              mood: 4,
              energy: 3,
              date: today,
              note: 'synthetic original phone journal',
              gratitude: 'synthetic original phone gratitude',
            ),
          )
          .timeout(const Duration(seconds: 8));
      return fixture;
    } catch (_) {
      container.dispose();
      try {
        await store.close().timeout(const Duration(seconds: 8));
      } finally {
        await db.close().timeout(const Duration(seconds: 8));
      }
      rethrow;
    }
  }

  Widget widget(double scale) => UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: const Locale('en'),
      theme: buildAppTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: const MoodTrackerScreen(),
    ),
  );

  Future<Cell?> mood() => repo.cellById('mood:${_dayKey(today)}');
  Future<Cell?> energy() => repo.cellById('energy:${_dayKey(today)}');
}

Future<void> _until(
  WidgetTester tester,
  bool Function() condition, {
  required String reason,
}) async {
  for (var i = 0; i < 600; i++) {
    if (condition()) return;
    await tester.runAsync(() => Future<void>(() {}));
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(condition(), isTrue, reason: reason);
}

ScrollableState _scrollable(WidgetTester tester) {
  // The ListView owns one sliver Viewport. TextFields create nested Scrollables
  // after focus; their internal single-child viewports must not select the route.
  final viewport = find.descendant(of: _list, matching: find.byType(Viewport));
  expect(viewport, findsOneWidget);
  final widget = tester.widget<Viewport>(viewport);
  expect(widget.axisDirection, AxisDirection.down);
  final state = Scrollable.of(tester.element(viewport), axis: Axis.vertical);
  expect(identical(state.position, widget.offset), isTrue);
  return state;
}

// Real drag gestures, never jumpTo/prewarming/provider reads. Each seek starts
// at the top so lazily built targets above the current position are reachable.
// Real route drags start in the ListView's existing 20px gutter, outside
// focused TextFields. Let ballistic/focus scrolling end before testing controls.
Future<void> _settleRoute(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    final position = _scrollable(tester).position;
    if (!position.isScrollingNotifier.value && !position.shouldIgnorePointer) {
      break;
    }
  }
  final position = _scrollable(tester).position;
  expect(
    position.isScrollingNotifier.value,
    isFalse,
    reason: 'Actual route scrolling must finish within two seconds',
  );
  expect(
    position.shouldIgnorePointer,
    isFalse,
    reason:
        'Actual route must accept pointer input before controls are checked',
  );
}

Future<void> _dragRoute(
  WidgetTester tester,
  _PhoneFixture fixture,
  Offset delta,
) async {
  final viewport = tester.getRect(_list);
  final start = Offset(viewport.left + 10, viewport.center.dy);
  expect(viewport.contains(start), isTrue);
  await tester.dragFrom(start, delta);
  fixture.scrollGestures++;
  await tester.pump(const Duration(milliseconds: 100));
  await _settleRoute(tester);
}

Future<void> _reveal(
  WidgetTester tester,
  _PhoneFixture fixture,
  Finder target, {
  bool interactive = false,
}) async {
  await _settleRoute(tester);
  expect(_list, findsOneWidget);
  for (var i = 0; i < 40 && _scrollable(tester).position.pixels > 0.5; i++) {
    await _dragRoute(tester, fixture, const Offset(0, 350));
  }
  expect(_scrollable(tester).position.pixels, lessThanOrEqualTo(0.5));
  for (var i = 0; i < 60; i++) {
    var dragY = -180.0;
    if (target.evaluate().isNotEmpty) {
      final rect = tester.getRect(target);
      final viewport = tester.getRect(_list);
      expect(
        rect.height,
        lessThanOrEqualTo(viewport.height + 1),
        reason: 'A control/content block must fit in the real phone viewport',
      );
      if (rect.top >= viewport.top - 0.5 &&
          rect.bottom <= viewport.bottom + 0.5 &&
          (!interactive || target.hitTestable().evaluate().isNotEmpty)) {
        expect(target, findsOneWidget);
        expect(rect.left, greaterThanOrEqualTo(viewport.left - 0.5));
        expect(rect.right, lessThanOrEqualTo(viewport.right + 0.5));
        if (interactive) {
          expect(
            target.hitTestable(),
            findsOneWidget,
            reason: 'Ordinary scrolling must expose the actual control/content',
          );
        }
        return;
      }
      if (interactive &&
          rect.top >= viewport.top - 0.5 &&
          rect.bottom <= viewport.bottom + 0.5 &&
          target.hitTestable().evaluate().isEmpty) {
        final notifications = find.byType(SnackBar);
        final notificationRect = notifications.evaluate().length == 1
            ? tester.getRect(notifications)
            : null;
        debugPrintSynchronously(
          'LIFEOS_PHONE_OCCLUSION=${jsonEncode({
            'target': target.describeMatch(Plurality.many),
            'width': tester.view.physicalSize.width,
            'scale': MediaQuery.textScalerOf(tester.element(target)).scale(14) / 14,
            'inset': tester.view.viewInsets.bottom,
            'gestures': fixture.scrollGestures,
            'target_rect': [rect.left, rect.top, rect.right, rect.bottom],
            'viewport_rect': [viewport.left, viewport.top, viewport.right, viewport.bottom],
            'snackbar_count': notifications.evaluate().length,
            'snackbar_rect': notificationRect == null ? null : [notificationRect.left, notificationRect.top, notificationRect.right, notificationRect.bottom],
            'snackbar_contains_control_center': notificationRect?.contains(rect.center),
            'save_enabled': _canSave(tester),
            'route_scrolling': _scrollable(tester).position.isScrollingNotifier.value,
            'route_ignores_pointer': _scrollable(tester).position.shouldIgnorePointer,
            'hit_path_types': tester.hitTestOnBinding(rect.center).path.map((entry) => entry.target.runtimeType.toString()).toList(),
          })}',
        );
      }
      final adjustment = viewport.center.dy - rect.center.dy;
      dragY = adjustment.sign * (adjustment.abs() + 24).clamp(48, 180);
    }
    await _dragRoute(tester, fixture, Offset(0, dragY));
  }
  fail('Actual phone route target was not fully reachable: $target');
}

void _environment(
  WidgetTester tester,
  Finder target,
  ({double width, double height, double scale, double inset}) profile,
) {
  final context = tester.element(target);
  expect(MediaQuery.sizeOf(context), Size(profile.width, profile.height));
  expect(MediaQuery.textScalerOf(context).scale(14), 14 * profile.scale);
  final routeContext = tester.element(find.byType(MoodTrackerScreen));
  expect(MediaQuery.viewInsetsOf(routeContext).bottom, profile.inset);
  expect(tester.view.viewInsets.bottom, profile.inset);
  // Scaffold consumes the inset while actually reducing its body viewport.
  // Assert the original route/view input as well as that real resized boundary.
  expect(MediaQuery.viewInsetsOf(context).bottom, 0);
  final listRect = tester.getRect(_list);
  expect(listRect.bottom, lessThanOrEqualTo(profile.height - profile.inset));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final profile in _profiles) {
    final name =
        'whole MoodTracker phone ${profile.width.toInt()}x'
        '${profile.height.toInt()} scale${profile.scale.toInt()} '
        'inset${profile.inset.toInt()}';
    testWidgets(name, (tester) async {
      _PhoneFixture? active;
      void mark(String step, String state) {
        // The stage line is the output the run reads to see how far a case got.
        // ignore: avoid_print
        print(
          'LIFEOS_PHONE_STAGE=${jsonEncode({'case': name, 'step': step, 'state': state, 'binding_active': tester.binding.inTest, 'scroll_gestures': active?.scrollGestures})}',
        );
      }

      ScopeService.setCurrentUserId('synthetic-phone-owner');
      tester.view.physicalSize = Size(profile.width, profile.height);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = FakeViewPadding(bottom: profile.inset);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      try {
        active = await tester.runAsync(_PhoneFixture.open);
        final fixture = active!;
        await tester.pumpWidget(fixture.widget(profile.scale));
        await _until(
          tester,
          () => _trend.evaluate().isNotEmpty,
          reason: 'Production route binds real SQLite history',
        );
        mark('route-mount', 'DONE');
        await _reveal(tester, fixture, _trend);
        _environment(tester, _trend, profile);
        final chartRect = tester.getRect(_trend);
        for (var i = 0; i < 7; i++) {
          final bar = find.byKey(ValueKey('mood-trend-bar-$i'));
          final label = find.byKey(ValueKey('mood-trend-label-$i'));
          expect(bar, findsOneWidget);
          expect(label, findsOneWidget);
          expect(
            tester.getSize(bar).height,
            closeTo(i == 5 ? 22.4 : (i == 6 ? 44.8 : 8), 1e-6),
          );
          for (final child in [bar, label]) {
            final rect = tester.getRect(child);
            expect(rect.left, greaterThanOrEqualTo(chartRect.left - 0.1));
            expect(rect.right, lessThanOrEqualTo(chartRect.right + 0.1));
            expect(rect.bottom, lessThanOrEqualTo(chartRect.bottom + 0.1));
          }
        }
        await _reveal(tester, fixture, _historyText(_dateLabel(fixture.today)));
        await _reveal(
          tester,
          fixture,
          _historyText(_dateLabel(fixture.yesterday)),
        );
        await _reveal(
          tester,
          fixture,
          _historyText('synthetic previous phone journal'),
        );
        mark('initial-history-dates-bars', 'DONE');

        final mood = find.byKey(const ValueKey('mood-form-mood-5'));
        await _reveal(tester, fixture, mood, interactive: true);
        _environment(tester, mood, profile);
        await tester.tap(mood);
        await tester.pump(const Duration(milliseconds: 250));
        final l10n = AppLocalizations.of(tester.element(mood))!;
        await _reveal(tester, fixture, find.text(l10n.todayMoodEnergyLevel));
        final energySection = find.ancestor(
          of: find.text(l10n.todayMoodEnergyLevel),
          matching: find.byType(GlassSection),
        );
        final energy = find.descendant(
          of: energySection,
          matching: find.byType(Slider),
        );
        await _reveal(tester, fixture, energy, interactive: true);
        await tester.drag(energy, Offset(tester.getSize(energy).width / 2, 0));
        await tester.pump(const Duration(milliseconds: 250));
        expect(tester.widget<Slider>(energy).value, 10);
        await _reveal(tester, fixture, find.text(l10n.todayMoodAnxietyLevel));
        // Reachability only. D02 anxiety is untouched and is not a save claim.
        mark('mood-energy-anxiety-controls', 'DONE');

        await _reveal(tester, fixture, _gratitude, interactive: true);
        _environment(tester, _gratitude, profile);
        expect(
          _fieldText(tester, _gratitude),
          'synthetic original phone gratitude',
        );
        await tester.tap(_gratitude);
        await tester.enterText(_gratitude, 'synthetic first phone gratitude');
        await tester.pump();
        await _reveal(tester, fixture, _journal, interactive: true);
        _environment(tester, _journal, profile);
        expect(
          _fieldText(tester, _journal),
          'synthetic original phone journal',
        );
        await tester.tap(_journal);
        await tester.enterText(_journal, 'synthetic first phone journal');
        await tester.pump();
        expect(_fieldText(tester, _journal), 'synthetic first phone journal');
        if (profile.inset > 0) {
          expect(
            tester.widget<TextField>(_journal).focusNode?.hasFocus ??
                tester.testTextInput.isVisible,
            isTrue,
          );
          _environment(tester, _journal, profile);
        }
        mark('focused-fields-and-drafts', 'DONE');
        await _reveal(tester, fixture, _save, interactive: true);
        _environment(tester, _save, profile);
        expect(_canSave(tester), isTrue);
        await tester.tap(_save);
        await _until(
          tester,
          () => find
              .descendant(of: _save, matching: find.text(l10n.todaySaved))
              .evaluate()
              .isNotEmpty,
          reason: 'Actual first phone save finishes',
        );
        expect(_canSave(tester), isFalse);
        final first = (await tester.runAsync(fixture.mood))!;
        final firstEnergy = (await tester.runAsync(fixture.energy))!;
        expect(first.data['value'], 5);
        expect(firstEnergy.data['value'], 5);
        expect(first.data['note'], 'synthetic first phone journal');
        expect(first.data['gratitude'], 'synthetic first phone gratitude');
        expect(first.occurredAt.toLocal(), fixture.today);
        mark('first-actual-save', 'DONE');

        await _reveal(tester, fixture, _journal, interactive: true);
        expect(_fieldText(tester, _journal), 'synthetic first phone journal');
        await tester.tap(_journal);
        await tester.enterText(_journal, 'synthetic corrected phone journal');
        await tester.pump();
        await _reveal(tester, fixture, _save, interactive: true);
        expect(_canSave(tester), isTrue);
        await tester.tap(_save);
        await _until(
          tester,
          () => find
              .descendant(of: _save, matching: find.text(l10n.todaySaved))
              .evaluate()
              .isNotEmpty,
          reason: 'Actual corrected phone save finishes',
        );
        final corrected = (await tester.runAsync(fixture.mood))!;
        expect(corrected.data['value'], 5);
        expect(corrected.data['note'], 'synthetic corrected phone journal');
        expect(corrected.data['gratitude'], 'synthetic first phone gratitude');
        expect((await tester.runAsync(fixture.energy))!.data['value'], 5);
        expect(await tester.runAsync(fixture.repo.cellCount), 4);
        mark('second-actual-save', 'DONE');
        await _reveal(
          tester,
          fixture,
          _historyText('synthetic corrected phone journal'),
        );
        await _reveal(tester, fixture, _historyText(_dateLabel(fixture.today)));
        await _reveal(tester, fixture, _trend);
        expect(
          tester.getSize(find.byKey(const ValueKey('mood-trend-bar-6'))).height,
          closeTo(56, 1e-6),
        );
        expect(fixture.scrollGestures, greaterThan(0));
        final end = DateTime.now();
        expect(
          DateTime(end.year, end.month, end.day),
          fixture.today,
          reason: 'No cross-midnight fixture attribution',
        );
        mark('updated-history-and-chart', 'DONE');
      } finally {
        try {
          if (active case final fixture?) {
            mark('unmount', 'BEGIN');
            await tester.pumpWidget(const SizedBox.shrink());
            mark('unmount', 'DONE');
            fixture.container.dispose();
            mark('container.dispose', 'DONE');
            Object? closeError;
            StackTrace? closeStack;
            await tester.runAsync(() async {
              try {
                try {
                  await fixture.store.close().timeout(
                    const Duration(seconds: 8),
                  );
                  mark('store.close', 'DONE');
                } finally {
                  await fixture.db.close().timeout(const Duration(seconds: 8));
                  mark('db.close', 'DONE');
                }
              } catch (error, stack) {
                closeError = error;
                closeStack = stack;
              }
            });
            if (closeError != null) {
              mark('actual-close-future', 'FAIL');
              Error.throwWithStackTrace(closeError!, closeStack!);
            }
            mark('actual-close-future', 'DONE');
          }
        } finally {
          ScopeService.setCurrentUserId(null);
        }
      }
    }, timeout: const Timeout(Duration(seconds: 50)));
  }
}
