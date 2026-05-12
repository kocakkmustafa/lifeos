import 'package:lifeos/core/services/gemini_service.dart';
import 'package:lifeos/core/services/on_device_llm_service.dart';

/// Routes text-in / text-out LLM calls between Apple Foundation Models
/// (on-device, free, privacy-first) and Google Gemini (cloud, capable).
///
/// Strategy: prefer on-device when the user has opted in and iOS 26+ exposes
/// the framework. Falls back to Gemini transparently on any failure.
class LlmRouter {
  LlmRouter({OnDeviceLlmService? onDevice})
      : _onDevice = onDevice ?? OnDeviceLlmService();

  final OnDeviceLlmService _onDevice;

  /// Sends [prompt] to the best available LLM and returns the response.
  /// Returns `null` only when neither provider succeeds (offline + no
  /// Gemini key + no on-device support).
  Future<String?> analyze(String prompt) async {
    if (await _onDevice.shouldUseOnDevice()) {
      final local = await _onDevice.analyze(prompt);
      if (local != null && local.trim().isNotEmpty) return local;
    }
    try {
      return await GeminiService.analyzeAndProcess(prompt);
    } catch (_) {
      return null;
    }
  }
}
