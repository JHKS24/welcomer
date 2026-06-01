import Foundation
import XCTest
@testable import WelcomerCore

final class PathSafetyPolicyTests: XCTestCase {
    func testSystemPathsAreRefused() {
        let policy = PathSafetyPolicy()

        XCTAssertEqual(policy.decision(for: URL(fileURLWithPath: "/System/Library/CoreServices/Finder.app")), .refused(.systemProtectedPath))
        XCTAssertEqual(policy.decision(for: URL(fileURLWithPath: "/usr/bin/codesign")), .refused(.systemProtectedPath))
        XCTAssertEqual(policy.decision(for: URL(fileURLWithPath: "/bin/zsh")), .refused(.systemProtectedPath))
    }

    func testUsrLocalIsAllowedByUsrException() {
        XCTAssertEqual(PathSafetyPolicy().decision(for: URL(fileURLWithPath: "/usr/local/bin/tool")), .allowed)
    }

    func testSymlinkIsRefused() throws {
        let directory = try TemporaryFile.makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let target = directory.appendingPathComponent("target.txt")
        let link = directory.appendingPathComponent("link.txt")
        try Data("target".utf8).write(to: target)
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: target)

        XCTAssertEqual(PathSafetyPolicy().decision(for: link), .refused(.symlinkRefused))
    }

    func testNormalTempFileIsAllowed() throws {
        let url = try TemporaryFile.make()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }

        XCTAssertEqual(PathSafetyPolicy().decision(for: url), .allowed)
    }

    func testKoreanFailureStrings() {
        XCTAssertEqual(PathSafetyFailure.symlinkRefused.localizedReason, "심볼릭 링크는 처리하지 않습니다")
        XCTAssertEqual(PathSafetyFailure.systemProtectedPath.localizedReason, "시스템 보호 폴더의 파일입니다")
        XCTAssertEqual(PathSafetyFailure.readOnlyVolume.localizedReason, "읽기 전용 디스크입니다")
    }
}
