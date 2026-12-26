import 'dart:async';

import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:lifeos/features/z_raporu/domain/services/speech_locale_resolver.dart';

/// `requested` means the SDK listen Future returned without throwing. The SDK
/// does not expose its native boolean result through this Future; it is not
/// proof that recognition, on-device processing or transcription succeeded.
enum SpeechListenResult { requested, unavailable }

class VoiceRecordingService {
  VoiceRecordingService({
    SpeechToText? speechToText,
    Future<bool> Function()? requestMicrophonePermission,
    this.systemLimit = defaultSystemLimit,
  }) : _speechToText = speechToText ?? SpeechToText(),
       _requestMicrophonePermission =
           requestMicrophonePermission ?? _requestMicrophone;

  /// L2-064: how long one wait on the phone's speech service may take
  /// (starting it, its languages, opening the microphone). The permission
  /// question is the person's and has no limit.
  static const defaultSystemLimit = Duration(seconds: 4);

  /// See [defaultSystemLimit]. When it runs out the start is over, the
  /// microphone is closed, and a late answer changes nothing; the next tap
  /// tries again.
  final Duration systemLimit;

  final SpeechToText _speechToText;
  final Future<bool> Function() _requestMicrophonePermission;
  String _lastTranscript = '';
  bool _disposed = false;
  bool _startPending = false;
  bool _sessionRequested = false;
  int _epoch = 0;

  bool get isAvailable => !_disposed && _speechToText.isAvailable;
  bool get isListening => !_disposed && _speechToText.isListening;

  static Future<bool> _requestMicrophone() async =>
      (await Permission.microphone.request()).isGranted;

  /// Initialize the OS recognition service. Its locale/network/model support
  /// belongs to the OS/provider; it does not establish LocalAi capabilities.
  Future<bool> initialize() async {
    if (_disposed) return false;
    try {
      if (!await _requestMicrophonePermission() || _disposed) return false;
      // Without the speech permission (first use on iOS) initialize shows
      // the system's question: the person's time has no limit. A failed
      // check counts as given (the limit applies).
      var permitted = true;
      try {
        permitted = await _speechToText.hasPermission.timeout(systemLimit);
      } on TimeoutException {
        return false;
      } catch (_) {}
      if (_disposed) return false;
      final epoch = _epoch;
      final asked = _speechToText.initialize(
        onError: _onError,
        onStatus: _onStatus,
        debugLogging: false,
      );
      final bool available;
      try {
        available = permitted ? await asked.timeout(systemLimit) : await asked;
      } on TimeoutException {
        // The service never answered: no voice now. A late yes closes again.
        unawaited(_closeIfLate(asked, ++_epoch));
        return false;
      }
      if (_disposed || epoch != _epoch) {
        if (available) await _speechToText.cancel();
        return false;
      }
      return available;
    } catch (_) {
      return false;
    }
  }

  /// Prefer the exact app language tag, then a real same-language SDK locale.
  /// Unsupported/error paths never listen with a system default or another
  /// language. They return unavailable without changing the caller's text.
  Future<SpeechListenResult> startListening({required String localeId}) async {
    if (!isAvailable || _startPending || _sessionRequested) {
      return SpeechListenResult.unavailable;
    }
    final epoch = _epoch;
    _startPending = true;
    try {
      final locales = await _speechToText.locales().timeout(systemLimit);
      if (_disposed || epoch != _epoch) return SpeechListenResult.unavailable;
      final selected = resolveSpeechLocale(
        localeId,
        locales.map((locale) => locale.localeId),
      );
      if (selected == null) return SpeechListenResult.unavailable;

      // Reset only once a real locale has been selected, before accepting this
      // session's callbacks. Manual text lives in the screen and is untouched.
      _lastTranscript = '';
      _sessionRequested = true;
      final opened = _speechToText.listen(
        onResult: (result) {
          if (!_disposed && epoch == _epoch && _sessionRequested) {
            _onSpeechResult(result);
          }
        },
        listenOptions: SpeechListenOptions(localeId: selected),
      );
      try {
        await opened.timeout(systemLimit);
      } on TimeoutException {
        // The microphone did not open in time: this start is over; a late
        // opening is closed at once (see [_closeIfLate]).
        _sessionRequested = false;
        _lastTranscript = '';
        unawaited(_closeIfLate(opened, ++_epoch));
        await _quietCancel();
        return SpeechListenResult.unavailable;
      }
      if (_disposed || epoch != _epoch) {
        // A stop/cancel/dispose can finish while the SDK listen Future is
        // pending. No new start is admitted until this one has settled.
        await _speechToText.cancel();
        return SpeechListenResult.unavailable;
      }
      return SpeechListenResult.requested;
    } catch (_) {
      if (epoch == _epoch) {
        final hadRequest = _sessionRequested;
        _sessionRequested = false;
        _lastTranscript = '';
        if (hadRequest) {
          try {
            await _speechToText.cancel();
          } catch (_) {
            // Keep recognition unavailable if even provider cleanup fails.
          }
        }
      }
      return SpeechListenResult.unavailable;
    } finally {
      _startPending = false;
    }
  }

  /// A system answer that came after its limit: whatever it opened is
  /// closed, unless a newer start (the next tap) runs meanwhile; it changes
  /// nothing else.
  Future<void> _closeIfLate(Future<Object?> late, int epoch) async {
    try {
      await late;
    } catch (_) {
      return;
    }
    if (epoch == _epoch && !_sessionRequested && !_startPending) {
      await _quietCancel();
    }
  }

  Future<void> _quietCancel() async {
    try {
      await _speechToText.cancel();
    } catch (_) {
      // Recognition stays unavailable; nothing to tell beyond that.
    }
  }

  Future<String> stopListening() async {
    if (!_sessionRequested) {
      // Also invalidate an in-flight locales() query; it must not open the
      // microphone after the user already stopped or left the screen.
      _epoch++;
      return '';
    }
    final epoch = _epoch;
    try {
      await _speechToText.stop();
      // A cancel or a newer session while the SDK stopped: these words are
      // not this stop's any more.
      return epoch == _epoch ? _lastTranscript : '';
    } finally {
      // Only the session this stop belongs to is closed; a newer one that
      // started meanwhile keeps its state.
      if (epoch == _epoch) {
        _sessionRequested = false;
        _epoch++;
      }
    }
  }

  Future<void> cancel() async {
    _epoch++;
    _sessionRequested = false;
    _lastTranscript = '';
    if (_speechToText.isAvailable) await _speechToText.cancel();
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    _lastTranscript = result.recognizedWords;
  }

  void _onError(SpeechRecognitionError error) {
    // Locale selection is not proof of provider readiness; callers retain
    // manual entry if recognition yields no text. Do not log speech/errors.
  }

  void _onStatus(String status) {}

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    try {
      await cancel();
    } catch (_) {
      // Local state is retired and callbacks stay gated. A provider cleanup
      // failure does not prove native capture stopped; never log its contents.
    }
  }
}
