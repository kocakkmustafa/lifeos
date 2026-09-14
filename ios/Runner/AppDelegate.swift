import Flutter
import UIKit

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
