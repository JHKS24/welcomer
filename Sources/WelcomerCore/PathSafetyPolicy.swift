import Foundation

public enum PathSafetyFailure: Equatable, Sendable {
    case symlinkRefused
    case systemProtectedPath
    case readOnlyVolume

    public var localizedReason: String {
        switch self {
        case .symlinkRefused:
            "심볼릭 링크는 처리하지 않습니다"
        case .systemProtectedPath:
            "시스템 보호 폴더의 파일입니다"
        case .readOnlyVolume:
            "읽기 전용 디스크입니다"
        }
    }
}

public enum PathSafetyDecision: Equatable, Sendable {
    case allowed
    case refused(PathSafetyFailure)
}

public struct PathSafetyPolicy: Sendable {
    public init() {}

    public func decision(for url: URL) -> PathSafetyDecision {
        let standardized = url.standardizedFileURL
        let path = standardized.path

        if isProtectedSystemPath(path) {
            return .refused(.systemProtectedPath)
        }

        if isSymbolicLink(standardized) {
            return .refused(.symlinkRefused)
        }

        if isReadOnlyVolume(standardized) {
            return .refused(.readOnlyVolume)
        }

        return .allowed
    }

    private func isProtectedSystemPath(_ path: String) -> Bool {
        if path == "/System" || path.hasPrefix("/System/") {
            return true
        }
        if path == "/usr" || path.hasPrefix("/usr/") {
            return !(path == "/usr/local" || path.hasPrefix("/usr/local/"))
        }
        if path == "/bin" || path.hasPrefix("/bin/") {
            return true
        }
        if path == "/sbin" || path.hasPrefix("/sbin/") {
            return true
        }
        if path == "/private/etc" || path.hasPrefix("/private/etc/") {
            return true
        }
        if path == "/Library/Apple" || path.hasPrefix("/Library/Apple/") {
            return true
        }
        if path == "/Library/SystemExtensions" || path.hasPrefix("/Library/SystemExtensions/") {
            return true
        }
        if path == "/Library/Extensions" || path.hasPrefix("/Library/Extensions/") {
            return true
        }
        return false
    }

    private func isSymbolicLink(_ url: URL) -> Bool {
        (try? url.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink) == true
    }

    private func isReadOnlyVolume(_ url: URL) -> Bool {
        (try? url.resourceValues(forKeys: [.volumeIsReadOnlyKey]).volumeIsReadOnly) == true
    }
}
