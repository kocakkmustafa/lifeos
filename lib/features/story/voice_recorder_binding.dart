/// L2-064 — the platform microphone as a [VoiceRecorder]: permission and
/// recognition through the chat's existing voice service.
library;

import 'package:lifeos/application/story/voice_story.dart';
import 'package:lifeos/features/z_raporu/domain/services/voice_recording_service.dart';

class PlatformVoiceRecorder implements VoiceRecorder {
  PlatformVoiceRecorder([VoiceRecordingService? service])
    : _service = service ?? VoiceRecordingService();
  final VoiceRecordingService _service;

  @override
  Future<bool> start(String localeId) async =>
      await _service.initialize() &&
      await _service.startListening(localeId: localeId) ==
          SpeechListenResult.requested;

  @override
  Future<String> stop() => _service.stopListening();

  @override
  Future<void> cancel() => _service.cancel();
}
