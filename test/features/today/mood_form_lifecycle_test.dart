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

import '../../helpers/day_turn.dart';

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

  static Future<_Fixture> open([DayTurn? turn]) async {
    final now = turn?.now ?? DateTime.now();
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
        ...?turn?.overrides,
        brainStoreProvider.overrideWith((ref) {
          ref.onDispose(store.dispose);
          return store;
        }),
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

  Future<Cell?> mood() => moodOf(day);

  Future<Cell?> moodOf(DateTime day) => repo.cellById(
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
  // Real SQLite IO needs real event-loop turns. A pending loading/save spinner
  // is intentional; pumpAndSettle would never establish the wanted boundary.
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (condition()) return;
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
  late _Fixture fixture;

  void formTest(
    String name,
    Future<void> Function(WidgetTester) body, {
    DayTurn Function()? turn,
  }) {
    testWidgets(name, (tester) async {
      _Fixture? active;
      ScopeService.setCurrentUserId('synthetic-form-owner-a');
      try {
        active = await tester.runAsync(() => _Fixture.open(turn?.call()));
        fixture = active!;
        await body(tester);
      } finally {
        try {
          if (active != null) {
            active.repo.releaseAll();
            // Dispose the actual route before its providers/database, inside
            // the widget callback and before Flutter's terminal invariants.
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.runAsync(active.close);
          }
        } finally {
          ScopeService.setCurrentUserId(null);
        }
      }
    }, timeout: const Timeout(Duration(minutes: 3)));
  }

  Future<void> mount(WidgetTester tester, {bool waitReady = true}) async {
    // Full actual route, real theme and ordinary scale. This is a form/state
    // fixture, not whole-screen phone or native system-font qualification.
    tester.view.physicalSize = const Size(1000, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(fixture.widget());
    // The owned session/data binding finishes outside build. Wait only for
    // the actual form to mount, not for its deliberately gated IO to finish.
    for (var i = 0; i < 600 && _journal.evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>(() {}));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(_journal, findsOneWidget);
    if (waitReady) {
      await _until(
        tester,
        () => _canSave(tester),
        reason: 'Initial actual repository read must resolve',
      );
    }
  }

  formTest('delayed load blocks Save and never overwrites a dirty draft', (
    tester,
  ) async {
    final gate = fixture.repo.delayNextMoodRead();
    await mount(tester, waitReady: false);
    await tester.runAsync(() => gate.entered.future.timeout(_loadSafeGuard));
    expect(find.byKey(const ValueKey('mood-form-loading')), findsOneWidget);
    expect(_canSave(tester), isFalse);
    expect(fixture.repo.moodWrites, 1);
    await _enter(tester, _journal, 'synthetic draft before load');
    expect(_canSave(tester), isFalse);
    gate.release.complete();
    await _until(tester, () => _canSave(tester), reason: 'Load reaches ready');
    expect(_text(tester, _journal), 'synthetic draft before load');
    expect(_text(tester, _gratitude), 'synthetic original gratitude');
    await _tapSave(tester);
    await _waitSaved(tester);
    final cell = await tester.runAsync(fixture.mood);
    expect(cell!.data['note'], 'synthetic draft before load');
    expect(cell.data['gratitude'], 'synthetic original gratitude');
    expect(fixture.repo.moodWrites, 2);
  });

  formTest(
    'initial error blocks Save; retry preserves dirty and untouched fields',
    (tester) async {
      fixture.repo.failNextMoodRead = true;
      await mount(tester, waitReady: false);
      await _until(
        tester,
        () => find
            .byKey(const ValueKey('mood-form-load-error'))
            .evaluate()
            .isNotEmpty,
        reason: 'Repository error must be an explicit form error',
      );
      expect(_canSave(tester), isFalse);
      await _enter(tester, _journal, 'synthetic draft during read error');
      final retry = find.byKey(const ValueKey('mood-form-retry'));
      await tester.ensureVisible(retry);
      await tester.tap(retry);
      await _until(
        tester,
        () => _canSave(tester),
        reason: 'Explicit retry is ready',
      );
      expect(_text(tester, _journal), 'synthetic draft during read error');
      expect(_text(tester, _gratitude), 'synthetic original gratitude');
      await _tapSave(tester);
      await _waitSaved(tester);
      final cell = await tester.runAsync(fixture.mood);
      expect(cell!.data['note'], 'synthetic draft during read error');
      expect(cell.data['gratitude'], 'synthetic original gratitude');
    },
  );

  formTest('a deliberate empty draft before hydration remains a deletion', (
    tester,
  ) async {
    final gate = fixture.repo.delayNextMoodRead();
    await mount(tester, waitReady: false);
    await tester.runAsync(() => gate.entered.future.timeout(_loadSafeGuard));
    await _enter(tester, _journal, 'synthetic temporary draft');
    await _enter(tester, _journal, '');
    expect(_canSave(tester), isFalse);
    gate.release.complete();
    await _until(tester, () => _canSave(tester), reason: 'Load reaches ready');
    expect(
      _text(tester, _journal),
      '',
      reason: 'Late hydration must not replace a deliberately empty draft',
    );
    expect(_text(tester, _gratitude), 'synthetic original gratitude');
    await _tapSave(tester);
    await _waitSaved(tester);
    final cell = await tester.runAsync(fixture.mood);
    expect(cell!.data.containsKey('note'), isFalse);
    expect(cell.data['gratitude'], 'synthetic original gratitude');
  });

  formTest(
    'untouched text preserves the repository value, not an old hydration',
    (tester) async {
      await mount(tester);
      expect(_text(tester, _journal), 'synthetic original journal');
      await tester.runAsync(
        () => fixture.container
            .read(moodBrainControllerProvider)
            .submitMoodOnly(
              4,
              fixture.day,
              note: 'synthetic newer stored journal',
            ),
      );
      await _tapSave(tester);
      await _waitSaved(tester);
      final cell = await tester.runAsync(fixture.mood);
      expect(
        cell!.data['note'],
        'synthetic newer stored journal',
        reason:
            'Untouched note must use null/preserve, not hydrated stale text',
      );
      expect(cell.data['gratitude'], 'synthetic original gratitude');
    },
  );

  formTest('dirty empty text explicitly deletes only that field', (
    tester,
  ) async {
    await mount(tester);
    await _enter(tester, _journal, '');
    await _tapSave(tester);
    await _waitSaved(tester);
    final cell = await tester.runAsync(fixture.mood);
    expect(cell!.data.containsKey('note'), isFalse);
    expect(cell.data['gratitude'], 'synthetic original gratitude');
  });

  formTest(
    'save then edit then save persists the correction from the same route',
    (tester) async {
      await mount(tester);
      await _enter(tester, _journal, 'synthetic first save');
      await _tapSave(tester);
      await _waitSaved(tester);
      await _enter(tester, _journal, 'synthetic corrected save');
      expect(_canSave(tester), isTrue);
      await _tapSave(tester);
      await _waitSaved(tester);
      final cell = await tester.runAsync(fixture.mood);
      expect(cell!.data['note'], 'synthetic corrected save');
      expect(fixture.repo.moodWrites, 3);
    },
  );

  formTest(
    'pending snapshot blocks duplicate taps and keeps newer field edits',
    (tester) async {
      await mount(tester);
      await _enter(tester, _journal, 'synthetic saved snapshot');
      final gate = fixture.repo.delayNextMoodRead();
      final readsBefore = fixture.repo.moodReads;
      await tester.ensureVisible(_save);
      // Two actual taps before a rebuild exercise the synchronous save guard.
      await tester.tap(_save);
      await tester.tap(_save);
      await tester.pump();
      await tester.runAsync(() => gate.entered.future.timeout(_loadSafeGuard));
      expect(_canSave(tester), isFalse);
      expect(fixture.repo.moodReads, readsBefore + 1);
      expect(fixture.repo.moodWrites, 1);
      await _enter(tester, _journal, 'synthetic newer unsaved journal');
      await _enter(tester, _gratitude, 'synthetic newer unsaved gratitude');
      final newerMood = find.byKey(const ValueKey('mood-form-mood-1'));
      await tester.ensureVisible(newerMood);
      await tester.tap(newerMood);
      await tester.pump();
      gate.release.complete();
      await _until(
        tester,
        () => _canSave(tester),
        reason: 'Newer draft must stay eligible after old snapshot completes',
      );
      expect(_text(tester, _journal), 'synthetic newer unsaved journal');
      expect(_text(tester, _gratitude), 'synthetic newer unsaved gratitude');
      final first = await tester.runAsync(fixture.mood);
      expect(first!.data['note'], 'synthetic saved snapshot');
      expect(first.data['gratitude'], 'synthetic original gratitude');
      expect(
        first.data['value'],
        3,
        reason: 'Old snapshot must not read the newer selected mood',
      );
      expect(fixture.repo.moodWrites, 2);
      await _tapSave(tester);
      await _waitSaved(tester);
      final second = await tester.runAsync(fixture.mood);
      expect(second!.data['note'], 'synthetic newer unsaved journal');
      expect(second.data['gratitude'], 'synthetic newer unsaved gratitude');
      expect(second.data['value'], 1);
      expect(fixture.repo.moodWrites, 3);
    },
  );

  formTest('failed save keeps the draft and permits an explicit retry', (
    tester,
  ) async {
    await mount(tester);
    await _enter(tester, _journal, 'synthetic draft after save failure');
    fixture.repo.failNextMoodRead = true;
    await _tapSave(tester);
    await _until(
      tester,
      () => _canSave(tester),
      reason: 'Failure unlocks Save',
    );
    final original = await tester.runAsync(fixture.mood);
    expect(original!.data['note'], 'synthetic original journal');
    expect(_text(tester, _journal), 'synthetic draft after save failure');
    await _tapSave(tester);
    await _waitSaved(tester);
    final saved = await tester.runAsync(fixture.mood);
    expect(saved!.data['note'], 'synthetic draft after save failure');
  });

  formTest(
    'privacy reset revokes pending save and new state cannot inherit its draft',
    (tester) async {
      await mount(tester);
      await _enter(tester, _journal, 'synthetic draft erased during save');
      final gate = fixture.repo.delayNextMoodRead();
      await _tapSave(tester);
      await tester.runAsync(() => gate.entered.future.timeout(_loadSafeGuard));
      late Future<void> erase;
      await tester.runAsync(() async {
        erase = fixture.container.read(brainSessionProvider.notifier).erase();
      });
      await tester.pump();
      expect(find.text('synthetic draft erased during save'), findsNothing);
      gate.release.complete();
      await tester.runAsync(() => erase.timeout(_loadSafeIo));
      await _until(
        tester,
        () => _canSave(tester),
        reason: 'New post-reset state ready',
      );
      expect(_text(tester, _journal), '');
      expect(_text(tester, _gratitude), '');
      expect(await tester.runAsync(fixture.mood), isNull);
      await _enter(tester, _journal, 'synthetic post-reset draft');
      await _tapSave(tester);
      await _waitSaved(tester);
      final saved = await tester.runAsync(fixture.mood);
      expect(saved!.data['note'], 'synthetic post-reset draft');
      expect(saved.data.containsKey('gratitude'), isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  formTest(
    'A to B to A revokes old completion without clearing a new owner edit',
    (tester) async {
      await mount(tester);
      await _enter(tester, _journal, 'synthetic old unsaved owner draft');
      final gate = fixture.repo.delayNextMoodRead();
      await _tapSave(tester);
      await tester.runAsync(() => gate.entered.future.timeout(_loadSafeGuard));
      ScopeService.setCurrentUserId('synthetic-form-owner-b');
      ScopeService.setCurrentUserId('synthetic-form-owner-a');
      await _until(
        tester,
        () => _canSave(tester),
        reason: 'Fresh owner handle ready',
      );
      expect(
        _text(tester, _journal),
        'synthetic original journal',
        reason: 'Device-local records remain; revoked unsaved draft does not',
      );
      await _enter(tester, _journal, 'synthetic new owner draft');
      gate.release.complete();
      // Drain the old IO/completion; it must not mark the new form Saved.
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(_text(tester, _journal), 'synthetic new owner draft');
      expect(_canSave(tester), isTrue);
      expect(fixture.repo.moodWrites, 1);
      await _tapSave(tester);
      await _waitSaved(tester);
      final saved = await tester.runAsync(fixture.mood);
      expect(saved!.data['note'], 'synthetic new owner draft');
      expect(fixture.repo.moodWrites, 2);
    },
  );

  group('the day turns while the form is open', () {
    final evening = DateTime(2026, 11, 18, 23, 50);
    final next = DateTime(2026, 11, 19, 0, 0, 1);
    final newDay = DateTime(2026, 11, 19);
    final formDay = find.byKey(const ValueKey('mood-form-day'));
    late DayTurn turn;
    DayTurn begin() => turn = DayTurn(evening);

    Future<void> midnight(WidgetTester tester) async {
      turn.midnight(next);
      await tester.pump();
      await tester.pump();
      await _until(tester, () => _canSave(tester), reason: 'New day is ready');
    }

    formTest('an untouched form does not carry the old day over', (
      tester,
    ) async {
      await mount(tester);
      expect(_text(tester, _journal), 'synthetic original journal');
      await midnight(tester);
      expect(_text(tester, _journal), '');
      expect(_text(tester, _gratitude), '');
      expect(formDay, findsNothing);

      await _enter(tester, _journal, 'synthetic new day');
      await _tapSave(tester);
      await _waitSaved(tester);
      final old = await tester.runAsync(fixture.mood);
      expect(old!.data['note'], 'synthetic original journal');
      expect(old.data['gratitude'], 'synthetic original gratitude');
      final cell = await tester.runAsync(() => fixture.moodOf(newDay));
      expect(cell!.data['note'], 'synthetic new day');
      expect(cell.data.containsKey('gratitude'), isFalse);
    }, turn: begin);

    formTest('a begun form keeps its text and its day, and says the day', (
      tester,
    ) async {
      await mount(tester);
      await _enter(tester, _journal, 'synthetic half');
      await midnight(tester);
      expect(_text(tester, _journal), 'synthetic half');
      expect(_text(tester, _gratitude), 'synthetic original gratitude');
      expect(tester.widget<Text>(formDay).data, contains('November 18'));

      await _enter(tester, _journal, 'synthetic half and the rest');
      await _tapSave(tester);
      await _until(
        tester,
        () => fixture.repo.moodWrites == 2 && formDay.evaluate().isEmpty,
        reason: 'Stored, and the form stands on the new day',
      );
      final old = await tester.runAsync(fixture.mood);
      expect(old!.data['note'], 'synthetic half and the rest');
      expect(old.data['gratitude'], 'synthetic original gratitude');
      expect(await tester.runAsync(() => fixture.moodOf(newDay)), isNull);
      expect(tester.takeException(), isNull);
    }, turn: begin);

    formTest('a saved form moves on with the day', (tester) async {
      await mount(tester);
      await _enter(tester, _journal, 'synthetic evening');
      await _tapSave(tester);
      await _waitSaved(tester);
      await midnight(tester);
      expect(_text(tester, _journal), '');
      expect(formDay, findsNothing);
      final old = await tester.runAsync(fixture.mood);
      expect(old!.data['note'], 'synthetic evening');
    }, turn: begin);
  });
}
