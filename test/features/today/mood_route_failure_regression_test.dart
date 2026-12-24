import 'dart:async';

import 'package:drift/native.dart';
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
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

// Real widget/controller/store/session/Drift, synthetic data, no model.
// Faults affect real repository IO and the real session controller build. Every
// successful build delegates to production; no mood/history answer is faked.
class _ReadGate {
  final entered = Completer<void>();
  final release = Completer<void>();
  final completed = Completer<void>();
  bool failAfterRelease = false;
}

class _ControlledRepository extends DriftBrainRepository {
  _ControlledRepository(super.db);

  final gates = <_ReadGate>[];
  _ReadGate? _nextMoodRead;
  bool failNextMoodRead = false;
  int moodReads = 0;
  int moodWrites = 0;

  _ReadGate delayNextMoodRead() {
    final gate = _ReadGate();
    gates.add(gate);
    _nextMoodRead = gate;
    return gate;
  }

  @override
  Future<Cell?> cellById(String id) async {
    if (id.startsWith('mood:')) {
      moodReads++;
      if (failNextMoodRead) {
        failNextMoodRead = false;
        throw StateError('synthetic repository read failure');
      }
      final gate = _nextMoodRead;
      if (gate != null) {
        _nextMoodRead = null;
        gate.entered.complete();
        try {
          await gate.release.future;
          if (gate.failAfterRelease) {
            throw StateError('synthetic delayed repository read failure');
          }
          return await super.cellById(id);
        } finally {
          gate.completed.complete();
        }
      }
    }
    return super.cellById(id);
  }

  @override
  Future<void> upsertCell(Cell cell) async {
    await super.upsertCell(cell);
    if (cell.kind == 'mood') moodWrites++;
  }

  void releaseAll() {
    for (final gate in gates) {
      if (!gate.release.isCompleted) gate.release.complete();
    }
  }
}

class _SessionFault {
  int remainingFailures = 0;
  int failuresThrown = 0;
  int cancellations = 0;
}

class _ControlledSessionController extends BrainSessionController {
  _ControlledSessionController(this.fault);

  final _SessionFault fault;

  @override
  BrainSession build() {
    final session = super.build();
    ref.onCancel(() => fault.cancellations++);
    if (fault.remainingFailures > 0) {
      fault.remainingFailures--;
      fault.failuresThrown++;
      throw StateError('synthetic session bind failure');
    }
    return session;
  }
}

class _Fixture {
  _Fixture(
    this.db,
    this.repo,
    this.store,
    this.container,
    this.day,
    this.fault,
  );

  final BrainDatabase db;
  final _ControlledRepository repo;
  final BrainStore store;
  final ProviderContainer container;
  final DateTime day;
  final _SessionFault fault;

  static Future<_Fixture> open({
    String note = 'synthetic original journal',
    String gratitude = 'synthetic original gratitude',
  }) async {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    final db = BrainDatabase(NativeDatabase.memory());
    final repo = _ControlledRepository(db);
    final store = BrainStore(
      repository: repo,
      index: DriftSemanticIndex(db),
      erase: db.eraseAll,
    );
    final fault = _SessionFault();
    final container = ProviderContainer(
      // Deliberately observe an error until explicit UI retry in this fixture.
      retry: (_, _) => null,
      overrides: [
        // Fixture.close owns the real store lifetime; value overrides support
        // actual owner replacement through ProviderContainer.updateOverrides.
        brainStoreProvider.overrideWithValue(store),
        brainSessionProvider.overrideWith(
          () => _ControlledSessionController(fault),
        ),
      ],
    );
    final fixture = _Fixture(db, repo, store, container, day, fault);
    await container
        .read(moodBrainControllerProvider)
        .submit(
          MoodEntry(
            mood: 4,
            energy: 3,
            date: day,
            note: note,
            gratitude: gratitude,
          ),
        )
        .timeout(const Duration(seconds: 8));
    return fixture;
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

  Future<Cell?> mood() => repo.cellById(
    'mood:${day.year}-${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}',
  );

  Future<void> close() async {
    repo.releaseAll();
    container.dispose();
    try {
      await store.close().timeout(const Duration(seconds: 8));
    } finally {
      await db.close().timeout(const Duration(seconds: 8));
    }
  }
}

final _save = find.byKey(const ValueKey('mood-form-save'));
final _journal = find.byKey(const ValueKey('mood-form-journal'));
final _gratitude = find.byKey(const ValueKey('mood-form-gratitude'));

bool _canSave(WidgetTester tester) =>
    _save.evaluate().isNotEmpty &&
    tester.widget<ElevatedButton>(_save).onPressed != null;

String _text(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).controller!.text;

Future<void> _until(
  WidgetTester tester,
  bool Function() condition, {
  required String reason,
}) async {
  // Completion-driven native event turns and ordinary virtual frames.
  // No real sleep, fake result, provider preload or forced container flush.
  for (var i = 0; i < 600; i++) {
    if (condition()) return;
    await tester.runAsync(() => Future<void>(() {}));
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(condition(), isTrue, reason: reason);
}

Future<void> _enter(WidgetTester tester, Finder field, String text) async {
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pump();
}

Future<void> _tapSave(WidgetTester tester) async {
  await tester.ensureVisible(_save);
  await tester.tap(_save);
  await tester.pump();
}

Future<void> _waitSaved(WidgetTester tester) async {
  final l10n = AppLocalizations.of(tester.element(_save))!;
  await _until(
    tester,
    () => find
        .descendant(of: _save, matching: find.text(l10n.todaySaved))
        .evaluate()
        .isNotEmpty,
    reason: 'Real controller save must complete before checking stored data',
  );
  expect(_canSave(tester), isFalse);
  expect(tester.takeException(), isNull);
}

final _routeError = find.byKey(const ValueKey('mood-route-bind-error'));
final _routeRetry = find.byKey(const ValueKey('mood-route-bind-retry'));
final _formError = find.byKey(const ValueKey('mood-form-load-error'));
final _formRetry = find.byKey(const ValueKey('mood-form-retry'));

Future<void> _eventFrame(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>(() {}));
  await tester.pump(const Duration(milliseconds: 16));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final mode in [
    'initial-bind-repeated-failure-and-retry',
    'scheduler-drain-with-pending-data-error-and-retry',
    'session-rebind-failure-and-new-store-retry',
    'new-container-survives-old-data-error',
    'disposed-route-survives-pending-data-error',
  ]) {
    testWidgets('MoodTracker owned failure: $mode', (tester) async {
      _Fixture? active;
      _Fixture? replacement;
      ScopeService.setCurrentUserId('synthetic-form-failure-owner');
      try {
        active = await tester.runAsync(_Fixture.open);
        final fixture = active!;
        tester.view.physicalSize = const Size(1000, 3200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final cancellationsBefore = fixture.fault.cancellations;

        if (mode == 'initial-bind-repeated-failure-and-retry') {
          fixture.fault.remainingFailures = 2;
          // Discard the seeding controller's successful session before mount.
          // The first actual route subscription must read the failing build.
          fixture.container.invalidate(brainSessionProvider);
          await tester.pumpWidget(fixture.widget());
          await _until(
            tester,
            () => _routeError.evaluate().isNotEmpty,
            reason: 'Initial session read failure exposes owned error UI',
          );
          expect(fixture.fault.failuresThrown, 1);
          expect(_journal, findsNothing);
          expect(_save, findsNothing);
          expect(fixture.repo.moodWrites, 1);
          expect(
            fixture.fault.cancellations,
            greaterThan(cancellationsBefore),
            reason: 'Partially bound session subscription must be closed',
          );
          expect(tester.takeException(), isNull);

          await tester.tap(_routeRetry);
          await tester.pump();
          await _until(
            tester,
            () =>
                fixture.fault.failuresThrown == 2 &&
                _routeError.evaluate().isNotEmpty,
            reason: 'Failed retry remains explicit and does not mount a form',
          );
          expect(_journal, findsNothing);
          expect(fixture.repo.moodWrites, 1);
          expect(tester.takeException(), isNull);

          await tester.tap(_routeRetry);
          await tester.pump();
          await _until(
            tester,
            () => _canSave(tester),
            reason: 'Retry rebinds a healthy real session and native data',
          );
          expect(_routeError, findsNothing);
          expect(_text(tester, _journal), 'synthetic original journal');
          expect(_text(tester, _gratitude), 'synthetic original gratitude');
          expect(
            fixture.store.session.isCurrent,
            isTrue,
            reason: 'Retry must retain the healthy store lifetime',
          );
          expect(fixture.repo.moodWrites, 1);
          await _enter(tester, _journal, 'synthetic retry consented draft');
          await _tapSave(tester);
          await _waitSaved(tester);
          expect(
            (await tester.runAsync(fixture.mood))!.data['note'],
            'synthetic retry consented draft',
          );
          expect(fixture.repo.moodWrites, 2);
        } else {
          final gate = fixture.repo.delayNextMoodRead();
          gate.failAfterRelease = true;
          await tester.pumpWidget(fixture.widget());
          await _until(
            tester,
            () => gate.entered.isCompleted && _journal.evaluate().isNotEmpty,
            reason: 'Scheduler drain mounts form while actual data is pending',
          );
          expect(gate.release.isCompleted, isFalse);
          expect(_canSave(tester), isFalse);
          expect(
            find.byKey(const ValueKey('mood-form-loading')),
            findsOneWidget,
          );
          expect(_routeError, findsNothing);
          expect(fixture.repo.moodWrites, 1);
          await _enter(tester, _journal, 'synthetic pending failure draft');

          if (mode == 'scheduler-drain-with-pending-data-error-and-retry') {
            gate.release.complete();
            await _until(
              tester,
              () => _formError.evaluate().isNotEmpty,
              reason: 'Real IO error uses the existing form error/retry state',
            );
            expect(_routeError, findsNothing);
            expect(_canSave(tester), isFalse);
            expect(_text(tester, _journal), 'synthetic pending failure draft');
            expect(fixture.repo.moodWrites, 1);
            expect(tester.takeException(), isNull);
            await tester.tap(_formRetry);
            await tester.pump();
            await _until(
              tester,
              () => _canSave(tester),
              reason: 'Explicit data retry performs a real native read',
            );
            expect(_text(tester, _journal), 'synthetic pending failure draft');
            expect(_text(tester, _gratitude), 'synthetic original gratitude');
            expect(
              (await tester.runAsync(fixture.mood))!.data['note'],
              'synthetic original journal',
            );
            expect(fixture.repo.moodWrites, 1);
            await _tapSave(tester);
            await _waitSaved(tester);
            expect(
              (await tester.runAsync(fixture.mood))!.data['note'],
              'synthetic pending failure draft',
            );
            expect(fixture.repo.moodWrites, 2);
          } else if (mode == 'disposed-route-survives-pending-data-error') {
            await tester.pumpWidget(const SizedBox.shrink());
            expect(
              fixture.fault.cancellations,
              greaterThan(cancellationsBefore),
            );
            gate.release.complete();
            await _until(
              tester,
              () => gate.completed.isCompleted,
              reason: 'Disposed route allows its actual pending IO to finish',
            );
            await _eventFrame(tester);
            expect(_routeError, findsNothing);
            expect(_journal, findsNothing);
            expect(_save, findsNothing);
            expect(fixture.repo.moodWrites, 1);
            expect(
              (await tester.runAsync(fixture.mood))!.data['note'],
              'synthetic original journal',
            );
          } else {
            if (mode == 'session-rebind-failure-and-new-store-retry') {
              fixture.fault.remainingFailures = 1;
              await tester.runAsync(() async {
                fixture.container.invalidate(brainSessionProvider);
              });
              await _until(
                tester,
                () => _routeError.evaluate().isNotEmpty,
                reason: 'Session rebuild error closes its existing data lease',
              );
              expect(fixture.fault.failuresThrown, 1);
              expect(
                find.byKey(
                  const ValueKey('mood-form-journal'),
                  skipOffstage: false,
                ),
                findsNothing,
              );
              expect(
                fixture.fault.cancellations,
                greaterThan(cancellationsBefore),
              );
              expect(gate.release.isCompleted, isFalse);
              expect(tester.takeException(), isNull);
            }
            replacement = await tester.runAsync(
              () => _Fixture.open(
                note: 'synthetic new owner journal',
                gratitude: 'synthetic new owner gratitude',
              ),
            );
            final fresh = replacement!;
            if (mode == 'session-rebind-failure-and-new-store-retry') {
              fixture.container.updateOverrides([
                brainStoreProvider.overrideWithValue(fresh.store),
                brainSessionProvider.overrideWith(
                  () => _ControlledSessionController(fixture.fault),
                ),
              ]);
              await tester.tap(_routeRetry);
              await tester.pump();
            } else {
              // Same widget/state shape, new actual container: this exercises
              // didChangeDependencies ownership replacement, not a new route.
              await tester.pumpWidget(fresh.widget());
            }
            await _until(
              tester,
              () => _canSave(tester),
              reason: 'New owner binds its actual native data',
            );
            expect(_routeError, findsNothing);
            expect(_text(tester, _journal), 'synthetic new owner journal');
            await _enter(tester, _journal, 'synthetic live new owner draft');
            gate.release.complete();
            await _until(
              tester,
              () => gate.completed.isCompleted,
              reason: 'Old generation error completes after new draft exists',
            );
            await _eventFrame(tester);
            expect(
              _routeError,
              findsNothing,
              reason: 'Old failure cannot publish an error into new owner',
            );
            expect(
              _text(tester, _journal),
              'synthetic live new owner draft',
              reason: 'Old cleanup cannot clear the new form',
            );
            expect(_text(tester, _gratitude), 'synthetic new owner gratitude');
            expect(_canSave(tester), isTrue);
            expect(fresh.store.session.isCurrent, isTrue);
            expect(fixture.repo.moodWrites, 1);
            expect(fresh.repo.moodWrites, 1);
            expect(
              (await tester.runAsync(fresh.mood))!.data['note'],
              'synthetic new owner journal',
            );
            await _tapSave(tester);
            await _waitSaved(tester);
            expect(
              (await tester.runAsync(fresh.mood))!.data['note'],
              'synthetic live new owner draft',
            );
            expect(fresh.repo.moodWrites, 2);
            expect(fixture.repo.moodWrites, 1);
          }
        }
        expect(tester.takeException(), isNull);
      } finally {
        try {
          active?.repo.releaseAll();
          replacement?.repo.releaseAll();
          await tester.pumpWidget(const SizedBox.shrink());
          if (active != null) await tester.runAsync(active.close);
          if (replacement != null) await tester.runAsync(replacement.close);
        } finally {
          ScopeService.setCurrentUserId(null);
        }
      }
    }, timeout: const Timeout(Duration(seconds: 45)));
  }
}
