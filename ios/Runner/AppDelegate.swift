import Flutter
import UIKit
import Vision

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    OnDeviceLlmBridge.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "AuroraAccessibilityBridge") {
      AuroraAccessibilityBridge.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ReceiptOcrBridge") {
      ReceiptOcrBridge.register(with: registrar)
    }
  }
}

private final class AuroraAccessibilityBridge: NSObject, FlutterPlugin {
  private var channel: FlutterMethodChannel?

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "lifeos.accessibility", binaryMessenger: registrar.messenger())
    let instance = AuroraAccessibilityBridge(channel: channel)
    registrar.addMethodCallDelegate(instance, channel: channel)
    registrar.publish(instance)
  }

  private init(channel: FlutterMethodChannel) {
    self.channel = channel
    super.init()
    for name in [
      UIAccessibility.reduceTransparencyStatusDidChangeNotification,
      UIAccessibility.reduceMotionStatusDidChangeNotification,
      UIAccessibility.darkerSystemColorsStatusDidChangeNotification,
      UIApplication.didBecomeActiveNotification,
    ] {
      NotificationCenter.default.addObserver(
        self, selector: #selector(settingsChanged(_:)), name: name, object: nil)
    }
  }

  private func snapshot() -> [String: Bool] {
    [
      "reduceTransparency": UIAccessibility.isReduceTransparencyEnabled,
      "reduceMotion": UIAccessibility.isReduceMotionEnabled,
      "highContrast": UIAccessibility.isDarkerSystemColorsEnabled,
    ]
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getAccessibilitySettings": result(snapshot())
    default: result(FlutterMethodNotImplemented)
    }
  }

  @objc private func settingsChanged(_ notification: Notification) {
    DispatchQueue.main.async { [weak self] in
      guard let self = self, let channel = self.channel else { return }
      channel.invokeMethod("accessibilitySettingsChanged", arguments: self.snapshot())
    }
  }

  func detachFromEngine(for registrar: FlutterPluginRegistrar) {
    NotificationCenter.default.removeObserver(self)
    channel?.setMethodCallHandler(nil)
    channel = nil
  }

  deinit { NotificationCenter.default.removeObserver(self) }
}

/// FK6 — fiş metnini cihazda okur (Apple Vision). Görüntü dosyası yalnız
/// okunur; bu köprü hiçbir şey yazmaz, saklamaz ya da göndermez. Dosyayı
/// Dart tarafı tarama bitince siler.
private final class ReceiptOcrBridge: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "lifeos.receipt.ocr", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(ReceiptOcrBridge(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "readLines" else {
      result(FlutterMethodNotImplemented)
      return
    }
    guard let args = call.arguments as? [String: Any],
      let path = args["path"] as? String
    else {
      result(FlutterError(code: "invalid_arguments", message: nil, details: nil))
      return
    }
    DispatchQueue.global(qos: .userInitiated).async {
      let lines = Self.recognize(url: URL(fileURLWithPath: path))
      DispatchQueue.main.async {
        if let lines = lines {
          result(lines)
        } else {
          result(FlutterError(code: "ocr_failed", message: nil, details: nil))
        }
      }
    }
  }

  private static func recognize(url: URL) -> [String]? {
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.usesLanguageCorrection = false
    // Fiş dili kullanıcı dilinden farklı olabilir; rakamlar her dilde okunur.
    request.automaticallyDetectsLanguage = true
    let handler = VNImageRequestHandler(url: url, options: [:])
    do {
      try handler.perform([request])
    } catch {
      return nil
    }
    let observations = (request.results ?? []).compactMap {
      obs -> (CGRect, String)? in
      guard let text = obs.topCandidates(1).first?.string else { return nil }
      return (obs.boundingBox, text)
    }
    // Yukarıdan aşağı (Vision orijini sol alt), sonra soldan sağa. Aynı
    // yükseklikteki kutular tek satır olur: "TOPLAM" ve "*245,90" ayrı
    // kutu olarak gelebilir.
    let sorted = observations.sorted {
      $0.0.midY != $1.0.midY ? $0.0.midY > $1.0.midY : $0.0.minX < $1.0.minX
    }
    var rows: [[(CGRect, String)]] = []
    for item in sorted {
      if let anchor = rows.last?.first?.0,
        abs(anchor.midY - item.0.midY) < min(anchor.height, item.0.height) / 2
      {
        rows[rows.count - 1].append(item)
      } else {
        rows.append([item])
      }
    }
    let lines = rows.map { row in
      row.sorted { $0.0.minX < $1.0.minX }.map { $0.1 }.joined(separator: " ")
    }
    return lines
  }
}
