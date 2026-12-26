import 'dart:async';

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
import 'package:lifeos/features/brain/presentation/brain_settings_screen.dart';
import 'package:lifeos/features/today/presentation/screens/mood_tracker_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Actual route/theme/controller/session/SQLite. Only real repository IO is
// gated/failed; no provider answers or error handlers are replaced. The large
// viewport isolates the data contract; it does not qualify a native phone.
final _anxiety = find.byKey(const ValueKey('mood-form-anxiety'));
final _save = find.byKey(const ValueKey('mood-form-save'));
final _journal = find.byKey(const ValueKey('mood-form-journal'));
final _gratitude = find.byKey(const ValueKey('mood-form-gratitude'));
final _list = find.byType(ListView);

String _key(DateTime day) =>
    '${day.year}-${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

class _Gate {
  final entered = Completer<void>();
  final release = Completer<void>();
}

class _ControlledRepository extends DriftBrainRepository {
  _ControlledRepository(super.db);
  final gates = <_Gate>[];
  _Gate? _nextMoodRead;
  _Gate? _nextAnxietyWrite;
  bool failNextAnxietyWrite = false;
  int anxietyWrites = 0;

  _Gate delayInitialRead() {
    final gate = _Gate();
    gates.add(gate);
    _nextMoodRead = gate;
    return gate;
  }

  _Gate delayAnxietyWrite() {
    final gate = _Gate();
    gates.add(gate);
    _nextAnxietyWrite = gate;
    return gate;
  }

  @override
  Future<Cell?> cellById(String id) async {
    if (id.startsWith('mood:') && _nextMoodRead != null) {
      final gate = _nextMoodRead!;
      _nextMoodRead = null;
      gate.entered.complete();
      await gate.release.future;
    }
    return super.cellById(id);
  }

  @override
  Future<void> upsertCell(Cell cell) async {
    if (cell.kind == 'anxiety') {
      if (failNextAnxietyWrite) {
        failNextAnxietyWrite = false;
        throw StateError('synthetic anxiety write failure');
      }
      final gate = _nextAnxietyWrite;
      if (gate != null) {
        _nextAnxietyWrite = null;
        gate.entered.complete();
        await gate.release.future;
      }
    }
    await super.upsertCell(cell);
    if (cell.kind == 'anxiety') anxietyWrites++;
  }

  void releaseAll() {
    for (final gate in gates) {
      if (!gate.release.isCompleted) gate.release.complete();
    }
  }
}

class _Fixture {
  _Fixture(this.db, this.repo, this.store, this.container, this.day);
  final BrainDatabase db;
  final _ControlledRepository repo;
  final BrainStore store;
  final ProviderContainer container;
  final DateTime day;

  static _Fixture open() {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    final db = BrainDatabase(NativeDatabase.memory());
    final repo = _ControlledRepository(db);
    final store = BrainStore(
      repository: repo,
      index: DriftSemanticIndex(db),
      erase: db.eraseAll,
      // Cells are seeded raw (unstamped): a single-account device after upgrade.
      legacyClaimant: (owner) => owner,
    );
    final container = ProviderContainer(
      overrides: [brainStoreProvider.overrideWithValue(store)],
    );
    return _Fixture(db, repo, store, container, day);
  }

  Widget widget() => UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: const Locale('en'),
      theme: buildAppTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const MoodTrackerScreen(),
    ),
  );

  MoodBrainController get controller =>
      container.read(moodBrainControllerProvider);
  Future<Cell?> cell(String kind) => repo.cellById('$kind:${_key(day)}');

  Future<void> close() async {
    try {
      await store.close().timeout(const Duration(seconds: 8));
    } finally {
      await db.close().timeout(const Duration(seconds: 8));
    }
  }
}

// runAsync may report an error through the binding and return null. Preserve
// actual completion/failure explicitly, including cleanup, without consuming
// any Flutter exception or replacing FlutterError.onError.
Future<T> _native<T>(WidgetTester tester, Future<T> Function() action) async {
  late T result;
  Object? failure;
  StackTrace? failureStack;
  await tester.runAsync(() async {
    try {
      result = await action();
    } catch (error, stack) {
      failure = error;
      failureStack = stack;
    }
  });
  if (failure != null) Error.throwWithStackTrace(failure!, failureStack!);
  return result;
}

bool _canSave(WidgetTester tester) =>
    _save.evaluate().isNotEmpty &&
    tester.widget<ElevatedButton>(_save).onPressed != null;

Future<void> _until(
  WidgetTester tester,
  bool Function() condition,
  String reason,
) async {
  for (var i = 0; i < 600; i++) {
    if (condition()) return;
    await _native(tester, () => Future<void>(() {}));
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(condition(), isTrue, reason: reason);
}

ScrollableState _routeScroll(WidgetTester tester) {
  final viewport = find.descendant(of: _list, matching: find.byType(Viewport));
  expect(viewport, findsOneWidget);
  final widget = tester.widget<Viewport>(viewport);
  expect(widget.axisDirection, AxisDirection.down);
  final state = Scrollable.of(tester.element(viewport), axis: Axis.vertical);
  expect(identical(state.position, widget.offset), isTrue);
  return state;
}

Future<void> _idle(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    final position = _routeScroll(tester).position;
    if (!position.isScrollingNotifier.value && !position.shouldIgnorePointer)
      return;
  }
  expect(_routeScroll(tester).position.isScrollingNotifier.value, isFalse);
  expect(_routeScroll(tester).position.shouldIgnorePointer, isFalse);
}

Future<void> _reveal(
  WidgetTester tester,
  Finder target, {
  bool interactive = true,
}) async {
  await _idle(tester);
  for (var i = 0; i < 60; i++) {
    var delta = -180.0;
    final viewport = tester.getRect(_list);
    if (target.evaluate().isNotEmpty) {
      final rect = tester.getRect(target);
      if (rect.top >= viewport.top &&
          rect.bottom <= viewport.bottom &&
          (!interactive || target.hitTestable().evaluate().isNotEmpty)) {
        expect(target, findsOneWidget);
        if (interactive) expect(target.hitTestable(), findsOneWidget);
        return;
      }
      final adjustment = viewport.center.dy - rect.center.dy;
      delta = adjustment.sign * (adjustment.abs() + 24).clamp(48, 180);
    }
    await tester.dragFrom(
      Offset(viewport.left + 10, viewport.center.dy),
      Offset(0, delta),
    );
    await _idle(tester);
  }
  fail('Actual route target not reachable: $target');
}

Future<void> _sliderTo(WidgetTester tester, int value) async {
  expect([1, 10], contains(value));
  await _reveal(tester, _anxiety);
  final width = tester.getSize(_anxiety).width;
  await tester.drag(_anxiety, Offset(value == 1 ? -width : width, 0));
  await tester.pump(const Duration(milliseconds: 250));
  expect(tester.widget<Slider>(_anxiety).value, value.toDouble());
}

String _badge(WidgetTester tester) {
  // Scope the badge to the actual anxiety section, distinct from energy.
  final column = find
      .ancestor(of: _anxiety, matching: find.byType(Column))
      .first;
  final labels = find.descendant(
    of: column,
    matching: find.byWidgetPredicate(
      (w) => w is Text && (w.data?.endsWith('/10') ?? false),
    ),
  );
  expect(labels, findsOneWidget);
  return tester.widget<Text>(labels).data!;
}

Future<void> _tapSave(WidgetTester tester) async {
  await _reveal(tester, _save);
  expect(_canSave(tester), isTrue);
  await tester.tap(_save);
  await tester.pump();
}

Future<void> _saved(WidgetTester tester) async {
  final l10n = AppLocalizations.of(tester.element(_save))!;
  await _until(
    tester,
    () => find
        .descendant(of: _save, matching: find.text(l10n.todaySaved))
        .evaluate()
        .isNotEmpty,
    'Actual complete controller submission reaches Saved',
  );
  expect(_canSave(tester), isFalse);
}

Future<void> _withWidget(
  WidgetTester tester,
  Future<void> Function(_Fixture) body,
) async {
  _Fixture? active;
  ScopeService.setCurrentUserId('synthetic-anxiety-widget-owner');
  tester.view.physicalSize = const Size(1000, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  try {
    active = _Fixture.open();
    await body(active);
    final end = DateTime.now();
    expect(
      DateTime(end.year, end.month, end.day),
      active.day,
      reason: 'Fixture cannot silently cross local midnight',
    );
  } finally {
    try {
      if (active case final fixture?) {
        fixture.repo.releaseAll();
        expect(tester.binding.inTest, isTrue);
        await tester.pumpWidget(const SizedBox.shrink());
        debugPrintSynchronously(
          'LIFEOS_ANXIETY_CLEANUP=unmount DONE active=${tester.binding.inTest}',
        );
        fixture.container.dispose();
        debugPrintSynchronously(
          'LIFEOS_ANXIETY_CLEANUP=container.dispose DONE active=${tester.binding.inTest}',
        );
        await _native(tester, fixture.close);
        debugPrintSynchronously(
          'LIFEOS_ANXIETY_CLEANUP=actual store.close/db.close DONE active=${tester.binding.inTest}',
        );
      }
    } finally {
      ScopeService.setCurrentUserId(null);
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The reset screen also saves the time of the reset (L2-100).
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'untouched anxiety remains absent on an actual notes-only save',
    (tester) => _withWidget(tester, (f) async {
      await tester.pumpWidget(f.widget());
      await _until(
        tester,
        () => _canSave(tester),
        'Real initial read is ready',
      );
      expect(_badge(tester), '—/10');
      final semantics = tester.ensureSemantics();
      try {
        await tester.pump();
        // Composite Slider getSemantics may return an ancestor. Locate its
        // actual public leaf render widget and verify the slider flag.
        final renderSlider = find.descendant(
          of: _anxiety,
          matching: find.byElementPredicate(
            (element) =>
                element.widget is LeafRenderObjectWidget &&
                (element
                        .findRenderObject()
                        ?.debugSemantics
                        ?.getSemanticsData()
                        .flagsCollection
                        .isSlider ??
                    false),
          ),
        );
        expect(renderSlider, findsOneWidget);
        final sliderNode = tester.getSemantics(renderSlider);
        expect(sliderNode.getSemanticsData().flagsCollection.isSlider, isTrue);
        expect(sliderNode.value, '—/10');
      } finally {
        semantics.dispose();
      }
      await _reveal(tester, _journal);
      await tester.enterText(_journal, 'synthetic notes-only draft');
      await _tapSave(tester);
      await _saved(tester);
      expect(await _native(tester, () => f.cell('anxiety')), isNull);
      expect(
        (await _native(tester, () => f.cell('mood')))!.data['note'],
        'synthetic notes-only draft',
      );
      expect(await _native(tester, f.repo.cellCount), 2);
      expect(_badge(tester), '—/10');
    }),
    timeout: const Timeout(Duration(seconds: 45)),
  );

  testWidgets(
    'actual slider boundaries persist raw values and correction appears in history',
    (tester) => _withWidget(tester, (f) async {
      await tester.pumpWidget(f.widget());
      await _until(
        tester,
        () => _canSave(tester),
        'Real initial read is ready',
      );
      await _sliderTo(tester, 1);
      expect(_badge(tester), '1/10');
      await _reveal(tester, _journal);
      await tester.enterText(_journal, 'synthetic raw anxiety journal');
      await _reveal(tester, _gratitude);
      await tester.enterText(_gratitude, 'synthetic raw anxiety gratitude');
      await _tapSave(tester);
      await _saved(tester);
      expect(
        (await _native(tester, () => f.cell('anxiety')))!.data['value'],
        1,
      );
      final line = find.byKey(ValueKey('mood-history-anxiety-${_key(f.day)}'));
      await _until(
        tester,
        () => line.evaluate().isNotEmpty,
        'Actual refreshed history displays anxiety',
      );
      final l10n = AppLocalizations.of(tester.element(_save))!;
      expect(
        tester.widget<Text>(line).data,
        '${l10n.todayMoodAnxietyLevel}: 1/10',
      );
      await _sliderTo(tester, 10);
      expect(_badge(tester), '10/10');
      await _tapSave(tester);
      await _saved(tester);
      await _until(
        tester,
        () =>
            line.evaluate().isNotEmpty &&
            tester.widget<Text>(line).data ==
                '${l10n.todayMoodAnxietyLevel}: 10/10',
        'Corrected actual history displays the raw endpoint',
      );
      expect(
        (await _native(tester, () => f.cell('anxiety')))!.data['value'],
        10,
      );
      expect((await _native(tester, f.controller.history)).single.anxiety, 10);
      final mood = (await _native(tester, () => f.cell('mood')))!;
      expect(mood.data['value'], 3);
      expect(mood.data['note'], 'synthetic raw anxiety journal');
      expect(mood.data['gratitude'], 'synthetic raw anxiety gratitude');
      expect((await _native(tester, () => f.cell('energy')))!.data['value'], 3);
      expect(await _native(tester, f.repo.cellCount), 3);
    }),
    timeout: const Timeout(Duration(seconds: 45)),
  );

  testWidgets(
    'explicit placeholder selection records 3 while untouched stays absent',
    (tester) => _withWidget(tester, (f) async {
      await tester.pumpWidget(f.widget());
      await _until(
        tester,
        () => _canSave(tester),
        'Real initial read is ready',
      );
      expect(_badge(tester), '—/10');
      final slider = tester.widget<Slider>(_anxiety);
      expect(slider.value, 3);
      expect(slider.semanticFormatterCallback!(3), '—/10');
      expect(slider.semanticFormatterCallback!(4), '4/10');
      expect(slider.semanticFormatterCallback!(2), '2/10');
      // Exercise the production commitment callback at an unchanged thumb.
      // Boundary gestures are exercised separately above; this is not a
      // native pointer/screen-reader qualification claim.
      slider.onChangeEnd!(3);
      await tester.pump();
      expect(_badge(tester), '3/10');
      await _tapSave(tester);
      await _saved(tester);
      expect(
        (await _native(tester, () => f.cell('anxiety')))!.data['value'],
        3,
      );
    }),
    timeout: const Timeout(Duration(seconds: 45)),
  );

  testWidgets(
    'anxiety-only persistence hydrates and renders without a fabricated mood',
    (tester) => _withWidget(tester, (f) async {
      await _native(
        tester,
        () => f.repo.upsertCell(
          Cell(
            id: 'synthetic-anxiety-only',
            family: CellFamily.measurement,
            domain: LifeDomain.health,
            kind: 'anxiety',
            label: 'synthetic anxiety',
            occurredAt: f.day.toUtc(),
            recordedAt: f.day.toUtc(),
            provenance: Provenance.userStated,
            data: const {'value': 9},
          ),
        ),
      );
      await tester.pumpWidget(f.widget());
      await _until(
        tester,
        () => _canSave(tester),
        'Actual standalone anxiety read hydrates',
      );
      expect(_badge(tester), '9/10');
      expect(tester.widget<Slider>(_anxiety).value, 9);
      final line = find.byKey(ValueKey('mood-history-anxiety-${_key(f.day)}'));
      await _until(
        tester,
        () => line.evaluate().isNotEmpty,
        'Anxiety-only record appears in actual history',
      );
      expect(find.byKey(const ValueKey('mood-week-trend')), findsNothing);
      final l10n = AppLocalizations.of(tester.element(_save))!;
      expect(find.text(l10n.todayMoodTrendEmpty), findsOneWidget);
      final historyRow = find
          .ancestor(of: line, matching: find.byType(Row))
          .first;
      expect(
        find.descendant(of: historyRow, matching: find.text('😞')),
        findsNothing,
      );
      await _reveal(tester, _journal);
      await tester.enterText(_journal, 'synthetic untouched hydrated anxiety');
      await _tapSave(tester);
      await _saved(tester);
      expect(
        await _native(tester, () => f.cell('anxiety')),
        isNull,
        reason: 'Hydration does not mark the value as a new measurement',
      );
      expect(f.repo.anxietyWrites, 1);
      expect(
        (await _native(tester, () => f.controller.entryFor(f.day)))!.anxiety,
        9,
      );
    }),
    timeout: const Timeout(Duration(seconds: 45)),
  );

  testWidgets(
    'editing before a delayed initial read preserves the raw draft',
    (tester) => _withWidget(tester, (f) async {
      await _native(
        tester,
        () => f.controller.submit(
          MoodEntry(mood: 4, energy: 3, anxiety: 2, date: f.day),
        ),
      );
      final gate = f.repo.delayInitialRead();
      await tester.pumpWidget(f.widget());
      await _native(
        tester,
        () => gate.entered.future.timeout(const Duration(seconds: 2)),
      );
      expect(_canSave(tester), isFalse);
      await _sliderTo(tester, 10);
      expect(_badge(tester), '10/10');
      expect(_canSave(tester), isFalse);
      gate.release.complete();
      await _until(
        tester,
        () => _canSave(tester),
        'Actual late native read completes',
      );
      expect(_badge(tester), '10/10');
      expect(tester.widget<Slider>(_anxiety).value, 10);
      await _tapSave(tester);
      await _saved(tester);
      expect(
        (await _native(tester, () => f.cell('anxiety')))!.data['value'],
        10,
      );
    }),
    timeout: const Timeout(Duration(seconds: 45)),
  );

  testWidgets(
    'invalid persisted anxiety hydrates as absent and is not rewritten by omission',
    (tester) => _withWidget(tester, (f) async {
      await _native(tester, () => f.controller.submitMoodOnly(4, f.day));
      await _native(
        tester,
        () => f.repo.upsertCell(
          Cell(
            id: 'anxiety:${_key(f.day)}',
            family: CellFamily.measurement,
            domain: LifeDomain.health,
            kind: 'anxiety',
            label: 'synthetic invalid anxiety',
            occurredAt: f.day.toUtc(),
            recordedAt: f.day.toUtc(),
            provenance: Provenance.userStated,
            data: const {'value': 11},
          ),
        ),
      );
      await tester.pumpWidget(f.widget());
      await _until(
        tester,
        () => _canSave(tester),
        'Actual invalid persisted value is decoded',
      );
      expect(_badge(tester), '—/10');
      expect(
        find.byKey(ValueKey('mood-history-anxiety-${_key(f.day)}')),
        findsNothing,
      );
      await _reveal(tester, _journal);
      await tester.enterText(_journal, 'synthetic omitted invalid anxiety');
      await _tapSave(tester);
      await _saved(tester);
      expect(
        (await _native(tester, () => f.cell('anxiety')))!.data['value'],
        11,
        reason:
            'Omission preserves storage; invalid is not silently clamped/repaired',
      );
      expect(
        (await _native(tester, () => f.controller.entryFor(f.day)))!.anxiety,
        isNull,
      );
      expect(_badge(tester), '—/10');
    }),
    timeout: const Timeout(Duration(seconds: 45)),
  );

  testWidgets(
    'anxiety changed during IO remains a new draft after snapshot completion',
    (tester) => _withWidget(tester, (f) async {
      await tester.pumpWidget(f.widget());
      await _until(
        tester,
        () => _canSave(tester),
        'Real initial read is ready',
      );
      await _sliderTo(tester, 1);
      final gate = f.repo.delayAnxietyWrite();
      await _tapSave(tester);
      await _native(
        tester,
        () => gate.entered.future.timeout(const Duration(seconds: 2)),
      );
      expect(_canSave(tester), isFalse);
      await _sliderTo(tester, 10);
      gate.release.complete();
      await _until(
        tester,
        () => _canSave(tester),
        'Old snapshot finishes while new draft remains pending',
      );
      expect(_badge(tester), '10/10');
      expect(
        (await _native(tester, () => f.cell('anxiety')))!.data['value'],
        1,
      );
      final l10n = AppLocalizations.of(tester.element(_save))!;
      expect(
        find.descendant(of: _save, matching: find.text(l10n.todaySaved)),
        findsNothing,
      );
      await _tapSave(tester);
      await _saved(tester);
      expect(
        (await _native(tester, () => f.cell('anxiety')))!.data['value'],
        10,
      );
      expect(await _native(tester, f.repo.cellCount), 3);
    }),
    timeout: const Timeout(Duration(seconds: 45)),
  );

  testWidgets(
    'failed anxiety write retains draft and idempotent retry completes all cells',
    (tester) => _withWidget(tester, (f) async {
      await tester.pumpWidget(f.widget());
      await _until(
        tester,
        () => _canSave(tester),
        'Real initial read is ready',
      );
      await _sliderTo(tester, 10);
      f.repo.failNextAnxietyWrite = true;
      await _tapSave(tester);
      final l10n = AppLocalizations.of(tester.element(_save))!;
      await _until(
        tester,
        () => find.text(l10n.todayMoodSaveError).evaluate().isNotEmpty,
        'Real write failure reaches the production error UI',
      );
      expect(_canSave(tester), isTrue);
      expect(_badge(tester), '10/10');
      expect(
        find.descendant(of: _save, matching: find.text(l10n.todaySaved)),
        findsNothing,
      );
      expect(await _native(tester, () => f.cell('anxiety')), isNull);
      expect(
        await _native(tester, f.repo.cellCount),
        2,
        reason:
            'Existing per-cell submit is sequential, not a batch transaction',
      );
      await _tapSave(tester);
      await _saved(tester);
      expect(
        (await _native(tester, () => f.cell('anxiety')))!.data['value'],
        10,
      );
      expect(await _native(tester, f.repo.cellCount), 3);
      expect(f.repo.anxietyWrites, 1);
    }),
    timeout: const Timeout(Duration(seconds: 45)),
  );

  for (final mode in ['direct-reset', 'real-settings-return']) {
    testWidgets(
      'anxiety privacy lifecycle: $mode revokes a pending raw write',
      (tester) => _withWidget(tester, (f) async {
        await _native(
          tester,
          () => f.controller.submit(
            MoodEntry(mood: 4, energy: 3, anxiety: 8, date: f.day),
          ),
        );
        await tester.pumpWidget(f.widget());
        await _until(
          tester,
          () => _canSave(tester),
          'Actual stored anxiety hydrates',
        );
        expect(_badge(tester), '8/10');
        await _sliderTo(tester, 10);
        final gate = f.repo.delayAnxietyWrite();
        await _tapSave(tester);
        await _native(
          tester,
          () => gate.entered.future.timeout(const Duration(seconds: 2)),
        );
        final oldSession = f.container.read(brainSessionProvider);
        final captured = f.controller;
        expect(oldSession.isCurrent, isTrue);
        expect(gate.release.isCompleted, isFalse);
        if (mode == 'real-settings-return') {
          final navigator = Navigator.of(tester.element(_save));
          unawaited(
            navigator.push<void>(
              MaterialPageRoute<void>(
                builder: (_) => const BrainSettingsScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final l10n = AppLocalizations.of(
            tester.element(find.byType(BrainSettingsScreen)),
          )!;
          final reset = find.widgetWithText(
            LifeButton,
            l10n.brainSettingsResetButton,
          );
          expect(reset.hitTestable(), findsOneWidget);
          await tester.tap(reset);
          final confirm = find.widgetWithText(
            ElevatedButton,
            l10n.brainSettingsResetButton,
          );
          await _until(
            tester,
            () =>
                confirm.evaluate().length == 1 &&
                ModalRoute.of(tester.element(confirm))?.animation?.status ==
                    AnimationStatus.completed,
            'Actual privacy confirmation becomes interactive',
          );
          await tester.tap(confirm);
          await _until(
            tester,
            () => !oldSession.isCurrent,
            'Settings callback revokes the session before pending IO drains',
          );
          expect(gate.release.isCompleted, isFalse);
          gate.release.complete();
          await _until(
            tester,
            () => find.text(l10n.brainSettingsResetDone).evaluate().isNotEmpty,
            'Actual settings erase completes',
          );
          navigator.pop();
          await tester.pump();
          await _until(
            tester,
            () => find
                .byType(BrainSettingsScreen, skipOffstage: false)
                .evaluate()
                .isEmpty,
            'Actual outgoing settings route is removed before controls are sought',
          );
        } else {
          late Future<void> erase;
          await _native(tester, () async {
            erase = f.container.read(brainSessionProvider.notifier).erase();
            expect(oldSession.isCurrent, isFalse);
          });
          await tester.pump();
          expect(
            find.byKey(ValueKey('mood-history-anxiety-${_key(f.day)}')),
            findsNothing,
            reason:
                'Revocation removes the previous private history immediately',
          );
          if (_anxiety.evaluate().isNotEmpty) expect(_badge(tester), '—/10');
          gate.release.complete();
          await _native(
            tester,
            () => erase.timeout(const Duration(seconds: 8)),
          );
        }
        await _until(
          tester,
          () => _canSave(tester),
          'Fresh private form mounts after the actual erase',
        );
        expect(oldSession.isCurrent, isFalse);
        expect(_badge(tester), '—/10');
        expect(
          find.byKey(ValueKey('mood-history-anxiety-${_key(f.day)}')),
          findsNothing,
        );
        expect(await _native(tester, f.repo.cellCount), 0);
        await _native(
          tester,
          () => expectLater(
            captured.submit(
              MoodEntry(mood: 4, energy: 3, anxiety: 9, date: f.day),
            ),
            throwsA(isA<BrainOperationCancelled>()),
          ),
        );
        expect(await _native(tester, f.repo.cellCount), 0);
        await _sliderTo(tester, 1);
        await _tapSave(tester);
        await _saved(tester);
        expect(
          (await _native(tester, () => f.cell('anxiety')))!.data['value'],
          1,
        );
        expect(await _native(tester, f.repo.cellCount), 3);
      }),
      timeout: const Timeout(Duration(seconds: 50)),
    );
  }
}
