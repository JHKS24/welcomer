import Foundation

public enum WelcomeFailure: Equatable, Sendable {
    case notFound
    case noWritePermission
    case symlinkRefused
    case systemProtectedPath
    case readOnlyVolume
    case notQuarantined
    case unknown(String)

    public var localizedReason: String {
        switch self {
        case .notFound:
            "파일을 찾을 수 없습니다"
        case .noWritePermission:
            "쓰기 권한이 없습니다"
        case .symlinkRefused:
            "심볼릭 링크는 처리하지 않습니다"
        case .systemProtectedPath:
            "시스템 보호 폴더의 파일입니다"
        case .readOnlyVolume:
            "읽기 전용 디스크입니다"
        case .notQuarantined:
            "격리 표시 없음"
        case .unknown:
            "알 수 없는 오류 - 로그를 확인하세요"
        }
    }
}

public struct WelcomedRecord: Equatable, Sendable {
    public var url: URL
    public var unblockedAt: Date

    public init(url: URL, unblockedAt: Date = Date()) {
        self.url = url
        self.unblockedAt = unblockedAt
    }
}

public enum WelcomeOutcome: Equatable, Sendable {
    case unblocked(WelcomedRecord)
    case skipped(URL, WelcomeFailure)
}

public struct WelcomeService: Sendable {
    private let attributeClient: any ExtendedAttributeClient
    private let policy: PathSafetyPolicy

    public init(
        attributeClient: any ExtendedAttributeClient = SystemExtendedAttributeClient(),
        policy: PathSafetyPolicy = PathSafetyPolicy()
    ) {
        self.attributeClient = attributeClient
        self.policy = policy
    }

    public func unblock(candidates: [ReviewCandidate]) -> WelcomeRunLog {
        let started = Date()
        let records = candidates.map { candidate in
            unblock(candidate: candidate)
        }
        return WelcomeRunLog(startedAt: started, finishedAt: Date(), records: records)
    }

    private func unblock(candidate: ReviewCandidate) -> WelcomeLogRecord {
        let url = candidate.url

        guard FileManager.default.fileExists(atPath: url.path) else {
            return WelcomeLogRecord(url: url, status: .skipped, failure: .notFound)
        }

        switch policy.decision(for: url) {
        case .allowed:
            break
        case .refused(.symlinkRefused):
            return WelcomeLogRecord(url: url, status: .skipped, failure: .symlinkRefused)
        case .refused(.systemProtectedPath):
            return WelcomeLogRecord(url: url, status: .skipped, failure: .systemProtectedPath)
        case .refused(.readOnlyVolume):
            return WelcomeLogRecord(url: url, status: .skipped, failure: .readOnlyVolume)
        }

        guard (try? attributeClient.listAttributeNames(at: url).contains(WelcomerAttribute.quarantine)) == true else {
            return WelcomeLogRecord(url: url, status: .skipped, failure: .notQuarantined)
        }

        do {
            try attributeClient.removeAttribute(name: WelcomerAttribute.quarantine, at: url)
            return WelcomeLogRecord(url: url, status: .unblocked)
        } catch let error as ExtendedAttributeError where error.errnoCode == EACCES || error.errnoCode == EPERM {
            return WelcomeLogRecord(url: url, status: .skipped, failure: .noWritePermission)
        } catch {
            return WelcomeLogRecord(url: url, status: .skipped, failure: .unknown(String(describing: error)))
        }
    }
}
