import Foundation
import WelcomerCore

enum AppLanguage: String, CaseIterable, Identifiable {
    static let defaultsKey = "WelcomerLanguage"

    case system
    case english
    case korean

    var id: String { rawValue }

    func displayName(in interfaceLanguage: AppLanguage) -> String {
        let isKoreanInterface = interfaceLanguage.resolved == .korean

        switch self {
        case .system:
            return isKoreanInterface ? "시스템" : "System"
        case .english:
            return isKoreanInterface ? "영어" : "English"
        case .korean:
            return "한국어"
        }
    }

    var resolved: AppLanguage {
        switch self {
        case .system:
            Locale.current.language.languageCode?.identifier == "ko" ? .korean : .english
        case .english, .korean:
            self
        }
    }
}

struct AppCopy {
    var language: AppLanguage

    private var resolved: AppLanguage {
        language.resolved
    }

    var dropHeadline: String {
        switch resolved {
        case .korean:
            "신뢰하는 파일을 여기에 놓으세요"
        case .english:
            "Drop trusted files here"
        case .system:
            ""
        }
    }

    var languagePickerLabel: String {
        resolved == .korean ? "언어" : "Language"
    }

    var dropSubheadline: String {
        switch resolved {
        case .korean:
            "신뢰하는 파일만 추가하세요. Gatekeeper가 붙인 격리 표시(com.apple.quarantine)만 제거합니다."
        case .english:
            "Add only files you trust. Welcomer removes only the Gatekeeper quarantine flag (com.apple.quarantine)."
        case .system:
            ""
        }
    }

    var chooseFiles: String {
        switch resolved {
        case .korean:
            "파일 선택..."
        case .english:
            "Choose files..."
        case .system:
            ""
        }
    }

    var ok: String {
        resolved == .korean ? "확인" : "OK"
    }

    var dragOverHeadline: String {
        switch resolved {
        case .korean:
            "여기에 놓아 검토하기"
        case .english:
            "Drop to review"
        case .system:
            ""
        }
    }

    var howItWorks: String {
        switch resolved {
        case .korean:
            "동작 방식"
        case .english:
            "How it works"
        case .system:
            ""
        }
    }

    var howItWorksHelp: String {
        switch resolved {
        case .korean:
            "검토 후 선택한 항목에서 com.apple.quarantine 속성만 제거합니다."
        case .english:
            "After review, Welcomer removes only com.apple.quarantine from selected items."
        case .system:
            ""
        }
    }

    var menuOpenFiles: String {
        resolved == .korean ? "파일 열기..." : "Open Files..."
    }

    var menuClearList: String {
        resolved == .korean ? "목록 비우기" : "Clear List"
    }

    var menuSelection: String {
        resolved == .korean ? "선택" : "Selection"
    }

    var menuSelectAll: String {
        resolved == .korean ? "모두 선택" : "Select All"
    }

    var menuClearSelection: String {
        resolved == .korean ? "선택 해제" : "Clear Selection"
    }

    var dropAccessibilityLabel: String {
        switch resolved {
        case .korean:
            "신뢰하는 파일을 놓는 영역"
        case .english:
            "Drop area for trusted files"
        case .system:
            ""
        }
    }

    var dropAccessibilityHint: String {
        switch resolved {
        case .korean:
            "Return 키를 누르면 파일 선택 대화상자가 열립니다"
        case .english:
            "Press Return to open the file chooser"
        case .system:
            ""
        }
    }

    var reviewTitle: String {
        switch resolved {
        case .korean:
            "격리 표시 제거 미리보기"
        case .english:
            "Quarantine removal preview"
        case .system:
            ""
        }
    }

    func selectedCounter(selected: Int, total: Int) -> String {
        switch resolved {
        case .korean:
            "선택됨 \(selected) / 전체 \(total)"
        case .english:
            "Selected \(selected) / \(total)"
        case .system:
            ""
        }
    }

    var caution: String {
        switch resolved {
        case .korean:
            "이 앱은 com.apple.quarantine 속성만 제거합니다. macOS의 다른 보안 기능은 그대로 유지됩니다."
        case .english:
            "This app removes only com.apple.quarantine. Other macOS security features remain unchanged."
        case .system:
            ""
        }
    }

    var fileColumn: String {
        resolved == .korean ? "파일" : "File"
    }

    var originColumn: String {
        resolved == .korean ? "출처" : "Origin"
    }

    var statusColumn: String {
        resolved == .korean ? "격리 상태" : "Quarantine"
    }

    var addMore: String {
        resolved == .korean ? "다른 파일 추가..." : "Add more..."
    }

    var cancel: String {
        resolved == .korean ? "취소" : "Cancel"
    }

    var unblockSelected: String {
        resolved == .korean ? "선택 항목 격리 표시 제거" : "Remove quarantine"
    }

    var confirmTitle: String {
        switch resolved {
        case .korean:
            "선택한 항목의 격리 표시를 제거할까요?"
        case .english:
            "Remove the quarantine flag from selected items?"
        case .system:
            ""
        }
    }

    var confirmBody: String {
        switch resolved {
        case .korean:
            "이 파일들이 신뢰할 수 있는 출처에서 받은 것인지 다시 확인하세요. 이 작업은 되돌릴 수 없습니다."
        case .english:
            "Make sure these files came from a source you trust. This action cannot be undone."
        case .system:
            ""
        }
    }

    var confirmUnblock: String {
        resolved == .korean ? "제거" : "Remove"
    }

    var statusQuarantined: String {
        resolved == .korean ? "격리됨" : "Quarantined"
    }

    var statusNoQuarantine: String {
        resolved == .korean ? "격리 표시 없음" : "No quarantine flag"
    }

    var statusCannotProcess: String {
        resolved == .korean ? "처리 불가" : "Cannot process"
    }

    var originMissing: String {
        resolved == .korean ? "출처 정보 없음" : "Unknown origin"
    }

    var successSection: String {
        resolved == .korean ? "완료" : "Completed"
    }

    var failedSection: String {
        resolved == .korean ? "처리하지 못함" : "Not processed"
    }

    func successHeadline(count: Int) -> String {
        switch resolved {
        case .korean:
            "\(count)개 파일 격리 표시 제거 완료"
        case .english:
            "Quarantine removed from \(count) file\(count == 1 ? "" : "s")"
        case .system:
            ""
        }
    }

    func mixedHeadline(total: Int, successful: Int) -> String {
        switch resolved {
        case .korean:
            "\(total)개 중 \(successful)개 격리 표시 제거됨"
        case .english:
            "Quarantine removed from \(successful) of \(total) items"
        case .system:
            ""
        }
    }

    var allFailedHeadline: String {
        resolved == .korean ? "격리 표시를 제거하지 못했습니다" : "Could not remove quarantine"
    }

    var successSubheadline: String {
        resolved == .korean ? "이제 Finder에서 평소처럼 열 수 있습니다." : "You can now open the files normally in Finder."
    }

    var failedSubheadline: String {
        resolved == .korean ? "처리하지 못한 항목은 아래 이유를 확인하세요." : "Review the reason for each item below."
    }

    var revealInFinder: String {
        resolved == .korean ? "Finder에서 보기" : "Show in Finder"
    }

    var logCopy: String {
        resolved == .korean ? "로그 복사" : "Copy log"
    }

    var retry: String {
        resolved == .korean ? "다시 시도" : "Retry"
    }

    var addOtherFiles: String {
        resolved == .korean ? "다른 파일 추가" : "Add files"
    }

    var done: String {
        resolved == .korean ? "완료" : "Done"
    }

    var close: String {
        resolved == .korean ? "닫기" : "Close"
    }

    var openPanelPrompt: String {
        resolved == .korean ? "추가" : "Add"
    }

    var openPanelMessage: String {
        resolved == .korean ? "검토할 파일 또는 폴더를 선택하세요." : "Choose files or folders to review."
    }

    var alertTitle: String {
        "Welcomer"
    }

    func tooManyItems(limit: Int) -> String {
        switch resolved {
        case .korean:
            "항목이 너무 많습니다. 최대 \(limit)개까지 검토할 수 있습니다."
        case .english:
            "Too many items. Welcomer can review up to \(limit) items at once."
        case .system:
            ""
        }
    }

    func readError(_ error: Error) -> String {
        switch resolved {
        case .korean:
            "파일을 읽지 못했습니다: \(error)"
        case .english:
            "Could not read the file: \(error)"
        case .system:
            ""
        }
    }

    func originDisplay(for metadata: QuarantineMetadata) -> String {
        for value in metadata.whereFroms {
            if let url = URL(string: value), let host = url.host, !host.isEmpty {
                return host
            }
            if !value.isEmpty {
                return value
            }
        }

        if let agentName = metadata.agentName, !agentName.isEmpty {
            return resolved == .korean ? "\(agentName)로 다운로드" : "Downloaded with \(agentName)"
        }

        return originMissing
    }

    func safetyReason(_ failure: PathSafetyFailure) -> String {
        switch failure {
        case .symlinkRefused:
            resolved == .korean ? "심볼릭 링크는 처리하지 않습니다" : "Symbolic links are not processed"
        case .systemProtectedPath:
            resolved == .korean ? "시스템 보호 폴더의 파일입니다" : "This file is in a protected system location"
        case .readOnlyVolume:
            resolved == .korean ? "읽기 전용 디스크입니다" : "The volume is read-only"
        }
    }

    func unblockFailureReason(_ failure: WelcomeFailure?) -> String {
        guard let failure else {
            return resolved == .korean ? "알 수 없는 오류 - 로그를 확인하세요" : "Unknown error - check the log"
        }

        switch failure {
        case .notFound:
            return resolved == .korean ? "파일을 찾을 수 없습니다" : "File not found"
        case .noWritePermission:
            return resolved == .korean ? "쓰기 권한이 없습니다" : "No write permission"
        case .symlinkRefused:
            return resolved == .korean ? "심볼릭 링크는 처리하지 않습니다" : "Symbolic links are not processed"
        case .systemProtectedPath:
            return resolved == .korean ? "시스템 보호 폴더의 파일입니다" : "This file is in a protected system location"
        case .readOnlyVolume:
            return resolved == .korean ? "읽기 전용 디스크입니다" : "The volume is read-only"
        case .notQuarantined:
            return statusNoQuarantine
        case .unknown:
            return resolved == .korean ? "알 수 없는 오류 - 로그를 확인하세요" : "Unknown error - check the log"
        }
    }

    func rowAccessibilityLabel(candidate: ReviewCandidate, status: String) -> String {
        switch resolved {
        case .korean:
            "\(candidate.displayName), \(status), 출처 \(originDisplay(for: candidate.metadata))"
        case .english:
            "\(candidate.displayName), \(status), origin \(originDisplay(for: candidate.metadata))"
        case .system:
            ""
        }
    }

    func clipboardString(for log: WelcomeRunLog) -> String {
        let formatter = ISO8601DateFormatter()
        var lines = [
            "Welcomer run: \(log.runID.uuidString)",
            "Started: \(formatter.string(from: log.startedAt))",
            "Finished: \(formatter.string(from: log.finishedAt))",
            ""
        ]

        for record in log.records {
            switch record.status {
            case .unblocked:
                lines.append("[unblocked] \(record.url.path)")
            case .skipped:
                lines.append("[skipped: \(unblockFailureReason(record.failure))] \(record.url.path)")
            }
        }

        return lines.joined(separator: "\n")
    }
}
