import Flutter
import Sentry
import UIKit
import XCTest

@testable import Runner

class RunnerTests: XCTestCase {

  /// L2-026: a data file that is made new gets the mark again.
  func testDataStaysOutOfTheDeviceBackupAfterAFileIsMadeNew() throws {
    let root = FileManager.default.temporaryDirectory
      .appendingPathComponent("lifeos_exclusion_\(UUID().uuidString)")
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: root) }
    let names = ["lifeos_encrypted.sqlite", "lifeos_encrypted.sqlite-wal", "box.hive"]
    func excluded(_ name: String) throws -> Bool {
      // A new URL each time: a URL keeps the values it has read.
      let url = URL(fileURLWithPath: root.path).appendingPathComponent(name)
      return try url.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup
        ?? false
    }
    for name in names { try Data("a".utf8).write(to: root.appendingPathComponent(name)) }
    XCTAssertTrue(DeviceBackupExclusion.apply(to: [root]))
    for name in names + [""] { XCTAssertTrue(try excluded(name), name) }

    for name in names {
      let url = root.appendingPathComponent(name)
      try FileManager.default.removeItem(at: url)
      try Data("b".utf8).write(to: url)
    }
    // A file made new does not report the mark itself. The folder keeps it, and
    // a marked folder keeps its contents out; the next pass marks each again.
    XCTAssertTrue(try excluded(""))
    XCTAssertTrue(DeviceBackupExclusion.apply(to: [root]))
    for name in names { XCTAssertTrue(try excluded(name), name) }

    // Folder and files made new: the mark is gone until it is set again.
    try FileManager.default.removeItem(at: root)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    for name in names { try Data("c".utf8).write(to: root.appendingPathComponent(name)) }
    for name in names { XCTAssertTrue(try !excluded(name), name) }
    XCTAssertTrue(DeviceBackupExclusion.apply(to: [root]))
    for name in names { XCTAssertTrue(try excluded(name), name) }
  }

}

/// L2-198. The real SDK runs here; every report is looked at after the app's
/// filter and then held back, so nothing is stored or sent. Every invented
/// text begins with "seeded".
class CrashReportsTests: XCTestCase {
  private static let address = "https://public@sentry.invalid/1"
  private static let folder = FileManager.default.temporaryDirectory
    .appendingPathComponent("lifeos_crash_reports_\(UUID().uuidString)")

  private var reports: [Event] = []
  private var attachments: [Attachment] = []
  private var options: [Options] = []

  override func setUp() {
    super.setUp()
    CrashReports.turnOff()
  }

  override func tearDown() {
    CrashReports.turnOff()
    super.tearDown()
  }

  override class func tearDown() {
    try? FileManager.default.removeItem(at: folder)
    super.tearDown()
  }

  @discardableResult
  private func turnOn() -> Bool {
    CrashReports.turnOn(dsn: Self.address, environment: "test") { options in
      options.cacheDirectoryPath = Self.folder.path
      self.options.append(options)
      let filter = options.beforeSendWithHint
      options.beforeSendWithHint = { event, hint in
        if let kept = filter?(event, hint) { self.reports.append(kept) }
        self.attachments += hint.attachments
        return nil
      }
    }
  }

  private func inventedError() -> NSException {
    NSException(
      name: NSExceptionName("InventedError"), reason: "seeded-reason",
      userInfo: ["note": "seeded-info"])
  }

  private func text(_ event: Event) -> String { String(describing: event.serialize()) }

  func testAReportOfTheRunningSdkLosesItsTexts() throws {
    XCTAssertTrue(turnOn())
    SentrySDK.configureScope { scope in
      scope.setTag(value: "seeded-tag", key: "screen")
      scope.setExtra(value: "seeded-extra", key: "note")
      scope.setContext(value: ["name": "seeded-context"], key: "record")
      scope.setUser(User(userId: "seeded-user"))
      scope.addAttachment(Attachment(data: Data("seeded-file".utf8), filename: "seeded.txt"))
    }
    SentrySDK.capture(exception: inventedError())

    XCTAssertEqual(reports.count, 1)
    let report = try XCTUnwrap(reports.first)
    XCTAssertFalse(text(report).contains("seeded"), text(report))
    XCTAssertEqual(report.exceptions?.first?.type, "InventedError")
    XCTAssertEqual(report.environment, "test")
    XCTAssertNotNil(report.releaseName)
    XCTAssertNil(report.user)
    XCTAssertNil(report.context)
    XCTAssertTrue(attachments.isEmpty)
  }

  func testEveryTextFieldGoesAndWhatReadsTheStackStays() throws {
    let frame = Frame()
    frame.function = "save"
    frame.module = "Store"
    frame.package = "Runner"
    frame.fileName = "Store.swift"
    frame.lineNumber = 7
    frame.columnNumber = 3
    frame.inApp = true
    frame.symbolAddress = "0x08"
    frame.instructionAddress = "0x10"
    frame.imageAddress = "0x20"
    frame.contextLine = "seeded-line"
    frame.preContext = ["seeded-pre"]
    frame.postContext = ["seeded-post"]
    frame.vars = ["name": "seeded-var"]
    let stack = SentryStacktrace(frames: [frame], registers: ["x0": "seeded-register"])

    let mechanism = Mechanism(type: "nsexception")
    mechanism.handled = false
    mechanism.desc = "seeded-description"
    mechanism.helpLink = "seeded-link"
    mechanism.data = ["crash_info_messages": ["seeded-message"]]
    let error = Exception(value: "seeded-value", type: "InventedError")
    error.threadId = 1
    error.mechanism = mechanism
    error.stacktrace = stack

    let thread = SentryThread(threadId: 1)
    thread.name = "seeded-thread"
    thread.crashed = true
    thread.stacktrace = stack

    let image = DebugMeta()
    image.debugID = "id-1"
    image.type = "macho"
    image.imageAddress = "0x20"
    image.codeFile = "Runner"

    let paused = Breadcrumb(level: .error, category: "app.lifecycle")
    paused.type = "navigation"
    paused.message = "seeded-crumb"
    paused.setData(value: "paused", key: "state")
    paused.setData(value: "seeded-more", key: "more")
    let odd = Breadcrumb(level: .info, category: "app.lifecycle")
    odd.type = "navigation"
    odd.setData(value: "seeded-state", key: "state")
    let other = Breadcrumb(level: .info, category: "seeded-category")

    let event = Event(level: .fatal)
    event.message = SentryMessage(formatted: "seeded-message")
    event.error = NSError(domain: "seeded-domain", code: 1)
    event.logger = "seeded-logger"
    event.serverName = "seeded-host"
    event.transaction = "seeded-route"
    event.tags = ["screen": "seeded-tag"]
    event.extra = ["note": "seeded-extra"]
    event.modules = ["seeded-module": "1"]
    event.fingerprint = ["seeded-fingerprint"]
    event.user = User(userId: "seeded-user")
    event.context = ["record": ["name": "seeded-context"]]
    event.stacktrace = stack
    let request = SentryRequest()
    request.url = "https://seeded.invalid"
    event.request = request
    event.releaseName = "app@2.0.0"
    event.dist = "30"
    event.environment = "test"
    event.exceptions = [error]
    event.threads = [thread]
    event.debugMeta = [image]
    event.breadcrumbs = [paused, odd, other]
    let hint = Hint()
    hint.attachments = [Attachment(data: Data("seeded-file".utf8), filename: "seeded.txt")]

    let report = try XCTUnwrap(CrashReportFilter.apply(event, hint: hint))
    XCTAssertFalse(text(report).contains("seeded"), text(report))
    XCTAssertNil(report.error)
    XCTAssertTrue(hint.attachments.isEmpty)
    XCTAssertEqual(report.eventId, event.eventId)
    XCTAssertEqual(report.timestamp, event.timestamp)
    XCTAssertEqual(report.level, .fatal)
    XCTAssertEqual(report.releaseName, "app@2.0.0")
    XCTAssertEqual(report.dist, "30")
    XCTAssertEqual(report.environment, "test")
    XCTAssertEqual(report.debugMeta?.first?.debugID, "id-1")
    XCTAssertEqual(report.debugMeta?.first?.imageAddress, "0x20")

    let kept = try XCTUnwrap(report.exceptions?.first)
    XCTAssertEqual(kept.type, "InventedError")
    XCTAssertEqual(kept.threadId, 1)
    XCTAssertEqual(kept.mechanism?.type, "nsexception")
    XCTAssertEqual(kept.mechanism?.handled, false)
    XCTAssertEqual(report.threads?.first?.crashed, true)
    for trace in [kept.stacktrace, report.threads?.first?.stacktrace] {
      let place = try XCTUnwrap(trace?.frames.first)
      XCTAssertEqual(place.function, "save")
      XCTAssertEqual(place.module, "Store")
      XCTAssertEqual(place.package, "Runner")
      XCTAssertEqual(place.fileName, "Store.swift")
      XCTAssertEqual(place.lineNumber, 7)
      XCTAssertEqual(place.columnNumber, 3)
      XCTAssertEqual(place.inApp, true)
      XCTAssertEqual(place.symbolAddress, "0x08")
      XCTAssertEqual(place.instructionAddress, "0x10")
      XCTAssertEqual(place.imageAddress, "0x20")
    }
    XCTAssertEqual(report.breadcrumbs?.count, 1)
    XCTAssertEqual(report.breadcrumbs?.first?.data?["state"] as? String, "paused")
  }

  func testATypeTheSdkCutOutOfTheTextIsReplaced() throws {
    let error = Exception(value: "more", type: "seeded-start")
    error.mechanism = Mechanism(type: "user")
    let event = Event(level: .fatal)
    event.exceptions = [error]
    let report = try XCTUnwrap(CrashReportFilter.apply(event, hint: Hint()))
    XCTAssertEqual(report.exceptions?.first?.type, "user")
  }

  func testWhatIsNoErrorReportIsDropped() {
    let event = Event(level: .info)
    event.type = "transaction"
    XCTAssertNil(CrashReportFilter.apply(event, hint: Hint()))
  }

  func testOffDropsEveryReport() throws {
    XCTAssertTrue(turnOn())
    let running = try XCTUnwrap(options.first?.beforeSendWithHint)
    CrashReports.turnOff()
    XCTAssertFalse(SentrySDK.isEnabled)
    SentrySDK.capture(exception: inventedError())
    // A report that was under way in another thread while it was turned off.
    XCTAssertNil(running(Event(level: .fatal), Hint()))
    XCTAssertTrue(reports.isEmpty)
  }

  func testOnTwiceIsOneStartAndItWorksAgainAfterAnOff() {
    XCTAssertTrue(turnOn())
    XCTAssertTrue(turnOn())
    XCTAssertEqual(options.count, 1)
    SentrySDK.capture(exception: inventedError())
    XCTAssertEqual(reports.count, 1)

    CrashReports.turnOff()
    SentrySDK.capture(exception: inventedError())
    XCTAssertEqual(reports.count, 1)

    XCTAssertTrue(turnOn())
    XCTAssertEqual(options.count, 2)
    SentrySDK.capture(exception: inventedError())
    XCTAssertEqual(reports.count, 2)
    XCTAssertFalse(reports.contains { text($0).contains("seeded") })
  }

  func testWithoutAnAddressNothingRuns() {
    XCTAssertFalse(CrashReports.turnOn(dsn: nil, environment: "test"))
    XCTAssertFalse(CrashReports.turnOn(dsn: "", environment: "test"))
    XCTAssertFalse(SentrySDK.isEnabled)
  }

  func testTheSdkStartsWithTheFilterAndCollectsNothingElse() {
    let options = Options()
    CrashReports.configure(options, dsn: Self.address, environment: "test")
    XCTAssertEqual(options.dsn, Self.address)
    XCTAssertEqual(options.environment, "test")
    XCTAssertNotNil(options.beforeSendWithHint)
    XCTAssertNotNil(options.beforeBreadcrumb)
    XCTAssertTrue(options.enableCrashHandler)
    let off: [(String, Bool)] = [
      ("memory", options.enableMemoryIntrospection),
      ("sessions", options.enableAutoSessionTracking),
      ("personal data", options.sendDefaultPii),
      ("breadcrumbs", options.enableAutoBreadcrumbTracking),
      ("network breadcrumbs", options.enableNetworkBreadcrumbs),
      ("hangs", options.enableAppHangTracking),
      ("watchdog", options.enableWatchdogTerminationTracking),
      ("metric kit", options.enableMetricKit),
      ("screenshot", options.attachScreenshot),
      ("views", options.attachViewHierarchy),
      ("swizzling", options.enableSwizzling),
      ("network", options.enableNetworkTracking),
      ("failed requests", options.enableCaptureFailedRequests),
      ("performance", options.enableAutoPerformanceTracing),
      ("logs", options.enableLogs),
      ("metrics", options.enableMetrics),
      ("client reports", options.sendClientReports),
    ]
    for (name, isOn) in off { XCTAssertFalse(isOn, name) }
    XCTAssertFalse(options.isTracingEnabled)
    XCTAssertEqual(options.sessionReplay.sessionSampleRate, 0)
    XCTAssertEqual(options.sessionReplay.onErrorSampleRate, 0)
  }
}
