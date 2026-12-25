// L2-064 (device desk 19, 12:55): a phone whose speech service never answers
// left the chat microphone silent for good: every wait on the system had no
// limit and the chat ignored further taps while a start was pending. Each
// wait on the system now has a short limit (the permission question none);
// when it runs out the start is over, the microphone is closed, a late answer
// changes nothing, and the next tap tries again.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/voice_story.dart';
import 'package:lifeos/features/story/voice_recorder_binding.dart';
import 'package:lifeos/features/z_raporu/domain/services/voice_recording_service.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// A speech service whose answers the test holds back.
class _Speech extends Fake implements SpeechToText {
  Completer<bool>? initReply;
  Completer<List<LocaleName>>? localeReply;
  Completer<void>? listenReply;
  bool initialized = false;
  bool listening = false;
  int cancels = 0;
  int initCalls = 0;
  bool permitted = true;

  @override
  Future<bool> get hasPermission async => permitted;

  @override
  bool get isAvailable => initialized;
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
    initCalls++;
    final r = initReply;
    final ok = r == null ? true : await r.future;
    initialized = initialized || ok;
    return ok;
  }

  @override
  Future<List<LocaleName>> locales() async {
    final r = localeReply;
    return r == null ? [LocaleName('en_US', 'English')] : await r.future;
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
    final r = listenReply;
    if (r != null) await r.future;
    listening = true;
  }

  @override
  Future<void> cancel() async {
    cancels++;
    listening = false;
  }
}

const _limit = Duration(milliseconds: 40);

void main() {
  late _Speech speech;
  late VoiceRecordingService service;
  late List<String> permissionAsks;

  setUp(() {
    speech = _Speech();
    permissionAsks = [];
    service = VoiceRecordingService(
      speechToText: speech,
      requestMicrophonePermission: () async {
        permissionAsks.add('mic');
        return true;
      },
      systemLimit: _limit,
    );
  });

  test('the service never starts: initialize gives up after the limit; a '
      'late yes is closed again; the next try asks again', () async {
    speech.initReply = Completer<bool>();
    expect(await service.initialize(), isFalse);
    // A late answer opens nothing that stays open.
    final before = speech.cancels;
    speech.initReply!.complete(true);
    await Future<void>.delayed(Duration.zero);
    expect(speech.cancels, greaterThan(before));
    // The next tap: tried again, and it works.
    speech.initReply = null;
    expect(await service.initialize(), isTrue);
    expect(speech.initCalls, 2);
    expect(permissionAsks, hasLength(2));
  });

  test(
    'the permission question has no limit: a slow yes still starts',
    () async {
      final answer = Completer<bool>();
      final slow = VoiceRecordingService(
        speechToText: speech,
        requestMicrophonePermission: () => answer.future,
        systemLimit: _limit,
      );
      final started = slow.initialize();
      await Future<void>.delayed(_limit * 3);
      answer.complete(true);
      expect(await started, isTrue);
    },
  );

  test('the speech question of the system (first use on iOS, asked inside '
      'initialize) has no limit either: a slow yes still starts', () async {
    speech.permitted = false;
    speech.initReply = Completer<bool>();
    final started = service.initialize();
    await Future<void>.delayed(_limit * 3);
    speech.initReply!.complete(true);
    expect(await started, isTrue);
    expect(speech.cancels, 0);
  });

  test('its languages never come: the start is over, nothing listens; the '
      'next tap tries again', () async {
    expect(await service.initialize(), isTrue);
    speech.localeReply = Completer<List<LocaleName>>();
    expect(
      await service.startListening(localeId: 'en-US'),
      SpeechListenResult.unavailable,
    );
    expect(speech.listening, isFalse);
    // Late languages change nothing.
    speech.localeReply!.complete([LocaleName('en_US', 'English')]);
    await Future<void>.delayed(Duration.zero);
    expect(speech.listening, isFalse);
    speech.localeReply = null;
    expect(
      await service.startListening(localeId: 'en-US'),
      SpeechListenResult.requested,
    );
  });

  test('the microphone does not open in time: the start is over, the '
      'microphone is closed, a late opening is closed at once', () async {
    expect(await service.initialize(), isTrue);
    speech.listenReply = Completer<void>();
    expect(
      await service.startListening(localeId: 'en-US'),
      SpeechListenResult.unavailable,
    );
    expect(speech.cancels, greaterThan(0));
    speech.listenReply!.complete();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(speech.listening, isFalse, reason: 'the late opening is closed');
    expect(service.isListening, isFalse);
    // The next tap starts a session of its own, which a late answer of the
    // old one does not close.
    speech.listenReply = null;
    expect(
      await service.startListening(localeId: 'en-US'),
      SpeechListenResult.requested,
    );
    expect(speech.listening, isTrue);
  });

  test('the chat recorder: a silent service gives a refusal within the '
      'limit (the chat says voice is not available), and the next tap '
      'tries again', () async {
    speech.initReply = Completer<bool>();
    final story = VoiceStory(
      recorder: PlatformVoiceRecorder(service),
      activeOwner: () => 'rev:1',
    );
    final watch = Stopwatch()..start();
    expect(await story.start('en-US'), VoiceStart.refused);
    expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
    speech.initReply = null;
    expect(await story.start('en-US'), VoiceStart.listening);
  });
}
