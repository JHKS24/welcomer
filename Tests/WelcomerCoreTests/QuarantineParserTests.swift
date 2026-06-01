import Foundation
import XCTest
@testable import WelcomerCore

final class QuarantineParserTests: XCTestCase {
    func testParsesAgentAndHexTimestamp() throws {
        let metadata = QuarantineParser().parse(
            quarantineData: Data("0083;65b2e000;Safari;2D8C7A4C".utf8),
            whereFromsData: nil
        )

        XCTAssertTrue(metadata.hasQuarantine)
        XCTAssertEqual(metadata.flags, "0083")
        XCTAssertEqual(metadata.agentName, "Safari")
        XCTAssertEqual(metadata.rawValue, "0083;65b2e000;Safari;2D8C7A4C")
        XCTAssertNotNil(metadata.quarantineDate)
    }

    func testParsesWhereFromsBinaryPlist() throws {
        let whereFroms = ["https://example.com/file.pdf", "https://example.com/"]
        let data = try PropertyListSerialization.data(fromPropertyList: whereFroms, format: .binary, options: 0)

        let metadata = QuarantineParser().parse(
            quarantineData: Data("0083;65b2e000;Safari;2D8C7A4C".utf8),
            whereFromsData: data
        )

        XCTAssertEqual(metadata.whereFroms, whereFroms)
        XCTAssertEqual(metadata.originDisplayString, "example.com")
    }

    func testMissingQuarantineStillReportsWhereFroms() throws {
        let data = try PropertyListSerialization.data(fromPropertyList: ["https://downloads.example.com/file.pdf"], format: .binary, options: 0)
        let metadata = QuarantineParser().parse(quarantineData: nil, whereFromsData: data)

        XCTAssertFalse(metadata.hasQuarantine)
        XCTAssertEqual(metadata.originDisplayString, "downloads.example.com")
    }
}
