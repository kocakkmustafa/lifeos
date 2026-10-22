// UNRUN candidate for test/features/brain/z_report_stop_race_test.dart.
// Requires zreport-stop-race-corrective.patch after native-speech-locale.patch.
// Tests the real ZReportScreen, BrainPrivacyBoundary and recording controls.
// Only provider I/O and the screen-owned speech construction seam are fake.
// No microphone, OS/provider, native cancellation or model capability is proven.
// Designed cases: 8 model/init race journeys + 8 other lifetime cases = 16.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/brain/presentation/z_report_screen.dart';
import 'package:lifeos/features/z_raporu/domain/services/voice_recording_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/atoms.dart';

const _draft = 'SYNTHETIC_USER_DRAFT_KEEP';
const _nativeModel = AiModelInfo(
  modelId: 'synthetic-audio-model',
  tier: AiTier.full,
  downloaded: true,
  loaded: true,
  capabilities: {AiCapability.transcribe},
);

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
    return null; // No file/model transcribe path, native I/O or ingestion.
  }
}

class _Ai extends LocalAiServiceStub {
  final models = <Completer<AiModelInfo>>[];
  int transcribeCalls = 0;

  @override
  Future<AiModelInfo> activeModel() {
    final reply = Completer<AiModelInfo>();
    models.add(reply);
    return reply.future;
  }

  @override
  Future<String> transcribe(String audioPath, {String locale = 'tr-TR'}) async {
    transcribeCalls++;
    return '';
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
  final ai = _Ai();
  final speech = _Speech();
  final navigator = GlobalKey<NavigatorState>();
  late ProviderContainer container;
  late AppLocalizations labels;
  bool returned = false;

  Widget app() => ProviderScope(
    overrides: [
      audioCaptureServiceProvider.overrideWithValue(audio),
      localAiServiceProvider.overrideWithValue(ai),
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

Future<void> _holdAt(
  WidgetTester tester,
  _Fixture fixture,
  String stage,
) async {
  await _start(tester, fixture);
  expect(fixture.ai.models, hasLength(1));
  if (stage == 'initialize') {
    fixture.ai.models[0].complete(AiModelInfo.none);
    await _pump(tester);
    expect(fixture.speech.initializations, hasLength(1));
  }
  expect(fixture.speech.localeIds, isEmpty);
}

void _releaseOld(_Fixture fixture, String stage) {
  if (stage == 'model') {
    fixture.ai.models[0].complete(AiModelInfo.none);
  } else {
    fixture.speech.initializations[0].complete(true);
  }
}

void main() {
  for (final stage in ['model', 'initialize']) {
    testWidgets('late $stage after stop cannot start speech', (tester) async {
      final fixture = await _mount(tester);
      await _holdAt(tester, fixture, stage);
      await _stop(tester, fixture);
      _releaseOld(fixture, stage);
      await _pump(tester);
      expect(fixture.speech.localeIds, isEmpty);
      expect(
        fixture.speech.initializations,
        hasLength(stage == 'model' ? 0 : 1),
      );
      expect(fixture.audio.recording, isFalse);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        _draft,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('old $stage cannot borrow a later recording attempt', (
      tester,
    ) async {
      final fixture = await _mount(tester);
      await _holdAt(tester, fixture, stage);
      await _stop(tester, fixture);
      await _start(tester, fixture);
      expect(fixture.ai.models, hasLength(2));
      fixture.ai.models[1].complete(AiModelInfo.none);
      await _pump(tester);
      final currentIndex = stage == 'model' ? 0 : 1;
      expect(fixture.speech.initializations, hasLength(currentIndex + 1));
      fixture.speech.initializations[currentIndex].complete(true);
      await _pump(tester);
      expect(fixture.speech.localeIds, ['en']);
      _releaseOld(fixture, stage);
      await _pump(tester);
      expect(fixture.speech.localeIds, ['en']);
      expect(fixture.speech.initializations, hasLength(currentIndex + 1));
      await _stop(tester, fixture);
    });

    testWidgets('route pop while $stage is held retires the old start', (
      tester,
    ) async {
      final fixture = await _mount(tester);
      await _holdAt(tester, fixture, stage);
      await _close(tester, fixture);
      expect(fixture.speech.disposeCalls, 1);
      _releaseOld(fixture, stage);
      await _pump(tester);
      expect(fixture.speech.localeIds, isEmpty);
      expect(fixture.audio.stopCalls, greaterThanOrEqualTo(1));
      expect(find.text(_draft), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'Brain session revocation while $stage is held blocks the old start',
      (tester) async {
        final fixture = await _mount(tester);
        await _holdAt(tester, fixture, stage);
        await fixture.container.read(brainSessionProvider.notifier).erase();
        await _pump(tester);
        _releaseOld(fixture, stage);
        await _pump(tester);
        expect(fixture.speech.localeIds, isEmpty);
        expect(find.text(_draft), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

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
      expect(fixture.ai.models, isEmpty);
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
      expect(fixture.ai.models, hasLength(1));
      fixture.ai.models[0].complete(_nativeModel);
      await _pump(tester);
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
        expect(fixture.ai.models, isEmpty);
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
    expect(fixture.ai.models, isEmpty);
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
    fixture.ai.models.single.complete(_nativeModel);
    await _pump(tester);
    expect(fixture.speech.initializations, isEmpty);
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
      expect(fixture.ai.models, hasLength(1));
      fixture.ai.models.single.complete(_nativeModel);
      await _pump(tester);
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
      expect(fixture.ai.models, isEmpty);
      expect(fixture.speech.localeIds, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('route pop during user stop reuses the same pending audio stop', (
    tester,
  ) async {
    final fixture = await _mount(tester);
    await _start(tester, fixture);
    fixture.ai.models.single.complete(_nativeModel);
    await _pump(tester);
    fixture.audio.stopReply = Completer<void>();
    await tester.tap(_button(fixture.labels.brainZReportStopRecording));
    await _pump(tester);
    expect(fixture.audio.stopCalls, 1);
    await _close(tester, fixture);
    expect(fixture.audio.stopCalls, 1);
    fixture.audio.stopReply!.complete();
    await _pump(tester);
    expect(fixture.audio.stopCalls, 1);
    expect(fixture.speech.localeIds, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'current non-native model initializes and starts the real screen fallback path',
    (tester) async {
      final fixture = await _mount(tester);
      await _start(tester, fixture);
      fixture.ai.models.single.complete(AiModelInfo.none);
      await _pump(tester);
      expect(fixture.speech.initializations, hasLength(1));
      fixture.speech.initializations.single.complete(true);
      await _pump(tester);
      expect(fixture.speech.localeIds, ['en']);
      await _stop(tester, fixture);
      expect(fixture.ai.transcribeCalls, 0);
    },
  );
}
