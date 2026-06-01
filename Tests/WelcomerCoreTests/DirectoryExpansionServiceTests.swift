import Foundation
import XCTest
@testable import WelcomerCore

final class DirectoryExpansionServiceTests: XCTestCase {
    func testExpandsDirectoryIntoReviewCandidatesWithoutMutatingXattrs() throws {
        let root = try TemporaryFile.makeDirectory()
        defer { try? FileManager.default.removeItem(at: root) }
        let nested = root.appendingPathComponent("nested", isDirectory: true)
        try FileManager.default.createDirectory(at: nested, withIntermediateDirectories: true)

        let quarantined = root.appendingPathComponent("a.pdf")
        let plain = root.appendingPathComponent("b.txt")
        let nestedQuarantined = nested.appendingPathComponent("c.pdf")
        let symlink = root.appendingPathComponent("link-to-a")
        try Data("pdf".utf8).write(to: quarantined)
        try Data("plain".utf8).write(to: plain)
        try Data("nested".utf8).write(to: nestedQuarantined)
        try FileManager.default.createSymbolicLink(at: symlink, withDestinationURL: quarantined)

        let client = SystemExtendedAttributeClient()
        try client.setAttribute(name: "com.apple.quarantine", value: Data("0083;65b2e000;Safari;UUID".utf8), at: quarantined)
        try client.setAttribute(name: "com.apple.quarantine", value: Data("0083;65b2e000;Chrome;UUID".utf8), at: nestedQuarantined)

        let candidates = try DirectoryExpansionService(attributeClient: client).candidates(for: [root])
        let byName = Dictionary(uniqueKeysWithValues: candidates.map { ($0.displayName, $0) })

        XCTAssertEqual(byName["a.pdf"]?.metadata.hasQuarantine, true)
        XCTAssertEqual(byName["a.pdf"]?.isEligible, true)
        XCTAssertEqual(byName["b.txt"]?.metadata.hasQuarantine, false)
        XCTAssertEqual(byName["b.txt"]?.isEligible, false)
        XCTAssertEqual(byName["c.pdf"]?.metadata.hasQuarantine, true)
        XCTAssertEqual(byName["link-to-a"]?.safetyDecision, .refused(.symlinkRefused))
        XCTAssertEqual(byName["link-to-a"]?.isEligible, false)
        XCTAssertTrue(try client.listAttributeNames(at: quarantined).contains("com.apple.quarantine"))
        XCTAssertTrue(try client.listAttributeNames(at: nestedQuarantined).contains("com.apple.quarantine"))
    }
}
