import 'package:flutter/foundation.dart';

/// On-device Gemma 4 E4B AI wrapper.
///
/// All AI calls go through this service. Never call flutter_gemma directly
/// from widgets or screens. Chain: GemmaService → UseCase → Provider → Widget.
///
/// Lazy init: model is loaded on first [generate] call, not at app startup.
class GemmaService {
  GemmaService._();
  static final instance = GemmaService._();

  bool _initialized = false;
  bool _loading = false;

  /// Initialize the Gemma model. Called lazily on first use.
  Future<void> init() async {
    if (_initialized || _loading) return;
    _loading = true;
    try {
      // TODO: Replace with real flutter_gemma init when model is available.
      // await FlutterGemmaPlugin.instance.init(
      //   maxTokens: 500,
      //   temperature: 0.7,
      //   topK: 40,
      // );
      _initialized = true;
      if (kDebugMode) debugPrint('[GemmaService] Model initialized');
    } catch (e) {
      if (kDebugMode) debugPrint('[GemmaService] Init failed: $e');
    } finally {
      _loading = false;
    }
  }

  /// Generate text from prompt. Max 2000 token input, 500 token output.
  ///
  /// Returns fallback text if model is not available.
  Future<String> generate(String prompt) async {
    try {
      if (!_initialized) await init();
      if (!_initialized) return _fallback();

      // TODO: Replace with real flutter_gemma generate
      // final response = await FlutterGemmaPlugin.instance.getResponse(
      //   prompt: prompt,
      // );
      // return response ?? _fallback();

      // Stub: return fallback until model is wired
      return _fallback();
    } catch (e) {
      if (kDebugMode) debugPrint('[GemmaService] Generate error: $e');
      return _fallback();
    }
  }

  String _fallback() =>
      'AI şu an kullanılamıyor. Verileriniz güvende — çevrimdışı modda devam edebilirsiniz.';

  /// Dispose model resources.
  Future<void> dispose() async {
    _initialized = false;
  }
}
