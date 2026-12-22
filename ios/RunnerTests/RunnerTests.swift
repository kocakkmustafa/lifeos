import Flutter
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
    XCTAssertTrue(DeviceBackupExclusion.apply(to: [root]))
    for name in names { XCTAssertTrue(try excluded(name), name) }
  }

}
