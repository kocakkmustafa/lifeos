import AppIntents
import Flutter
import ImageIO
import Sentry
import UIKit
import Vision
import WatchConnectivity
import awesome_notifications
import shared_preferences_foundation

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // L2-104: "Done" of a reminder pressed while the app is closed runs in an
    // engine of the plugin's own, which has only the plugins named here. The
    // press is kept in the preferences.
    SwiftAwesomeNotificationsPlugin.setPluginRegistrantCallback { registry in
      if let registrar = registry.registrar(forPlugin: "SharedPreferencesPlugin") {
        SharedPreferencesPlugin.register(with: registrar)
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "AuroraAccessibilityBridge") {
      AuroraAccessibilityBridge.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ReceiptOcrBridge") {
      ReceiptOcrBridge.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ImageTextBridge") {
      ImageTextBridge.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "QuickCaptureBridge") {
      QuickCaptureBridge.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "WatchIntentBridge") {
      WatchIntentBridge.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "AssistantIntentBridge") {
      AssistantIntentBridge.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "BackupExclusionBridge") {
      BackupExclusionBridge.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DeviceCountryBridge") {
      DeviceCountryBridge.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "CrashReportsBridge") {
      CrashReportsBridge.register(with: registrar)
    }
    PrivacyCover.installOnce()
    DeviceBackupExclusion.installOnce()
  }
}

/// YENİ-57 (iOS): sahne etkinliğini yitirince (uygulama değiştirici, denetim
/// merkezi, çağrı) son ekran görüntüsü sistemin önizlemesine girer. Sağlık ve
/// finans verisi göründüğü için pencerenin üstüne düz renkli bir örtü
/// konur, sahne etkinleşince kaldırılır. Kilit açık ya da kapalı fark etmez;
/// Flutter tarafı (AppLockGate örtüsü) değişmez. Renk LaunchScreen zeminidir;
/// logo ve metin yok.
private final class PrivacyCover {
  private static var installed = false
  private static let tag = 0x4C4F_5333
  private static var observers: [NSObjectProtocol] = []

  static func installOnce() {
    guard !installed else { return }
    installed = true
    let center = NotificationCenter.default
    observers.append(
      center.addObserver(
        forName: UIScene.willDeactivateNotification, object: nil, queue: .main
      ) { note in
        if let scene = note.object as? UIWindowScene { cover(scene) }
      })
    observers.append(
      center.addObserver(
        forName: UIScene.didActivateNotification, object: nil, queue: .main
      ) { note in
        if let scene = note.object as? UIWindowScene { uncover(scene) }
      })
  }

  private static func cover(_ scene: UIWindowScene) {
    for window in scene.windows where window.viewWithTag(tag) == nil {
      let view = UIView(frame: window.bounds)
      view.tag = tag
      view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      view.backgroundColor = UIColor(
        red: 0.05882352941, green: 0.07450980392, blue: 0.12941176471, alpha: 1)
      view.isUserInteractionEnabled = false
      window.addSubview(view)
    }
  }

  private static func uncover(_ scene: UIWindowScene) {
    for window in scene.windows {
      window.viewWithTag(tag)?.removeFromSuperview()
    }
  }
}

/// FK7: "Anlat" widget'ı `lifeos://capture?voice=1` açar. Uygulama sahne
/// (UIScene) yaşam döngüsünde; home_widget 0.7 yalnız eski AppDelegate URL
/// yolunu dinlediği için bağlantı burada yakalanıp Dart'a iletilir. Yalnız
/// `lifeos://capture` geçer; diğer bağlantılar (Supabase dönüşü) diğer
/// alıcılara kalır. Bağlantı hiçbir şey kaydetmez: Dart yalnız Bugün'ü açıp
/// mikrofonu (kilit açıkken) başlatır.
private final class QuickCaptureBridge: NSObject, FlutterPlugin, FlutterSceneLifeCycleDelegate {
  private let channel: FlutterMethodChannel
  /// Soğuk açılışta Dart dinlemeye başlamadan gelen bağlantı.
  private var launchUrl: String?
  private var launchTaken = false

  static let captureUrl = "lifeos://capture?voice=1"
  /// Kısayollar/Siri eylemi motor hazır olmadan çalışabilir (soğuk açılış).
  private static var pendingFromShortcut = false
  private static weak var current: QuickCaptureBridge?

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "lifeos.quick_capture", binaryMessenger: registrar.messenger())
    let instance = QuickCaptureBridge(channel: channel)
    registrar.addMethodCallDelegate(instance, channel: channel)
    registrar.addSceneDelegate(instance)
    current = instance
    if pendingFromShortcut {
      pendingFromShortcut = false
      instance.deliver(captureUrl)
    }
  }

  /// FK7 Kısayollar/Siri "Anlat": widget ile aynı yol.
  static func requestFromShortcut() {
    if let bridge = current {
      bridge.deliver(captureUrl)
    } else {
      pendingFromShortcut = true
    }
  }

  private func deliver(_ url: String) {
    if !launchTaken { launchUrl = url }
    channel.invokeMethod("open", arguments: url)
  }

  private init(channel: FlutterMethodChannel) {
    self.channel = channel
    super.init()
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "takeLaunchUrl" else {
      result(FlutterMethodNotImplemented)
      return
    }
    launchTaken = true
    result(launchUrl)
    launchUrl = nil
  }

  private func accept(_ contexts: Set<UIOpenURLContext>) -> Bool {
    guard
      let url = contexts.map({ $0.url }).first(where: {
        $0.scheme == "lifeos" && $0.host == "capture"
      })
    else { return false }
    deliver(url.absoluteString)
    return true
  }

  func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions?
  ) -> Bool {
    guard let contexts = connectionOptions?.urlContexts else { return false }
    return accept(contexts)
  }

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
    accept(URLContexts)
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

/// L2-065: reads the text of a picked photo on the device (Apple Vision),
/// optionally only a part of it. The file is only read; this bridge writes,
/// keeps and sends nothing. The Dart side deletes the photo.
private final class ImageTextBridge: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "lifeos.image.text", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(ImageTextBridge(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "readText" else {
      result(FlutterMethodNotImplemented)
      return
    }
    guard let args = call.arguments as? [String: Any],
      let path = args["path"] as? String
    else {
      result(FlutterError(code: "invalid_arguments", message: nil, details: nil))
      return
    }
    // Dart sends the part with origin top left, in fractions; Vision wants
    // origin bottom left.
    var region = CGRect(x: 0, y: 0, width: 1, height: 1)
    if let crop = args["crop"] as? [String: Double],
      let l = crop["left"], let t = crop["top"],
      let w = crop["width"], let h = crop["height"]
    {
      region = CGRect(x: l, y: 1 - t - h, width: w, height: h)
        .intersection(CGRect(x: 0, y: 0, width: 1, height: 1))
    }
    DispatchQueue.global(qos: .userInitiated).async {
      let lines = Self.recognize(url: URL(fileURLWithPath: path), region: region)
      DispatchQueue.main.async {
        if let lines = lines {
          result(lines)
        } else {
          result(FlutterError(code: "read_failed", message: nil, details: nil))
        }
      }
    }
  }

  private static func orientation(of url: URL) -> CGImagePropertyOrientation {
    guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
      let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil)
        as? [CFString: Any],
      let raw = props[kCGImagePropertyOrientation] as? UInt32,
      let value = CGImagePropertyOrientation(rawValue: raw)
    else { return .up }
    return value
  }

  private static func recognize(url: URL, region: CGRect) -> [String]? {
    guard !region.isNull, region.width > 0, region.height > 0 else { return [] }
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    // Figures are not "corrected" into words; the person fixes them.
    request.usesLanguageCorrection = false
    request.automaticallyDetectsLanguage = true
    request.regionOfInterest = region
    // The crop was drawn on the photo as shown (its EXIF orientation
    // applied); Vision gets the same orientation, so the part matches.
    let handler = VNImageRequestHandler(
      url: url, orientation: Self.orientation(of: url), options: [:])
    do {
      try handler.perform([request])
    } catch {
      return nil
    }
    // Boxes are relative to the region; their order is the same. Top to
    // bottom (origin bottom left), then left to right; boxes at the same
    // height make one line.
    let observations = (request.results ?? []).compactMap {
      obs -> (CGRect, String)? in
      guard let text = obs.topCandidates(1).first?.string else { return nil }
      return (obs.boundingBox, text)
    }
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
    return rows.map { row in
      row.sorted { $0.0.minX < $1.0.minX }.map { $0.1 }.joined(separator: " ")
    }
  }
}

/// L2-165: a quick intent from the paired watch. The session starts only
/// after Dart sent the owner tag (`owner`), which Dart does only while its
/// release switch is on; the tag goes to the watch as application context.
/// A watch message `{id, text, owner}` is handed to Dart (`intent`); its
/// answer (one per id, also for retries) goes back to the watch. Without a
/// Dart answer the watch hears `later` and retries with the same id.
private final class WatchIntentBridge: NSObject, FlutterPlugin, WCSessionDelegate {
  private let channel: FlutterMethodChannel
  private var ownerTag: String?

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "lifeos.watch", binaryMessenger: registrar.messenger())
    let instance = WatchIntentBridge(channel: channel)
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  private init(channel: FlutterMethodChannel) {
    self.channel = channel
    super.init()
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "owner", let tag = call.arguments as? String else {
      result(FlutterMethodNotImplemented)
      return
    }
    ownerTag = tag
    if WCSession.isSupported() {
      let session = WCSession.default
      if session.delegate == nil { session.delegate = self }
      if session.activationState == .activated {
        push(session)
      } else {
        session.activate()
      }
    }
    result(nil)
  }

  private func push(_ session: WCSession) {
    guard session.activationState == .activated, session.isPaired,
      session.isWatchAppInstalled, let tag = ownerTag
    else { return }
    try? session.updateApplicationContext(["owner": tag])
  }

  func session(
    _ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState,
    error: Error?
  ) {
    DispatchQueue.main.async { self.push(session) }
  }

  /// The watch app installed or paired later: it gets the tag now.
  func sessionWatchStateDidChange(_ session: WCSession) {
    DispatchQueue.main.async { self.push(session) }
  }

  func sessionDidBecomeInactive(_ session: WCSession) {}

  func sessionDidDeactivate(_ session: WCSession) {
    session.activate()
  }

  func session(
    _ session: WCSession, didReceiveMessage message: [String: Any],
    replyHandler: @escaping ([String: Any]) -> Void
  ) {
    let args: [String: Any] = [
      "id": message["id"] as? String ?? "",
      "text": message["text"] as? String ?? "",
      "owner": message["owner"] as? String ?? "",
    ]
    DispatchQueue.main.async {
      self.channel.invokeMethod("intent", arguments: args) { answer in
        replyHandler(["result": (answer as? String) ?? "later"])
      }
    }
  }
}

/// L2-164: Siri and Shortcuts hand words to save or a memory question to
/// Dart (`intent` on `lifeos.assistant`) as `{id, text, owner, kind,
/// unlocked}`. The owner is the tag the app keeps in the shared store (the
/// widget's); Dart refuses another owner's. An intent waits here until Dart
/// said `ready`, which it does only while its release switch is on; a few at
/// most, kept in memory only and for a minute at most. Without a Dart answer
/// (erasing, or the owner's permissions not readable yet) the same intent is
/// tried again within that minute, then dropped. Nothing is saved or
/// answered on this side.
private final class AssistantIntentBridge: NSObject, FlutterPlugin {
  private let channel: FlutterMethodChannel
  private var ready = false
  private static weak var current: AssistantIntentBridge?
  private static var pending: [([String: Any], Date)] = []
  private static let groupId = "group.com.mustafakaankocak.lifeos"
  private static let lifetime: TimeInterval = 60

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "lifeos.assistant", binaryMessenger: registrar.messenger())
    let instance = AssistantIntentBridge(channel: channel)
    registrar.addMethodCallDelegate(instance, channel: channel)
    current = instance
  }

  private init(channel: FlutterMethodChannel) {
    self.channel = channel
    super.init()
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "ready" else {
      result(FlutterMethodNotImplemented)
      return
    }
    ready = true
    let queued = Self.pending
    Self.pending = []
    queued.forEach { deliver($0.0, since: $0.1) }
    result(nil)
  }

  private func deliver(_ args: [String: Any], since: Date) {
    guard Date().timeIntervalSince(since) < Self.lifetime else { return }
    var args = args
    // Read at every try: a phone locked meanwhile is locked.
    args["unlocked"] = UIApplication.shared.isProtectedDataAvailable
    channel.invokeMethod("intent", arguments: args) { [weak self] answer in
      guard !(answer is String) else { return }
      DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
        self?.deliver(args, since: since)
      }
    }
  }

  @MainActor
  static func hand(text: String, kind: String) {
    let owner = UserDefaults(suiteName: groupId)?.string(forKey: "owner") ?? ""
    let args: [String: Any] = [
      "id": UUID().uuidString,
      "text": text,
      "owner": owner,
      "kind": kind,
      "unlocked": UIApplication.shared.isProtectedDataAvailable,
    ]
    let now = Date()
    pending.removeAll { now.timeIntervalSince($0.1) >= lifetime }
    if let bridge = current, bridge.ready {
      bridge.deliver(args, since: now)
    } else if pending.count < 4 {
      pending.append((args, now))
    }
  }
}

/// L2-164: "Save to LifeOS". The words go to the chat's text box; only the
/// chat's confirm writes. Needs the owner's save permission in Settings.
@available(iOS 16.0, *)
struct SaveToLifeOSIntent: AppIntent {
  static var title = LocalizedStringResource("SaveIntentTitle", table: "InfoPlist")
  static var description = IntentDescription(
    LocalizedStringResource("SaveIntentDescription", table: "InfoPlist"))
  static var openAppWhenRun = true
  static var authenticationPolicy = IntentAuthenticationPolicy.requiresAuthentication

  @Parameter(title: LocalizedStringResource("SaveIntentText", table: "InfoPlist"))
  var text: String

  @MainActor
  func perform() async throws -> some IntentResult {
    AssistantIntentBridge.hand(text: text, kind: "save")
    return .result()
  }
}

/// L2-164: "Ask LifeOS". A memory question, answered in the app only with
/// proof; never while the phone is locked. Needs its own permission.
@available(iOS 16.0, *)
struct AskLifeOSMemoryIntent: AppIntent {
  static var title = LocalizedStringResource("AskIntentTitle", table: "InfoPlist")
  static var description = IntentDescription(
    LocalizedStringResource("AskIntentDescription", table: "InfoPlist"))
  static var openAppWhenRun = true
  static var authenticationPolicy = IntentAuthenticationPolicy.requiresAuthentication

  @Parameter(title: LocalizedStringResource("AskIntentQuestion", table: "InfoPlist"))
  var question: String

  @MainActor
  func perform() async throws -> some IntentResult {
    AssistantIntentBridge.hand(text: question, kind: "memory")
    return .result()
  }
}

/// FK7: Kısayollar ve Siri "Anlat" eylemi. Uygulamayı açar ve widget ile aynı
/// yoldan Bugün'ü mikrofonla başlatır (kilit açıkken); hiçbir şey kaydetmez.
/// Başlık ve açıklama `InfoPlist.strings` tablosundan yerelleşir.
@available(iOS 16.0, *)
struct TellLifeOSIntent: AppIntent {
  static var title = LocalizedStringResource("TellIntentTitle", table: "InfoPlist")
  static var description = IntentDescription(
    LocalizedStringResource("TellIntentDescription", table: "InfoPlist"))
  static var openAppWhenRun = true

  @MainActor
  func perform() async throws -> some IntentResult {
    QuickCaptureBridge.requestFromShortcut()
    return .result()
  }
}

@available(iOS 17.0, *)
struct LifeOSAppShortcuts: AppShortcutsProvider {
  static var appShortcuts: [AppShortcut] {
    AppShortcut(
      intent: TellLifeOSIntent(),
      phrases: [
        "Tell \(.applicationName)",
        "\(.applicationName) anlat",
      ],
      shortTitle: LocalizedStringResource("TellIntentShortTitle", table: "InfoPlist"),
      systemImageName: "mic.fill")
    AppShortcut(
      intent: SaveToLifeOSIntent(),
      phrases: [
        "Save to \(.applicationName)",
        "\(.applicationName) kaydet",
      ],
      shortTitle: LocalizedStringResource("SaveIntentShortTitle", table: "InfoPlist"),
      systemImageName: "square.and.pencil")
    AppShortcut(
      intent: AskLifeOSMemoryIntent(),
      phrases: [
        "Ask \(.applicationName)",
        "\(.applicationName) sor",
      ],
      shortTitle: LocalizedStringResource("AskIntentShortTitle", table: "InfoPlist"),
      systemImageName: "questionmark.bubble")
  }
}

/// L2-026: uygulamanın yerel verisi (şifreli veri tabanları, `-wal`/`-shm`,
/// Hive kutuları, göç ve geri yükleme kopyaları) iPhone'un iCloud/bilgisayar
/// yedeğine girmez. İki veri klasörünün kendisi ve doğrudan içindekiler
/// işaretlenir; klasördeki bayrak içindekileri de kapsar. Yeniden yaratılan
/// dosya bayrağını yitirebilir: işaret her açılışta ve uygulama her arka plana
/// geçtiğinde yeniden konur (sistem yedeği o zaman alır). Dosya yazmaz, silmez.
enum DeviceBackupExclusion {
  private static var observer: NSObjectProtocol?

  static func installOnce() {
    guard observer == nil else { return }
    observer = NotificationCenter.default.addObserver(
      forName: UIScene.didEnterBackgroundNotification, object: nil, queue: .main
    ) { _ in _ = apply() }
  }

  static var dataFolders: [URL] {
    [.documentDirectory, .applicationSupportDirectory].compactMap {
      FileManager.default.urls(for: $0, in: .userDomainMask).first
    }
  }

  /// Hepsi işaretlendiyse true. Bağlantı izlenmez, işaretlenmez.
  static func apply(to folders: [URL] = dataFolders) -> Bool {
    let files = FileManager.default
    var done = true
    for folder in folders where files.fileExists(atPath: folder.path) {
      guard
        let children = try? files.contentsOfDirectory(
          at: folder, includingPropertiesForKeys: [.isSymbolicLinkKey])
      else {
        done = false
        continue
      }
      for item in [folder] + children {
        var url = item
        if (try? url.resourceValues(forKeys: [.isSymbolicLinkKey]))?.isSymbolicLink == true {
          continue
        }
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        do {
          try url.setResourceValues(values)
        } catch {
          // Arada silinen geçici dosya (ör. `-shm`) hata sayılmaz.
          if files.fileExists(atPath: url.path) { done = false }
        }
      }
    }
    return done
  }
}

/// LIFE-142 — `Documents/lifeos_backups` içindeki düz JSON yedekler iPhone'un
/// iCloud/bilgisayar yedeğine girmesin diye klasörü yedekten hariç işaretler
/// (`isExcludedFromBackup`; içindeki dosyalar da hariç sayılır). Yalnız bu
/// bayrağı koyar/okur: dosya yazmaz, silmez, taşımaz. Yol yalnız Documents'ın
/// doğrudan altındaki gerçek `lifeos_backups` klasörü ya da (L2-026) şifreleme
/// öncesi sürümün veri tabanı dosyaları olabilir (`backup_exclusion.dart`).
private final class BackupExclusionBridge: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "lifeos.backup.exclusion", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(BackupExclusionBridge(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    if call.method == "excludeAppData" {
      result(DeviceBackupExclusion.apply())
      return
    }
    guard call.method == "exclude" || call.method == "isExcluded" else {
      result(FlutterMethodNotImplemented)
      return
    }
    guard let args = call.arguments as? [String: Any],
      let path = args["path"] as? String,
      var url = Self.managedItem(path)
    else {
      result(FlutterError(code: "invalid_path", message: nil, details: nil))
      return
    }
    do {
      if call.method == "exclude" {
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try url.setResourceValues(values)
        result(true)
      } else {
        let values = try url.resourceValues(forKeys: [.isExcludedFromBackupKey])
        result(values.isExcludedFromBackup ?? false)
      }
    } catch {
      result(FlutterError(code: "exclude_failed", message: nil, details: nil))
    }
  }

  private static let openDatabaseFiles: Set<String> = [
    "lifeos_drift.sqlite", "lifeos_drift.sqlite-wal", "lifeos_drift.sqlite-shm",
    "lifeos_drift.sqlite.backup",
  ]

  /// Gerçek klasör ya da dosya (bağlantı değil); başka yol reddedilir.
  private static func managedItem(_ path: String) -> URL? {
    guard
      let documents = FileManager.default.urls(
        for: .documentDirectory, in: .userDomainMask
      ).first
    else { return nil }
    let name = (path as NSString).lastPathComponent
    let isFolder = name == "lifeos_backups"
    let url = URL(fileURLWithPath: path, isDirectory: isFolder)
    guard isFolder || openDatabaseFiles.contains(name),
      url.deletingLastPathComponent().resolvingSymlinksInPath().path
        == documents.resolvingSymlinksInPath().path
    else { return nil }
    var isDir: ObjCBool = false
    guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir),
      isDir.boolValue == isFolder,
      (try? FileManager.default.destinationOfSymbolicLink(atPath: url.path)) == nil
    else { return nil }
    return url
  }
}

/// L2-103 — where the phone is, for the help lines of the crisis card: the
/// time zone id of the phone (iOS gives no network country). Read on each
/// call; nothing is kept, logged or sent; no permission.
private final class DeviceCountryBridge: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "lifeos.device.country", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(DeviceCountryBridge(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "where" else {
      result(FlutterMethodNotImplemented)
      return
    }
    result(["zone": TimeZone.autoupdatingCurrent.identifier])
  }
}

/// L2-198: crash reporting is turned on and off by Dart, as the person set it.
private final class CrashReportsBridge: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: CrashReports.channel, binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(CrashReportsBridge(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "set" else {
      result(FlutterMethodNotImplemented)
      return
    }
    let args = call.arguments as? [String: Any]
    if args?["on"] as? Bool == true {
      result(
        CrashReports.turnOn(
          dsn: args?["dsn"] as? String, environment: args?["environment"] as? String))
    } else {
      CrashReports.turnOff()
      result(false)
    }
  }
}

/// L2-198: the reports of the iOS side, with the same filter as the Dart side
/// (`lib/core/services/sentry_privacy_gate.dart`) and as Android
/// (`CrashReports.kt`).
///
/// The app starts the iOS SDK itself (`autoInitializeNativeSdk = false`):
/// while it starts, the SDK already sends the crash report of the last run, so
/// the filter is one of the options it starts with. The SDK sets its crash
/// handler in the same start, after it took the options. Dart calls [turnOn]
/// over `lifeos.crash_reports`, only when crash reporting is on. What Dart
/// reports is sent by this SDK too; it passed the Dart filter before.
/// Called on the main thread.
enum CrashReports {
  static let channel = "lifeos.crash_reports"

  /// The answer Dart gave last; without a yes no report is made. The SDK asks
  /// from its own threads.
  private static let lock = NSLock()
  private static var allowedValue = false
  private static var allowed: Bool {
    get { lock.withLock { allowedValue } }
    set { lock.withLock { allowedValue = newValue } }
  }

  /// True while the SDK that runs is the one [turnOn] started.
  private static var started = false

  /// Starts the SDK, or keeps the one that runs already (the process outlives
  /// the Flutter engine). False: it does not run.
  static func turnOn(
    dsn: String?, environment: String?, adjust: ((Options) -> Void)? = nil
  ) -> Bool {
    if started && SentrySDK.isEnabled { return true }
    guard let dsn = dsn, !dsn.isEmpty else { return false }
    // One that somebody else started has no filter.
    if SentrySDK.isEnabled { SentrySDK.close() }
    allowed = true
    SentrySDK.start { options in
      configure(options, dsn: dsn, environment: environment)
      adjust?(options)
    }
    started = SentrySDK.isEnabled
    allowed = started
    return started
  }

  /// From here on every report is dropped, and the crash handler is gone.
  static func turnOff() {
    allowed = false
    started = false
    if SentrySDK.isEnabled { SentrySDK.close() }
  }

  /// What the SDK starts with. The filter is in place before anything is sent.
  static func configure(_ options: Options, dsn: String, environment: String?) {
    // The callback with the hint: only there can attachments be taken out.
    options.beforeSendWithHint = { event, hint in
      allowed ? CrashReportFilter.apply(event, hint: hint) : nil
    }
    options.beforeBreadcrumb = { allowed ? CrashReportFilter.lifecycleOnly($0) : nil }
    options.dsn = dsn
    if let environment = environment { options.environment = environment }
    options.enableCrashHandler = true
    // No strings out of the memory of the app.
    options.enableMemoryIntrospection = false
    // As in `configureSentryPrivacyGates`: no sessions, no personal data, no
    // notes of the SDK's own; the lifecycle words come from Dart.
    options.enableAutoSessionTracking = false
    options.sendDefaultPii = false
    options.enableAutoBreadcrumbTracking = false
    options.enableNetworkBreadcrumbs = false
    // A frozen app or one the system ended is not reported.
    options.enableAppHangTracking = false
    options.enableWatchdogTerminationTracking = false
    options.enableMetricKit = false
    // Nothing of the screen, the network, the files or the speed of the app.
    options.attachScreenshot = false
    options.attachViewHierarchy = false
    options.enableSwizzling = false
    options.enableNetworkTracking = false
    options.enableCaptureFailedRequests = false
    options.enableAutoPerformanceTracing = false
    options.enableLogs = false
    options.enableMetrics = false
    options.sendClientReports = false
  }
}

/// Type, place and stack find the fault; the texts around them stay on the
/// phone. The report is built anew from the fields that are kept, so a field a
/// later SDK adds does not slip through.
enum CrashReportFilter {
  private static let lifecycleStates: Set<String> = [
    "resumed", "inactive", "paused", "detached", "hidden",
  ]

  /// Nil for what is no error report (a trace, a recording): none is made here.
  static func apply(_ event: Event, hint: Hint) -> Event? {
    if event.type == nil { return event }
    hint.attachments = []
    guard event.type == nil else { return nil }
    let kept = Event(level: event.level)
    kept.eventId = event.eventId
    kept.timestamp = event.timestamp
    kept.platform = event.platform
    kept.releaseName = event.releaseName
    kept.dist = event.dist
    kept.environment = event.environment
    kept.sdk = event.sdk
    // Needed to read the stack: names, addresses and ids of the binaries.
    kept.debugMeta = event.debugMeta
    kept.exceptions = event.exceptions?.map(withoutText)
    kept.threads = event.threads?.map { thread in
      let bare = SentryThread(threadId: thread.threadId)
      bare.crashed = thread.crashed
      bare.current = thread.current
      bare.isMain = thread.isMain
      bare.stacktrace = codeOnly(thread.stacktrace)
      return bare
    }
    kept.breadcrumbs = event.breadcrumbs?.compactMap(lifecycleOnly)
    return kept
  }

  private static func withoutText(_ error: Exception) -> Exception {
    // For a report of the kind "user" the SDK cuts the type out of the text.
    let type = error.mechanism?.type == "user" ? "user" : error.type
    let bare = Exception(value: nil, type: type)
    bare.module = error.module
    bare.threadId = error.threadId
    bare.stacktrace = codeOnly(error.stacktrace)
    if let from = error.mechanism {
      let mechanism = Mechanism(type: from.type)
      mechanism.handled = from.handled
      mechanism.synthetic = from.synthetic
      bare.mechanism = mechanism
    }
    return bare
  }

  /// Where in the code, without source lines, variable values and registers.
  private static func codeOnly(_ trace: SentryStacktrace?) -> SentryStacktrace? {
    guard let trace = trace else { return nil }
    let frames = trace.frames.map { frame -> Frame in
      let bare = Frame()
      bare.fileName = frame.fileName
      bare.function = frame.function
      bare.module = frame.module
      bare.package = frame.package
      bare.platform = frame.platform
      bare.lineNumber = frame.lineNumber
      bare.columnNumber = frame.columnNumber
      bare.inApp = frame.inApp
      bare.stackStart = frame.stackStart
      bare.symbolAddress = frame.symbolAddress
      bare.imageAddress = frame.imageAddress
      bare.instructionAddress = frame.instructionAddress
      return bare
    }
    let bare = SentryStacktrace(frames: frames, registers: [:])
    bare.snapshot = trace.snapshot
    return bare
  }

  /// The finite lifecycle words of the Dart side, nothing else.
  static func lifecycleOnly(_ crumb: Breadcrumb) -> Breadcrumb? {
    guard crumb.category == "app.lifecycle", crumb.type == "navigation",
      let state = crumb.data?["state"] as? String, lifecycleStates.contains(state)
    else { return nil }
    let bare = Breadcrumb(level: .info, category: "app.lifecycle")
    bare.type = "navigation"
    bare.timestamp = crumb.timestamp
    bare.setData(value: state, key: "state")
    return bare
  }
}
