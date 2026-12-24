// UNRUN candidate. Exercises the real VoiceRecordingService with a mocked
// SpeechToText interface and permission function. No microphone/platform,
// receipt, provider, network, LocalAi model or physical-device proof exists.
// Mock signatures mirror cached speech_to_text 7.4.0 (pubspec.lock).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'package:lifeos/features/z_raporu/domain/services/voice_recording_service.dart';

class _Speech extends Fake implements SpeechToText {
  bool available = true;
  bool listening = false;
  bool initializes = true;
  int initializeCalls = 0;
  int localeCalls = 0;
  int stopCalls = 0;
  int cancelCalls = 0;
  List<LocaleName> offered = [LocaleName('en_US', 'Synthetic English')];
  Completer<List<LocaleName>>? localeReply;
  Completer<void>? listenReply;
  final listenEntered = Completer<void>();
  String? finalWordsOnStop;
  Completer<void>? stopReply;
  Object? localeError;
  Object? listenError;
  Object? cancelError;
  final options = <SpeechListenOptions>[];
  final callbacks = <SpeechResultListener>[];

  @override
  bool get isAvailable => available;

  @override
  bool get isListening => listening;

  @override
  Future<bool> initialize({
    SpeechErrorListener? onError,
    SpeechStatusListener? onStatus,
    debugLogging = false,
    Duration finalTimeout = SpeechToText.defaultFinalTimeout,
    List<SpeechConfigOption>? options,
  }) async {
    initializeCalls++;
    return initializes;
  }

  @override
  Future<List<LocaleName>> locales() async {
    localeCalls++;
    if (localeError != null) throw localeError!;
    return localeReply == null ? offered : await localeReply!.future;
  }

  @override
  Future<dynamic> listen({
    SpeechResultListener? onResult,
    Duration? listenFor,
    Duration? pauseFor,
    String? localeId,
    SpeechSoundLevelChange? onSoundLevelChange,
    cancelOnError = false,
    partialResults = true,
    onDevice = false,
    ListenMode listenMode = ListenMode.confirmation,
    sampleRate = 0,
    SpeechListenOptions? listenOptions,
  }) async {
    expect(localeId, isNull, reason: 'Use the current listenOptions API.');
    expect(listenOptions, isNotNull);
    options.add(listenOptions!);
    callbacks.add(onResult!);
    if (!listenEntered.isCompleted) listenEntered.complete();
    if (listenError != null) throw listenError!;
    if (listenReply != null) await listenReply!.future;
    listening = true;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    if (stopReply != null) await stopReply!.future;
    if (finalWordsOnStop != null) emit(callbacks.length - 1, finalWordsOnStop!);
    listening = false;
  }

  @override
  Future<void> cancel() async {
    cancelCalls++;
    if (cancelError != null) throw cancelError!;
    listening = false;
  }

  void emit(int session, String words) {
    callbacks[session](
      SpeechRecognitionResult([SpeechRecognitionWords(words, null, 1)], 2),
    );
  }
}

VoiceRecordingService _service(_Speech speech) => VoiceRecordingService(
  speechToText: speech,
  requestMicrophonePermission: () async => true,
);

void main() {
  test('L2-064: a stop that ends after a cancel and a new start leaves the '
      'new session open and gives no words', () async {
    final speech = _Speech()..stopReply = Completer<void>();
    final service = _service(speech);
    await service.startListening(localeId: 'en');
    speech.emit(0, 'old synthetic words');
    final oldStop = service.stopListening();
    await service.cancel();
    expect(
      await service.startListening(localeId: 'en'),
      SpeechListenResult.requested,
    );
    speech.stopReply!.complete();
    expect(await oldStop, isEmpty);
    speech.stopReply = null;
    speech.emit(1, 'new synthetic words');
    expect(await service.stopListening(), 'new synthetic words');
  });

  test('permission denial does not initialize the speech SDK', () async {
    final speech = _Speech();
    final service = VoiceRecordingService(
      speechToText: speech,
      requestMicrophonePermission: () async => false,
    );
    expect(await service.initialize(), isFalse);
    expect(speech.initializeCalls, 0);
    expect(speech.options, isEmpty);
  });

  test('permission failure remains unavailable without an SDK call', () async {
    final speech = _Speech();
    final service = VoiceRecordingService(
      speechToText: speech,
      requestMicrophonePermission: () async => throw StateError('synthetic'),
    );
    expect(await service.initialize(), isFalse);
    expect(speech.initializeCalls, 0);
  });

  test('SDK unavailable does not query locales or listen', () async {
    final speech = _Speech()..available = false;
    final service = _service(speech);
    expect(
      await service.startListening(localeId: 'en'),
      SpeechListenResult.unavailable,
    );
    expect(speech.localeCalls, 0);
    expect(speech.options, isEmpty);
  });

  test('SDK initialization failure remains observable as false', () async {
    final speech = _Speech()..initializes = false;
    final service = _service(speech);
    expect(await service.initialize(), isFalse);
    expect(speech.initializeCalls, 1);
  });

  const selections = <String, String>{
    'tr': 'tr_TR',
    'en': 'en_US',
    'es-419': 'es_MX',
    'pt-BR': 'pt_BR',
    'de': 'de_DE',
    'fr': 'fr_FR',
    'ja': 'ja_JP',
    'ar': 'ar_SA',
  };
  for (final entry in selections.entries) {
    test(
      '${entry.key} wrapper forwards advertised ID through listenOptions',
      () async {
        final speech = _Speech()
          ..offered = selections.values
              .map((id) => LocaleName(id, 'Synthetic $id'))
              .toList();
        final service = _service(speech);
        expect(
          await service.startListening(localeId: entry.key),
          SpeechListenResult.requested,
        );
        expect(speech.localeCalls, 1);
        expect(speech.options.single.localeId, entry.value);
        // Default recognition transport has not been silently changed by a
        // locale patch. This assertion is NOT an offline/privacy guarantee.
        expect(speech.options.single.onDevice, isFalse);
        speech.emit(0, 'synthetic transcript ${entry.key}');
        expect(
          await service.stopListening(),
          'synthetic transcript ${entry.key}',
        );
        expect(speech.stopCalls, 1);
      },
    );
  }

  test(
    'exact advertised variant beats the first same-language variant',
    () async {
      final speech = _Speech()
        ..offered = [
          LocaleName('pt_PT', 'First'),
          LocaleName('pt_BR', 'Exact'),
        ];
      final service = _service(speech);
      expect(
        await service.startListening(localeId: 'pt-BR'),
        SpeechListenResult.requested,
      );
      expect(speech.options.single.localeId, 'pt_BR');
      await service.cancel();
    },
  );

  test(
    'unsupported language returns empty without injecting a prior transcript',
    () async {
      final speech = _Speech()
        ..offered = [LocaleName('tr_TR', 'Synthetic Turkish')];
      final service = _service(speech);
      expect(
        await service.startListening(localeId: 'tr'),
        SpeechListenResult.requested,
      );
      speech.emit(0, 'previous voice text');
      expect(await service.stopListening(), 'previous voice text');
      speech.offered = [LocaleName('en_US', 'Synthetic English')];
      expect(
        await service.startListening(localeId: 'ja'),
        SpeechListenResult.unavailable,
      );
      final fallback = await service.stopListening();
      expect(fallback, isEmpty);
      expect(speech.options, hasLength(1));
      expect(speech.stopCalls, 1);
    },
  );

  test(
    'empty native locale list never invokes listen with a default',
    () async {
      final speech = _Speech()..offered = [];
      final service = _service(speech);
      expect(
        await service.startListening(localeId: 'de'),
        SpeechListenResult.unavailable,
      );
      expect(speech.options, isEmpty);
      expect(await service.stopListening(), isEmpty);
    },
  );

  test('locale query exception is unavailable and never listens', () async {
    final speech = _Speech()
      ..localeError = StateError('synthetic provider failure');
    final service = _service(speech);
    expect(
      await service.startListening(localeId: 'ar'),
      SpeechListenResult.unavailable,
    );
    expect(speech.options, isEmpty);
  });

  test(
    'awaited SDK listen error is contained and the request is cancelled',
    () async {
      final speech = _Speech()
        ..listenError = StateError('synthetic listen failure');
      final service = _service(speech);
      expect(
        await service.startListening(localeId: 'en'),
        SpeechListenResult.unavailable,
      );
      expect(speech.options, hasLength(1));
      expect(speech.cancelCalls, 1);
      expect(await service.stopListening(), isEmpty);
    },
  );

  test(
    'concurrent start does not query twice or replace the pending request',
    () async {
      final speech = _Speech()..localeReply = Completer<List<LocaleName>>();
      final service = _service(speech);
      final first = service.startListening(localeId: 'en');
      expect(
        await service.startListening(localeId: 'tr'),
        SpeechListenResult.unavailable,
      );
      expect(speech.localeCalls, 1);
      speech.localeReply!.complete([LocaleName('en_US', 'Synthetic English')]);
      expect(await first, SpeechListenResult.requested);
      expect(speech.options.single.localeId, 'en_US');
      await service.cancel();
    },
  );

  for (final action in ['stop', 'cancel', 'dispose']) {
    test('$action while locales are pending prevents a late listen', () async {
      final speech = _Speech()..localeReply = Completer<List<LocaleName>>();
      final service = _service(speech);
      final start = service.startListening(localeId: 'en');
      if (action == 'stop') {
        expect(await service.stopListening(), isEmpty);
      } else if (action == 'cancel') {
        await service.cancel();
      } else {
        await service.dispose();
        expect(await service.initialize(), isFalse);
      }
      speech.localeReply!.complete([LocaleName('en_US', 'Synthetic English')]);
      expect(await start, SpeechListenResult.unavailable);
      expect(speech.options, isEmpty);
      expect(await service.stopListening(), isEmpty);
    });
  }

  test(
    'stop while listen is pending cancels the late native request',
    () async {
      final speech = _Speech()..listenReply = Completer<void>();
      final service = _service(speech);
      final start = service.startListening(localeId: 'en');
      await speech.listenEntered.future;
      expect(speech.options, hasLength(1));
      expect(await service.stopListening(), isEmpty);
      speech.listenReply!.complete();
      expect(await start, SpeechListenResult.unavailable);
      expect(speech.cancelCalls, 1);
      expect(speech.listening, isFalse);
    },
  );

  test(
    'old-session results cannot replace text in a later locale session',
    () async {
      final speech = _Speech();
      final service = _service(speech);
      await service.startListening(localeId: 'en');
      await service.cancel();
      speech.offered = [LocaleName('ja_JP', 'Synthetic Japanese')];
      await service.startListening(localeId: 'ja');
      speech.emit(1, 'current synthetic text');
      speech.emit(0, 'stale synthetic text');
      expect(await service.stopListening(), 'current synthetic text');
    },
  );

  test(
    'final callback during SDK stop is included before retiring the session',
    () async {
      final speech = _Speech()..finalWordsOnStop = 'final synthetic words';
      final service = _service(speech);
      await service.startListening(localeId: 'en');
      speech.emit(0, 'partial synthetic words');
      expect(await service.stopListening(), 'final synthetic words');
      speech.emit(0, 'late retired words');
      expect(await service.stopListening(), isEmpty);
    },
  );

  test(
    'disposed service never starts a new query or accepts old results',
    () async {
      final speech = _Speech();
      final service = _service(speech);
      await service.startListening(localeId: 'en');
      await service.dispose();
      speech.emit(0, 'late disposed text');
      expect(
        await service.startListening(localeId: 'en'),
        SpeechListenResult.unavailable,
      );
      expect(await service.stopListening(), isEmpty);
      expect(speech.localeCalls, 1);
      expect(service.isListening, isFalse);
      expect(service.isAvailable, isFalse);
    },
  );

  test(
    'dispose contains provider cancel failure without claiming native cancellation',
    () async {
      final speech = _Speech();
      final service = _service(speech);
      await service.startListening(localeId: 'en');
      expect(speech.listening, isTrue);
      speech.cancelError = StateError('SYNTHETIC_PRIVATE_CANCEL_DIAGNOSTIC');
      await expectLater(service.dispose(), completes);
      expect(speech.cancelCalls, 1);
      // The fake deliberately remains listening when cancellation throws. Local
      // disposal and ignored callbacks must not be presented as native cleanup.
      expect(speech.listening, isTrue);
      speech.emit(0, 'late cleanup-failure text');
      expect(await service.stopListening(), isEmpty);
      expect(
        await service.startListening(localeId: 'en'),
        SpeechListenResult.unavailable,
      );
      expect(await service.initialize(), isFalse);
      await expectLater(service.dispose(), completes);
      expect(speech.cancelCalls, 1);
    },
  );
}
