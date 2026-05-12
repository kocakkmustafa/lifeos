import Flutter
import Foundation

#if canImport(FoundationModels)
import FoundationModels
#endif

/// Bridges Flutter's `OnDeviceLlmService` to Apple's Foundation Models
/// framework when running on iOS 26 or later. On unsupported platforms or
/// when the framework isn't available the methods return
/// `not_supported` and the Dart layer falls back to Gemini cloud calls.
///
/// Two method calls are exposed:
///   * `isSupported` → Bool
///   * `analyze(prompt: String)` → String
class OnDeviceLlmBridge: NSObject {
  private static let channelName = "lifeos.ondevice.llm"

  static func register(with registry: FlutterPluginRegistry) {
    let messenger = registry.registrar(forPlugin: "OnDeviceLlmBridge")?.messenger()
    guard let messenger = messenger else { return }
    let channel = FlutterMethodChannel(
      name: channelName,
      binaryMessenger: messenger
    )
    let instance = OnDeviceLlmBridge()
    channel.setMethodCallHandler { call, result in
      instance.handle(call, result: result)
    }
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isSupported":
      result(isSupported())
    case "analyze":
      guard let args = call.arguments as? [String: Any],
            let prompt = args["prompt"] as? String else {
        result(FlutterError(
          code: "invalid_arguments",
          message: "Missing 'prompt' string",
          details: nil
        ))
        return
      }
      Task {
        do {
          let text = try await self.analyze(prompt: prompt)
          DispatchQueue.main.async { result(text) }
        } catch {
          DispatchQueue.main.async {
            result(FlutterError(
              code: "on_device_llm_failed",
              message: error.localizedDescription,
              details: nil
            ))
          }
        }
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func isSupported() -> Bool {
    #if canImport(FoundationModels)
      if #available(iOS 26.0, macOS 14.0, *) {
        return SystemLanguageModel.default.availability == .available
      }
    #endif
    return false
  }

  private func analyze(prompt: String) async throws -> String {
    #if canImport(FoundationModels)
      if #available(iOS 26.0, macOS 14.0, *) {
        let session = LanguageModelSession()
        let response = try await session.respond(to: prompt)
        return response.content
      }
    #endif
    throw NSError(
      domain: "OnDeviceLlmBridge",
      code: -1,
      userInfo: [NSLocalizedDescriptionKey: "On-device LLM not supported."]
    )
  }
}
