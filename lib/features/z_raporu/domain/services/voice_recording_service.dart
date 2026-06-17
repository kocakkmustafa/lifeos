import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:permission_handler/permission_handler.dart';

class VoiceRecordingService {
  final SpeechToText _speechToText = SpeechToText();
  String _lastTranscript = '';

  bool get isAvailable => _speechToText.isAvailable;
  bool get isListening => _speechToText.isListening;

  /// Initialize speech-to-text service and request microphone permissions
  Future<bool> initialize() async {
    try {
      // Request microphone permission
      final status = await Permission.microphone.request();
      if (!status.isGranted) {
        return false;
      }

      // Initialize speech-to-text
      final available = await _speechToText.initialize(
        onError: _onError,
        onStatus: _onStatus,
        debugLogging: false,
      );
      return available;
    } catch (e) {
      return false;
    }
  }

  /// Start listening to microphone input
  void startListening() {
    if (!_speechToText.isAvailable) return;

    _lastTranscript = '';
    _speechToText.listen(
      onResult: _onSpeechResult,
      // localeId moved into SpeechListenOptions in speech_to_text 7.4.
      listenOptions: SpeechListenOptions(localeId: 'tr-TR'),
    );
  }

  /// Stop listening and return transcript
  Future<String> stopListening() async {
    await _speechToText.stop();
    return _lastTranscript;
  }

  /// Cancel listening without saving transcript
  Future<void> cancel() async {
    await _speechToText.cancel();
    _lastTranscript = '';
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    _lastTranscript = result.recognizedWords;
  }

  void _onError(SpeechRecognitionError error) {
    // Handle errors silently
  }

  void _onStatus(String status) {
    // Handle status changes
  }

  Future<void> dispose() async {
    await _speechToText.stop();
  }
}
