// UNRUN candidate for test/features/brain/z_report_stop_race_test.dart.
// Requires zreport-stop-race-corrective.patch after native-speech-locale.patch.
// Tests the real ZReportScreen, BrainPrivacyBoundary and recording controls.
// Only provider I/O and the screen-owned speech construction seam are fake.
// No microphone, OS/provider or native cancellation is proven.
// LIFE-093: the phone has no AI model, so platform speech (initialize ->
// startListening) is the only start path and the old model-capability stage is
// gone. Designed cases: 4 speech-initialize race journeys + 8 other lifetime
// cases = 12.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';
import 'package:lifeos/features/brain/presentation/z_report_screen.dart';
import 'package:lifeos/features/z_raporu/domain/services/voice_recording_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/atoms.dart';

const _draft = 'SYNTHETIC_USER_DRAFT_KEEP';

class _PremiumAll extends PremiumService {
  const _PremiumAll();
  @override
  bool hasAccess(PremiumFeature feature) => true;
}

class _Audio implements AudioCaptureService {
  Completer<void>? startReply;
  Completer<void>? stopReply;
  Object? startError;
  Object? stopError;
  bool recording = false;
  int startCalls = 0;
  int stopCalls = 0;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<bool> isRecording() async => recording;

  @override
  Future<void> start() async {
    startCalls++;
    if (startReply != null) await startReply!.future;
    if (startError != null) throw startError!;
    recording = true;
  }

  @override
  Future<String?> stop() async {
    stopCalls++;
    if (stopReply != null) await stopReply!.future;
    if (stopError != null) throw stopError!;
    recording = false;
    return null; // No file path, native I/O or ingestion.
  }
}

// Deliberately does not enforce an attempt token itself. A stale screen call
// therefore becomes an observable startCalls failure, rather than being hidden
// by a helpful fake. Real VoiceRecordingService has its own separate tests.
class _Speech extends Fake implements VoiceRecordingService {
  final initializations = <Completer<bool>>[];
  final localeIds = <String>[];
  int stopCalls = 0;
  int disposeCalls = 0;

  @override
  Future<bool> initialize() {
    final reply = Completer<bool>();
    initializations.add(reply);
    return reply.future;
  }

  @override
  Future<SpeechListenResult> startListening({required String localeId}) async {
    localeIds.add(localeId);
    return SpeechListenResult.requested;
  }

  @override
  Future<String> stopListening() async {
    stopCalls++;
    return '';
  }

  @override
  Future<void> dispose() async {
    disposeCalls++;
  }
}

class _Fixture {
  final audio = _Audio();
  final speech = _Speech();
  final navigator = GlobalKey<NavigatorState>();
  late ProviderContainer container;
  late AppLocalizations labels;
  bool returned = false;

  Widget app() => ProviderScope(
    overrides: [
      audioCaptureServiceProvider.overrideWithValue(audio),
      premiumServiceProvider.overrideWithValue(const _PremiumAll()),
    ],
    child: MaterialApp(
      navigatorKey: navigator,
      theme: buildAppTheme(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: Text('Origin route')),
    ),
  );
}

Future<void> _pump(WidgetTester tester) async {
  // A recording pulse repeats; never use pumpAndSettle to drain its animation.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump();
}

Future<_Fixture> _mount(WidgetTester tester, [_Fixture? configured]) async {
  tester.view.physicalSize = const Size(1000, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final fixture = configured ?? _Fixture();
  await tester.pumpWidget(fixture.app());
  await tester.pump();
  await _push(tester, fixture);
  final context = tester.element(find.byType(ZReportScreen));
  fixture.labels = AppLocalizations.of(context)!;
  fixture.container = ProviderScope.containerOf(context);
  await tester.enterText(find.byType(TextField), _draft);
  await _pump(tester);
  expect(tester.takeException(), isNull);
  return fixture;
}

Future<void> _push(WidgetTester tester, _Fixture fixture) async {
  fixture.returned = false;
  unawaited(
    fixture.navigator.currentState!
        .push<void>(
          MaterialPageRoute<void>(
            builder: (_) => ZReportScreen(
              createVoiceRecordingService: () => fixture.speech,
            ),
          ),
        )
        .then<void>((_) {
          fixture.returned = true;
        }),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

Finder _button(String label) => find.widgetWithText(LifeButton, label);

Future<void> _start(WidgetTester tester, _Fixture fixture) async {
  await tester.tap(_button(fixture.labels.brainZReportStartRecording));
  await _pump(tester);
}

Future<void> _stop(WidgetTester tester, _Fixture fixture) async {
  await tester.tap(_button(fixture.labels.brainZReportStopRecording));
  await _pump(tester);
  expect(_button(fixture.labels.brainZReportStartRecording), findsOneWidget);
  expect(fixture.speech.stopCalls, greaterThanOrEqualTo(1));
  expect(
    tester.widget<TextField>(find.byType(TextField)).controller!.text,
    _draft,
  );
  expect(tester.takeException(), isNull);
}

Future<void> _close(WidgetTester tester, _Fixture fixture) async {
  fixture.navigator.currentState!.pop();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
  expect(find.byType(ZReportScreen), findsNothing);
  expect(find.text('Origin route').hitTestable(), findsOneWidget);
  expect(fixture.returned, isTrue);
  expect(tester.takeException(), isNull);
}

// Starts a recording and holds the screen's platform-speech initialize() reply,
// the only async stage left between "recording" and "listening" (LIFE-093).
Future<void> _holdInitialize(WidgetTester tester, _Fixture fixture) async {
  await _start(tester, fixture);
  expect(fixture.speech.initializations, hasLength(1));
  expect(fixture.speech.localeIds, isEmpty);
}

void _releaseOldInitialize(_Fixture fixture) {
  fixture.speech.initializations[0].complete(true);
}

void main() {
  testWidgets('late initialize after stop cannot start speech', (tester) async {
    final fixture = await _mount(tester);
    await _holdInitialize(tester, fixture);
    await _stop(tester, fixture);
    _releaseOldInitialize(fixture);
    await _pump(tester);
    expect(fixture.speech.localeIds, isEmpty);
    expect(fixture.speech.initializations, hasLength(1));
    expect(fixture.audio.recording, isFalse);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      _draft,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('old initialize cannot borrow a later recording attempt', (
    tester,
  ) async {
    final fixture = await _mount(tester);
    await _holdInitialize(tester, fixture);
    await _stop(tester, fixture);
    await _start(tester, fixture);
    expect(fixture.speech.initializations, hasLength(2));
    fixture.speech.initializations[1].complete(true);
    await _pump(tester);
    expect(fixture.speech.localeIds, ['en']);
    _releaseOldInitialize(fixture);
    await _pump(tester);
    expect(fixture.speech.localeIds, ['en']);
    expect(fixture.speech.initializations, hasLength(2));
    await _stop(tester, fixture);
  });

  testWidgets('route pop while initialize is held retires the old start', (
    tester,
  ) async {
    final fixture = await _mount(tester);
    await _holdInitialize(tester, fixture);
    await _close(tester, fixture);
    expect(fixture.speech.disposeCalls, 1);
    _releaseOldInitialize(fixture);
    await _pump(tester);
    expect(fixture.speech.localeIds, isEmpty);
    expect(fixture.audio.stopCalls, greaterThanOrEqualTo(1));
    expect(find.text(_draft), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Brain session revocation while initialize is held blocks the old start',
    (tester) async {
      final fixture = await _mount(tester);
      await _holdInitialize(tester, fixture);
      await fixture.container.read(brainSessionProvider.notifier).erase();
      await _pump(tester);
      _releaseOldInitialize(fixture);
      await _pump(tester);
      expect(fixture.speech.localeIds, isEmpty);
      expect(find.text(_draft), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'two real start callbacks before audio reply launch capture once',
    (tester) async {
      final configured = _Fixture();
      configured.audio.startReply = Completer<void>();
      final fixture = await _mount(tester, configured);
      final callback = tester
          .widget<LifeButton>(
            _button(fixture.labels.brainZReportStartRecording),
          )
          .onPressed!;
      // Deliberately reuse the real pre-frame callback to reproduce double taps.
      callback();
      callback();
      await _pump(tester);
      expect(fixture.audio.startCalls, 1);
      expect(fixture.speech.initializations, isEmpty);
      expect(
        tester
            .widget<LifeButton>(
              _button(fixture.labels.brainZReportStartRecording),
            )
            .onPressed,
        isNull,
      );
      expect(
        find.text(fixture.labels.brainZReportRecordingPulse),
        findsNothing,
      );
      fixture.audio.startReply!.complete();
      await _pump(tester);
      expect(fixture.speech.initializations, hasLength(1));
      fixture.speech.initializations[0].complete(true);
      await _pump(tester);
      expect(fixture.speech.localeIds, ['en']);
      await _stop(tester, fixture);
    },
  );

  for (final cleanupFails in [false, true]) {
    testWidgets(
      'route pop before audio start reply contains cleanup failure=$cleanupFails',
      (tester) async {
        final configured = _Fixture();
        configured.audio.startReply = Completer<void>();
        if (cleanupFails) {
          configured.audio.stopError = StateError('SYNTHETIC_CLEANUP_FAILURE');
        }
        final fixture = await _mount(tester, configured);
        await _start(tester, fixture);
        expect(fixture.audio.startCalls, 1);
        await _close(tester, fixture);
        fixture.audio.startReply!.complete();
        await _pump(tester);
        expect(fixture.speech.initializations, isEmpty);
        expect(fixture.speech.localeIds, isEmpty);
        expect(fixture.audio.stopCalls, greaterThanOrEqualTo(1));
        // The error case intentionally leaves the fake recording. Contained
        // callbacks/errors are not a claim that real native cleanup succeeded.
        expect(fixture.audio.recording, cleanupFails);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('audio start error releases the gate for an actual UI retry', (
    tester,
  ) async {
    final configured = _Fixture();
    configured.audio.startError = StateError('SYNTHETIC_START_FAILURE');
    final fixture = await _mount(tester, configured);
    await _start(tester, fixture);
    expect(fixture.audio.startCalls, 1);
    expect(fixture.speech.initializations, isEmpty);
    expect(find.text(fixture.labels.brainZReportMicFailed), findsOneWidget);
    expect(
      tester
          .widget<LifeButton>(
            _button(fixture.labels.brainZReportStartRecording),
          )
          .onPressed,
      isNotNull,
    );
    fixture.audio.startError = null;
    await _start(tester, fixture);
    expect(fixture.audio.startCalls, 2);
    expect(fixture.speech.initializations, hasLength(1));
    fixture.speech.initializations.single.complete(true);
    await _pump(tester);
    expect(fixture.speech.localeIds, ['en']);
    await _stop(tester, fixture);
  });

  testWidgets(
    'new screen waits until the old pending audio start and cleanup settle',
    (tester) async {
      final configured = _Fixture();
      configured.audio.startReply = Completer<void>();
      configured.audio.stopReply = Completer<void>();
      final fixture = await _mount(tester, configured);
      await _start(tester, fixture);
      await _close(tester, fixture);
      await _push(tester, fixture);
      await _start(tester, fixture);
      expect(fixture.audio.startCalls, 1);
      fixture.audio.startReply!.complete();
      await _pump(tester);
      expect(fixture.audio.stopCalls, 1);
      await _start(tester, fixture);
      expect(
        fixture.audio.startCalls,
        1,
        reason: 'Cleanup still owns the shared handle.',
      );
      fixture.audio.stopReply!.complete();
      await _pump(tester);
      fixture.audio.startReply = null;
      fixture.audio.stopReply = null;
      await tester.enterText(find.byType(TextField), _draft);
      await _start(tester, fixture);
      expect(fixture.audio.startCalls, 2);
      expect(fixture.audio.recording, isTrue);
      expect(
        fixture.audio.stopCalls,
        1,
        reason: 'Old cleanup cannot stop the new owner.',
      );
      expect(fixture.speech.initializations, hasLength(1));
      fixture.speech.initializations.single.complete(true);
      await _pump(tester);
      expect(fixture.speech.localeIds, ['en']);
      await _stop(tester, fixture);
      expect(fixture.audio.stopCalls, 2);
    },
  );

  testWidgets(
    'failed old cleanup retains ownership instead of stopping or starting a new owner',
    (tester) async {
      final configured = _Fixture();
      configured.audio.startReply = Completer<void>();
      configured.audio.stopError = StateError('SYNTHETIC_UNCERTAIN_CAPTURE');
      final fixture = await _mount(tester, configured);
      await _start(tester, fixture);
      await _close(tester, fixture);
      fixture.audio.startReply!.complete();
      await _pump(tester);
      expect(fixture.audio.recording, isTrue);
      await _push(tester, fixture);
      await _start(tester, fixture);
      expect(fixture.audio.startCalls, 1);
      expect(fixture.audio.stopCalls, 1);
      expect(fixture.speech.initializations, isEmpty);
      expect(fixture.speech.localeIds, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('route pop during user stop reuses the same pending audio stop', (
    tester,
  ) async {
    final fixture = await _mount(tester);
    await _start(tester, fixture);
    fixture.speech.initializations.single.complete(true);
    await _pump(tester);
    expect(fixture.speech.localeIds, ['en']);
    fixture.audio.stopReply = Completer<void>();
    await tester.tap(_button(fixture.labels.brainZReportStopRecording));
    await _pump(tester);
    expect(fixture.audio.stopCalls, 1);
    await _close(tester, fixture);
    expect(fixture.audio.stopCalls, 1);
    fixture.audio.stopReply!.complete();
    await _pump(tester);
    expect(fixture.audio.stopCalls, 1);
    // Only the pre-stop listen; the late stop/pop starts no second speech.
    expect(fixture.speech.localeIds, ['en']);
    expect(fixture.speech.initializations, hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'current recording initializes and starts the platform speech path',
    (tester) async {
      final fixture = await _mount(tester);
      await _start(tester, fixture);
      expect(fixture.speech.initializations, hasLength(1));
      expect(fixture.speech.localeIds, isEmpty);
      fixture.speech.initializations.single.complete(true);
      await _pump(tester);
      expect(fixture.speech.localeIds, ['en']);
      await _stop(tester, fixture);
    },
  );
}
