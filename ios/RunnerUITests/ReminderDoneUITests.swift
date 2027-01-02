import XCTest

/// "Done" on a reminder while the app is closed, on the simulator. Run by
/// integration_test/ios_device_trial.py, which put the app in the phase that
/// plans a reminder one to two minutes ahead and reads the log afterwards.
final class ReminderDoneUITests: XCTestCase {
  /// `routineReminderTitle` and `routineReminderActionDone` in English.
  private let title = "Time for a routine"
  private let done = "Done"

  func testDonePressedWithTheAppClosed() {
    continueAfterFailure = false
    let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    let app = XCUIApplication()
    app.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
    app.launch()

    let allow = springboard.buttons["Allow"]
    XCTAssertTrue(allow.waitForExistence(timeout: 300), "no permission question")
    allow.tap()
    // The routine and its reminder are written right after the answer.
    sleep(30)
    app.terminate()
    XCUIDevice.shared.press(.home)

    let notice = springboard.descendants(matching: .any)
      .matching(NSPredicate(format: "label CONTAINS %@", title)).firstMatch
    XCTAssertTrue(notice.waitForExistence(timeout: 240), "the reminder did not come")
    picture("reminder-shown")
    notice.press(forDuration: 1.5)
    let button = springboard.buttons[done]
    if !button.waitForExistence(timeout: 10) {
      // The banner left before it was held: the notification center has it.
      let top = springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.0))
      let low = springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.8))
      top.press(forDuration: 0.1, thenDragTo: low)
      XCTAssertTrue(notice.waitForExistence(timeout: 10), "the reminder is not kept")
      notice.press(forDuration: 1.5)
      XCTAssertTrue(button.waitForExistence(timeout: 10), "no button \(done)")
    }
    picture("reminder-held")
    button.tap()
    // Time for the system to hand the press to the app.
    sleep(10)
    XCTAssertNotEqual(app.state, .runningForeground, "the press opened the app")
    picture("after-press")
  }

  private func picture(_ name: String) {
    let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
    shot.name = name
    shot.lifetime = .keepAlways
    add(shot)
  }
}
