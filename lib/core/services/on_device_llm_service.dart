import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/hive_service.dart';

/// Bridges Flutter to Apple's Foundation Models framework (iOS 26+).
///
/// Capabilities mirror Gemini's text-in / text-out contract so the rest of
/// LifeOS can swap providers behind the [LlmRouter] without changes:
///
///   * `isSupported()`  → device & OS supports on-device LLM
///   * `analyze(prompt)` → blocking call returning the model's response
///
/// On any platform that doesn't expose the channel — Android, macOS < 14,
/// iOS < 26, or a release where the FoundationModels framework isn't
/// available — methods return safe defaults so callers can fall back to
/// the cloud (Gemini) provider.
class OnDeviceLlmService {
  static const _channel = MethodChannel('lifeos.ondevice.llm');

  /// Persisted opt-in flag — Settings toggle that controls whether the app
  /// prefers on-device inference (privacy-first, zero cost) over Gemini.
  static const _userOptInKey = 'on_device_llm_opt_in';

  /// `true` when the platform-channel reports that an on-device LLM is
  /// available *right now*. Cached after the first call to keep checks O(1).
  Future<bool> isSupported() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return false;
    if (_cachedSupport != null) return _cachedSupport!;
    try {
      final supported = await _channel.invokeMethod<bool>('isSupported');
      _cachedSupport = supported ?? false;
      return _cachedSupport!;
    } on MissingPluginException {
      _cachedSupport = false;
      return false;
    } on PlatformException {
      _cachedSupport = false;
      return false;
    }
  }

  bool? _cachedSupport;

  /// Whether the user has explicitly opted in to on-device inference.
  /// Default: opt-in if supported (privacy-first default).
  bool isOptedIn() {
    final raw = HiveService.readSecureSetting(_userOptInKey);
    if (raw is bool) return raw;
    return true;
  }

  /// Toggle the user's opt-in preference.
  Future<void> setOptedIn(bool value) async {
    await HiveService.writeSecureSetting(_userOptInKey, value);
  }

  /// True iff the device supports on-device inference AND the user is opted in.
  Future<bool> shouldUseOnDevice() async {
    if (!isOptedIn()) return false;
    return isSupported();
  }

  /// Sends [prompt] to the on-device model. Returns `null` when the device
  /// does not support it or the channel errors. Callers MUST handle null
  /// (e.g. fall back to Gemini).
  Future<String?> analyze(String prompt) async {
    if (prompt.trim().isEmpty) return null;
    if (defaultTargetPlatform != TargetPlatform.iOS) return null;
    try {
      final result = await _channel.invokeMethod<String>('analyze', {
        'prompt': prompt,
      });
      return result;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Reset the cached support flag — useful in tests or after iOS upgrades.
  void invalidateSupportCache() {
    _cachedSupport = null;
  }
}

// ── Riverpod surface ─────────────────────────────────────────────────

final onDeviceLlmServiceProvider = Provider<OnDeviceLlmService>((_) {
  return OnDeviceLlmService();
});

/// Async future that resolves to whether on-device inference is usable now
/// (supported + opted in).
final onDeviceLlmAvailableProvider = FutureProvider<bool>((ref) {
  return ref.read(onDeviceLlmServiceProvider).shouldUseOnDevice();
});
