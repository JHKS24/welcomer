import Foundation
import XCTest
@testable import WelcomerCore

final class ExtendedAttributeClientTests: XCTestCase {
    func testListReadAndRemoveAttribute() throws {
        let url = try TemporaryFile.make()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }

        let client = SystemExtendedAttributeClient()
        try client.setAttribute(name: "com.apple.quarantine", value: Data("0083;65b2e000;Safari;UUID".utf8), at: url)

        XCTAssertTrue(try client.listAttributeNames(at: url).contains("com.apple.quarantine"))
        XCTAssertEqual(String(data: try client.readAttribute(name: "com.apple.quarantine", at: url), encoding: .utf8), "0083;65b2e000;Safari;UUID")

        try client.removeAttribute(name: "com.apple.quarantine", at: url)
        XCTAssertFalse(try client.listAttributeNames(at: url).contains("com.apple.quarantine"))
    }

    func testRemovingQuarantinePreservesOtherAttributes() throws {
        let url = try TemporaryFile.make()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }

        let client = SystemExtendedAttributeClient()
        try client.setAttribute(name: "com.apple.quarantine", value: Data("0083;65b2e000;Safari;UUID".utf8), at: url)
        try client.setAttribute(name: "user.codex.keep", value: Data("keep".utf8), at: url)

        try client.removeAttribute(name: "com.apple.quarantine", at: url)

        XCTAssertFalse(try client.listAttributeNames(at: url).contains("com.apple.quarantine"))
        XCTAssertEqual(String(data: try client.readAttribute(name: "user.codex.keep", at: url), encoding: .utf8), "keep")
    }
}
