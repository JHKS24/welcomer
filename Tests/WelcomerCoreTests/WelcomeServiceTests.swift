import Foundation
import XCTest
@testable import WelcomerCore

final class WelcomeServiceTests: XCTestCase {
    func testUnblockRemovesOnlyQuarantineAndPreservesOtherAttributes() throws {
        let file = try TemporaryFile.make(name: "trusted.pdf")
        defer { try? FileManager.default.removeItem(at: file.deletingLastPathComponent()) }
        let client = SystemExtendedAttributeClient()
        try client.setAttribute(name: "com.apple.quarantine", value: Data("0083;65b2e000;Safari;UUID".utf8), at: file)
        try client.setAttribute(name: "user.codex.keep", value: Data("keep".utf8), at: file)
        let candidate = try XCTUnwrap(DirectoryExpansionService(attributeClient: client).candidates(for: [file]).first)

        let log = WelcomeService(attributeClient: client).unblock(candidates: [candidate])

        XCTAssertEqual(log.records.count, 1)
        XCTAssertEqual(log.records.first?.status, .unblocked)
        XCTAssertFalse(try client.listAttributeNames(at: file).contains("com.apple.quarantine"))
        XCTAssertEqual(String(data: try client.readAttribute(name: "user.codex.keep", at: file), encoding: .utf8), "keep")
    }

    func testUnblockSkipsFileWithoutQuarantine() throws {
        let file = try TemporaryFile.make()
        defer { try? FileManager.default.removeItem(at: file.deletingLastPathComponent()) }
        let client = SystemExtendedAttributeClient()
        let candidate = try XCTUnwrap(DirectoryExpansionService(attributeClient: client).candidates(for: [file]).first)

        let log = WelcomeService(attributeClient: client).unblock(candidates: [candidate])

        XCTAssertEqual(log.records.first?.status, .skipped)
        XCTAssertEqual(log.records.first?.failure, .notQuarantined)
    }

    func testUnblockRefusesSymlink() throws {
        let directory = try TemporaryFile.makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let target = directory.appendingPathComponent("target.txt")
        let link = directory.appendingPathComponent("link.txt")
        try Data("target".utf8).write(to: target)
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: target)
        let client = SystemExtendedAttributeClient()
        let candidate = try XCTUnwrap(DirectoryExpansionService(attributeClient: client).candidates(for: [link]).first)

        let log = WelcomeService(attributeClient: client).unblock(candidates: [candidate])

        XCTAssertEqual(log.records.first?.status, .skipped)
        XCTAssertEqual(log.records.first?.failure, .symlinkRefused)
    }

    func testRunLogClipboardStringContainsOutcomeAndPath() throws {
        let file = try TemporaryFile.make(name: "trusted.pdf")
        defer { try? FileManager.default.removeItem(at: file.deletingLastPathComponent()) }
        let client = SystemExtendedAttributeClient()
        try client.setAttribute(name: "com.apple.quarantine", value: Data("0083;65b2e000;Safari;UUID".utf8), at: file)
        let candidate = try XCTUnwrap(DirectoryExpansionService(attributeClient: client).candidates(for: [file]).first)

        let log = WelcomeService(attributeClient: client).unblock(candidates: [candidate])
        let clipboard = log.clipboardString

        XCTAssertTrue(clipboard.contains("Welcomer run:"))
        XCTAssertTrue(clipboard.contains("[unblocked]"))
        XCTAssertTrue(clipboard.contains(file.path))
    }
}
