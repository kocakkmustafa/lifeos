@Timeout(Duration(minutes: 3))
library;

import 'dart:async';
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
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

// Diagnostic-only fixture over unchanged acb366 production. Real widgets,
// controller, store/session and Drift; only the actual repository IO is gated.
// Observer/phase markers do not read, listen, invalidate or refresh providers.
class _Trace {
  _Trace(this.caseName);
  final String caseName;
  String phase = 'fixture-open';
  String lastFramePhase = 'none';
  int frame = 0;
  bool active = true;
  BrainSession? capturedSession;

  void mark(String event, [Map<String, Object?> fields = const {}]) {
    if (!active) return;
    debugPrint(
      'LIFEOS_RESET_PHASE=${jsonEncode({'case': caseName, 'phase': phase, 'event': event, 'scheduler': SchedulerBinding.instance.schedulerPhase.name, 'frame': frame, 'last_frame_phase': lastFramePhase, if (capturedSession != null) 'captured_session_current': capturedSession!.isCurrent, ...fields})}',
    );
  }

  void at(String next) {
    phase = next;
    mark('phase');
  }

  void attachFrames() {
    SchedulerBinding.instance.addPersistentFrameCallback((_) {
      if (!active) return;
      frame++;
      lastFramePhase = phase;
      mark('frame-begin');
      SchedulerBinding.instance.addPostFrameCallback((_) {
        mark('frame-end');
      });
    });
  }
}

final class _Observer extends ProviderObserver {
  _Observer(this.trace);
  final _Trace trace;

  void record(String event, ProviderObserverContext context, Object? value) {
    final provider = context.provider;
    final name = identical(provider, brainSessionProvider)
        ? 'brainSession'
        : identical(provider, brainRepositoryProvider)
        ? 'brainRepository'
        : identical(provider, semanticIndexProvider)
        ? 'semanticIndex'
        : identical(provider, brainServiceProvider)
        ? 'brainService'
        : identical(provider, moodBrainControllerProvider)
        ? 'moodController'
        : identical(provider, moodTodayProvider)
        ? 'moodToday'
        : identical(provider, moodHistoryProvider)
        ? 'moodHistory'
        : identical(provider, brainCellCountProvider)
        ? 'brainCellCount'
        : context.provider.toString();
    trace.mark(event, {
      'provider': name,
      'value_type': value.runtimeType.toString(),
      if (value is BrainSession) 'session_current': value.isCurrent,
      if (value is BrainSession) 'session_identity': identityHashCode(value),
    });
  }

  @override
  void didAddProvider(ProviderObserverContext context, Object? value) =>
      record('provider-add', context, value);

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) => record('provider-update', context, newValue);

  @override
  void didDisposeProvider(ProviderObserverContext context) =>
      record('provider-dispose', context, null);
}

class _ReadGate {
  final entered = Completer<void>();
  final release = Completer<void>();
}

class _ControlledRepository extends DriftBrainRepository {
  _ControlledRepository(super.db, this.trace);

  final _Trace trace;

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
      trace.mark('mood-read-enter', {'read': moodReads});
      if (failNextMoodRead) {
        failNextMoodRead = false;
        throw StateError('synthetic repository read failure');
      }
      final gate = _nextMoodRead;
      if (gate != null) {
        _nextMoodRead = null;
        gate.entered.complete();
        trace.mark('gated-read-enter');
        await gate.release.future;
        trace.mark('gated-read-released');
      }
    }
    final result = await super.cellById(id);
    if (id.startsWith('mood:')) {
      trace.mark('mood-read-finish', {'present': result != null});
    }
    return result;
  }

  @override
  Future<void> upsertCell(Cell cell) async {
    await super.upsertCell(cell);
    if (cell.kind == 'mood') {
      moodWrites++;
      trace.mark('mood-write-finish', {'writes': moodWrites});
    }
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

  static Future<_Fixture> open(_Trace trace) async {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    final db = BrainDatabase(NativeDatabase.memory());
    final repo = _ControlledRepository(db, trace);
    final store = BrainStore(
      repository: repo,
      index: DriftSemanticIndex(db),
      erase: () async {
        trace.mark('actual-delete-enter');
        await db.eraseAll();
        trace.mark('actual-delete-complete');
      },
    );
    final container = ProviderContainer(
      // Deliberately observe an error until explicit UI retry in this fixture.
      retry: (_, _) => null,
      observers: [_Observer(trace)],
      overrides: [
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
  // Completion-driven real event-loop turns plus ordinary 60Hz virtual frames.
  // No real sleep, eager provider read/flush or additional provider listener.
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
    'await-erase',
    'frame-driven-erase',
    'real-settings-ui',
  ]) {
    testWidgets('unchanged production reset diagnostic: $mode', (tester) async {
      final trace = _Trace(mode)..attachFrames();
      final originalErrorHandler = FlutterError.onError;
      FlutterError.onError = (details) {
        trace.mark('framework-error', {
          'exception': details.exceptionAsString(),
          'stack': details.stack.toString(),
        });
        // Forward to the original Flutter test handler. Every framework error
        // remains a failure, and the original null-exception checks remain.
        originalErrorHandler!(details);
      };
      _Fixture? active;
      ScopeService.setCurrentUserId('synthetic-form-owner-a');
      try {
        active = await tester.runAsync(() => _Fixture.open(trace));
        final fixture = active!;
        tester.view.physicalSize = const Size(1000, 3200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        trace.at('initial-mount');
        await tester.pumpWidget(fixture.widget());
        await _until(
          tester,
          () => _canSave(tester),
          reason: 'Initial actual repository read must resolve',
        );
        trace.at('old-pending-save');
        await _enter(tester, _journal, 'synthetic draft erased during save');
        final gate = fixture.repo.delayNextMoodRead();
        await _tapSave(tester);
        await tester.runAsync(
          () => gate.entered.future.timeout(_loadSafeGuard),
        );
        expect(fixture.repo.moodWrites, 1);
        final oldSession = fixture.container.read(brainSessionProvider);
        trace.capturedSession = oldSession;
        expect(oldSession.isCurrent, isTrue);

        if (mode == 'real-settings-ui') {
          trace.at('settings-route-push');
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
          trace.at('settings-reset-tap');
          await tester.tap(reset);
          final confirmation = find.widgetWithText(
            ElevatedButton,
            l10n.brainSettingsResetButton,
          );
          await _until(
            tester,
            () {
              if (confirmation.evaluate().length != 1) return false;
              final route = ModalRoute.of(tester.element(confirmation));
              return route?.animation?.status == AnimationStatus.completed;
            },
            reason:
                'Actual confirmation transition completes while old save is gated',
          );
          trace.mark('actual-confirmation-transition-complete');
          trace.at('settings-confirm-tap');
          await tester.tap(confirmation);
          // The real callback resumes from confirmation and calls erase().
          // It must revoke before the gated old IO can complete.
          trace.mark('after-real-confirm-callback');
          expect(oldSession.isCurrent, isFalse);
          await tester.pump();
          expect(find.text('synthetic draft erased during save'), findsNothing);
          // Capture the exact stronger privacy check at the original boundary.
          // Its assertion still runs at test end, even if later flow fails.
          // This records the known failure without aborting causal observation.
          final offstageDraftCountAtRevokedFrame = find
              .text('synthetic draft erased during save', skipOffstage: false)
              .evaluate()
              .length;
          trace.mark('offstage-privacy-observation', {
            'old_draft_count': offstageDraftCountAtRevokedFrame,
            'expectation_passed': offstageDraftCountAtRevokedFrame == 0,
            'assertion_deferred_to_test_end': true,
          });
          addTearDown(() {
            expect(
              offstageDraftCountAtRevokedFrame,
              0,
              reason:
                  'Original privacy check: no offstage old draft at the '
                  'first revoked frame, before gated IO release',
            );
          });
          expect(fixture.repo.moodWrites, 1);
          trace.at('settings-release-old-io');
          gate.release.complete();
          await _until(
            tester,
            () => find.text(l10n.brainSettingsResetDone).evaluate().isNotEmpty,
            reason: 'Actual settings reset callback must report erasure done',
          );
          trace.mark('actual-reset-done-visible');
          expect(oldSession.isCurrent, isFalse);
          trace.at('settings-return-to-mood');
          var firstReturnedVisibleFrameObserved = false;
          void observeFirstReturnedVisibleFrame() {
            if (firstReturnedVisibleFrameObserved ||
                _journal.evaluate().isEmpty) {
              return;
            }
            firstReturnedVisibleFrameObserved = true;
            trace.mark('first-returned-visible-frame', {
              'journal': _text(tester, _journal),
              'gratitude': _text(tester, _gratitude),
              'old_onstage_draft_count': find
                  .text('synthetic draft erased during save')
                  .evaluate()
                  .length,
              'can_save': _canSave(tester),
            });
            expect(
              _text(tester, _journal),
              '',
              reason:
                  'Old private draft must be clear before first visible return',
            );
            expect(_text(tester, _gratitude), '');
            expect(
              find.text('synthetic draft erased during save'),
              findsNothing,
            );
          }

          navigator.pop();
          await tester.pump();
          observeFirstReturnedVisibleFrame();
          await _until(tester, () {
            observeFirstReturnedVisibleFrame();
            return firstReturnedVisibleFrameObserved &&
                _canSave(tester) &&
                find
                    .byType(BrainSettingsScreen, skipOffstage: false)
                    .evaluate()
                    .isEmpty;
          }, reason: 'Actual route returns through normal frames and real IO');
          expect(firstReturnedVisibleFrameObserved, isTrue);
        } else {
          trace.at('direct-erase-start');
          late Future<void> erase;
          await tester.runAsync(() async {
            erase = fixture.container
                .read(brainSessionProvider.notifier)
                .erase();
            trace.mark('erase-call-return');
            expect(oldSession.isCurrent, isFalse);
            erase = erase.then((_) => trace.mark('erase-future-complete'));
          });
          trace.at('revoked-frame');
          await tester.pump();
          expect(find.text('synthetic draft erased during save'), findsNothing);
          expect(fixture.repo.moodWrites, 1);
          trace.at('release-old-io');
          gate.release.complete();
          if (mode == 'await-erase') {
            // Preserve the original failing regression's erase await order.
            trace.at('await-erase-without-frames');
            await tester.runAsync(() => erase.timeout(_loadSafeIo));
          } else {
            // Observe the actual erase Future without blocking ordinary frames.
            var complete = false;
            final completion = erase.then((_) => complete = true);
            trace.at('erase-completion-with-normal-frames');
            await _until(
              tester,
              () => complete,
              reason: 'Actual erase Future must finish during normal frames',
            );
            await tester.runAsync(() => completion);
          }
        }

        trace.at('new-post-reset-ready');
        await _until(
          tester,
          () => _canSave(tester),
          reason: 'New post-reset state ready',
        );
        expect(_text(tester, _journal), '');
        expect(_text(tester, _gratitude), '');
        expect(await tester.runAsync(fixture.mood), isNull);
        expect(oldSession.isCurrent, isFalse);
        expect(
          fixture.repo.moodWrites,
          1,
          reason: 'Revoked pending save must never publish its old draft',
        );
        trace.at('new-post-reset-save');
        await _enter(tester, _journal, 'synthetic post-reset draft');
        await _tapSave(tester);
        await _waitSaved(tester);
        final saved = await tester.runAsync(fixture.mood);
        expect(saved!.data['note'], 'synthetic post-reset draft');
        expect(saved.data.containsKey('gratitude'), isFalse);
        expect(fixture.repo.moodWrites, 2);
        expect(tester.takeException(), isNull);
        trace.at('all-retained-data-checks-reached');
        trace.mark('privacy-assertion-status', {
          'deferred_snapshot_assertion_registered': mode == 'real-settings-ui',
          'qualification':
              'Await terminal result; reaching this marker is not PASS',
        });
      } finally {
        trace.at('fixture-teardown');
        try {
          if (active != null) {
            active.repo.releaseAll();
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.runAsync(active.close);
          }
        } finally {
          ScopeService.setCurrentUserId(null);
          trace.mark('fixture-closed');
          trace.active = false;
          FlutterError.onError = originalErrorHandler;
        }
      }
    }, timeout: const Timeout(Duration(minutes: 3)));
  }
}
