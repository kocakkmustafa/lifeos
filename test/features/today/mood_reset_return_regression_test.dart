@Timeout(Duration(minutes: 3))
library;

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
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/features/brain/presentation/brain_settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Yük altında (tam test koşusu) gerçek-zaman korumaları ve test zaman aşımı
// gevşektir; sahte saat davranışı değişmez. LIFE-QA-10.
const _loadSafeGuard = Duration(seconds: 30);
const _loadSafeIo = Duration(seconds: 60);

// Real widget/controller/store/session/Drift, synthetic data, no model.
// Only the actual repository IO boundary is delayed or failed. No mood answer,
// controller or history provider is substituted with a fake result.
class _ReadGate {
  final entered = Completer<void>();
  final release = Completer<void>();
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
        await gate.release.future;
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

class _Fixture {
  _Fixture(this.db, this.repo, this.store, this.container, this.day);

  final BrainDatabase db;
  final _ControlledRepository repo;
  final BrainStore store;
  final ProviderContainer container;
  final DateTime day;

  static Future<_Fixture> open() async {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    final db = BrainDatabase(NativeDatabase.memory());
    final repo = _ControlledRepository(db);
    final store = BrainStore(
      repository: repo,
      index: DriftSemanticIndex(db),
      erase: db.eraseAll,
    );
    final container = ProviderContainer(
      // Deliberately observe an error until explicit UI retry in this fixture.
      retry: (_, _) => null,
      overrides: [
        // Fixture.close owns the real store lifetime; value overrides support
        // actual owner replacement through ProviderContainer.updateOverrides.
        brainStoreProvider.overrideWithValue(store),
      ],
    );
    final fixture = _Fixture(db, repo, store, container, day);
    await container
        .read(moodBrainControllerProvider)
        .submit(
          MoodEntry(
            mood: 4,
            energy: 3,
            date: day,
            note: 'synthetic original journal',
            gratitude: 'synthetic original gratitude',
          ),
        )
        .timeout(_loadSafeIo);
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
      await store.close().timeout(_loadSafeIo);
    } finally {
      await db.close().timeout(_loadSafeIo);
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The reset screen also saves the time of the reset (L2-100).
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final mode in [
    'direct-reset',
    'real-settings-return',
    'store-owner-rebind',
  ]) {
    testWidgets('MoodTracker reset lifecycle: $mode', (tester) async {
      _Fixture? active;
      _Fixture? replacement;
      ScopeService.setCurrentUserId('synthetic-form-owner-a');
      try {
        active = await tester.runAsync(_Fixture.open);
        final fixture = active!;
        tester.view.physicalSize = const Size(1000, 3200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(fixture.widget());
        await _until(
          tester,
          () => _canSave(tester),
          reason: 'Actual initial native read reaches ready',
        );
        await _enter(tester, _journal, 'synthetic pending old draft');
        final gate = fixture.repo.delayNextMoodRead();
        await _tapSave(tester);
        await tester.runAsync(
          () => gate.entered.future.timeout(_loadSafeGuard),
        );
        final oldSession = fixture.container.read(brainSessionProvider);
        expect(oldSession.isCurrent, isTrue);
        expect(fixture.repo.moodWrites, 1);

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
          await tester.ensureVisible(reset);
          await tester.tap(reset);
          final confirmation = find.widgetWithText(
            ElevatedButton,
            l10n.brainSettingsResetButton,
          );
          await _until(tester, () {
            if (confirmation.evaluate().length != 1) return false;
            return ModalRoute.of(
                  tester.element(confirmation),
                )?.animation?.status ==
                AnimationStatus.completed;
          }, reason: 'Actual reset confirmation transition completes');
          await tester.tap(confirmation);
          // Observe the actual callback's revocation before old IO is released.
          // The UI's confirmation continuation can follow the tap's Future.
          await _until(
            tester,
            () => !oldSession.isCurrent,
            reason: 'Real callback revokes while old IO remains gated',
          );
          expect(gate.release.isCompleted, isFalse);
          expect(oldSession.isCurrent, isFalse);
          expect(fixture.repo.moodWrites, 1);
          gate.release.complete();
          await _until(
            tester,
            () => find.text(l10n.brainSettingsResetDone).evaluate().isNotEmpty,
            reason: 'Actual native delete and settings callback complete',
          );
          expect(await tester.runAsync(fixture.mood), isNull);
          var firstVisibleFrameObserved = false;
          void observeFirstVisibleFrame() {
            if (firstVisibleFrameObserved || _journal.evaluate().isEmpty) {
              return;
            }
            firstVisibleFrameObserved = true;
            expect(
              _text(tester, _journal),
              '',
              reason: 'First returned visible frame cannot show the old draft',
            );
            expect(_text(tester, _gratitude), '');
            expect(find.text('synthetic pending old draft'), findsNothing);
            expect(find.text('synthetic original journal'), findsNothing);
            expect(tester.takeException(), isNull);
          }

          navigator.pop();
          await tester.pump();
          observeFirstVisibleFrame();
          await _until(tester, () {
            observeFirstVisibleFrame();
            return firstVisibleFrameObserved &&
                _canSave(tester) &&
                find
                    .byType(BrainSettingsScreen, skipOffstage: false)
                    .evaluate()
                    .isEmpty;
          }, reason: 'Actual route returns without build-phase refresh errors');
          expect(firstVisibleFrameObserved, isTrue);
        } else {
          late Future<void> erase;
          await tester.runAsync(() async {
            erase = fixture.container
                .read(brainSessionProvider.notifier)
                .erase();
            expect(oldSession.isCurrent, isFalse);
          });
          await tester.pump();
          expect(find.text('synthetic pending old draft'), findsNothing);
          expect(fixture.repo.moodWrites, 1);

          if (mode == 'store-owner-rebind') {
            replacement = await tester.runAsync(_Fixture.open);
            final fresh = replacement!;
            await tester.runAsync(
              () => fresh.container
                  .read(moodBrainControllerProvider)
                  .submit(
                    MoodEntry(
                      mood: 4,
                      energy: 3,
                      date: fresh.day,
                      note: 'synthetic store B journal',
                      gratitude: 'synthetic store B gratitude',
                    ),
                  ),
            );
            await tester.runAsync(() async {
              fixture.container.updateOverrides([
                brainStoreProvider.overrideWithValue(fresh.store),
              ]);
              expect(
                fixture.container.read(brainSessionProvider).isCurrent,
                isTrue,
              );
            });
            await _until(
              tester,
              () => _canSave(tester),
              reason: 'Replacement store gets its own fresh private form',
            );
            expect(_text(tester, _journal), 'synthetic store B journal');
            await _enter(tester, _journal, 'synthetic new store draft');
            gate.release.complete();
            await tester.runAsync(() => erase.timeout(_loadSafeIo));
            await _until(
              tester,
              () => _canSave(tester),
              reason: 'Old erase completion cannot revoke the new store',
            );
            expect(
              fixture.container.read(brainSessionProvider).isCurrent,
              isTrue,
            );
            expect(_text(tester, _journal), 'synthetic new store draft');
            expect(_text(tester, _gratitude), 'synthetic store B gratitude');
            expect(
              (await tester.runAsync(fresh.mood))!.data['note'],
              'synthetic store B journal',
            );
            expect(await tester.runAsync(fixture.mood), isNull);
            expect(fixture.repo.moodWrites, 1);
            await _tapSave(tester);
            await _waitSaved(tester);
            expect(
              (await tester.runAsync(fresh.mood))!.data['note'],
              'synthetic new store draft',
            );
            expect(tester.takeException(), isNull);
            return;
          }

          gate.release.complete();
          await tester.runAsync(() => erase.timeout(_loadSafeIo));
          await _until(
            tester,
            () => _canSave(tester),
            reason: 'Direct reset drains real data before fresh form mounts',
          );
        }

        expect(_text(tester, _journal), '');
        expect(_text(tester, _gratitude), '');
        expect(await tester.runAsync(fixture.mood), isNull);
        expect(oldSession.isCurrent, isFalse);
        expect(
          fixture.repo.moodWrites,
          1,
          reason: 'Revoked pending snapshot must never write',
        );
        await _enter(tester, _journal, 'synthetic fresh consented draft');
        await _tapSave(tester);
        await _waitSaved(tester);
        final saved = await tester.runAsync(fixture.mood);
        expect(saved!.data['note'], 'synthetic fresh consented draft');
        expect(saved.data.containsKey('gratitude'), isFalse);
        expect(fixture.repo.moodWrites, 2);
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
    }, timeout: const Timeout(Duration(minutes: 3)));
  }
}
