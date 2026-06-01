import AppKit
import Foundation
import WelcomerCore

enum WelcomerScreenState: Equatable {
    case empty
    case review([ReviewCandidate])
    case result(WelcomeRunLog)
}

@MainActor
final class WelcomerViewState: ObservableObject {
    static let shared = WelcomerViewState()

    @Published private(set) var screenState: WelcomerScreenState = .empty
    @Published var selectedCandidateIDs: Set<ReviewCandidate.ID> = []
    @Published var isDropTargeted = false
    @Published var showingConfirm = false
    @Published var alertMessage: String?
    @Published var language: AppLanguage {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: AppLanguage.defaultsKey)
        }
    }

    private let expansionService: DirectoryExpansionService
    private let unblockService: WelcomeService
    private let scopedAccess = SecurityScopedAccessStore()

    init(
        expansionService: DirectoryExpansionService = DirectoryExpansionService(),
        unblockService: WelcomeService = WelcomeService()
    ) {
        let savedLanguage = UserDefaults.standard
            .string(forKey: AppLanguage.defaultsKey)
            .flatMap(AppLanguage.init(rawValue:)) ?? .system
        language = savedLanguage
        self.expansionService = expansionService
        self.unblockService = unblockService
    }

    var copy: AppCopy {
        AppCopy(language: language)
    }

    var reviewCandidates: [ReviewCandidate] {
        if case let .review(candidates) = screenState {
            candidates
        } else {
            []
        }
    }

    var resultLog: WelcomeRunLog? {
        if case let .result(log) = screenState {
            log
        } else {
            nil
        }
    }

    var selectedEligibleCount: Int {
        reviewCandidates.filter { $0.isEligible && selectedCandidateIDs.contains($0.id) }.count
    }

    var eligibleCount: Int {
        reviewCandidates.filter(\.isEligible).count
    }

    var primaryActionEnabled: Bool {
        selectedEligibleCount > 0
    }

    func chooseFiles() {
        addURLs(FilePickerCoordinator.chooseURLs(copy: copy))
    }

    func addURLs(_ urls: [URL]) {
        guard !urls.isEmpty else {
            return
        }

        scopedAccess.retain(urls)

        do {
            let incoming = try expansionService.candidates(for: urls)
            let merged = mergeCandidates(current: reviewCandidates, incoming: incoming)
            screenState = .review(merged)
            selectedCandidateIDs = Set(merged.filter(\.isEligible).map(\.id))
        } catch DirectoryExpansionError.tooManyItems(let limit) {
            alertMessage = copy.tooManyItems(limit: limit)
        } catch {
            alertMessage = copy.readError(error)
        }
    }

    func requestUnblockConfirmation() {
        guard primaryActionEnabled else {
            return
        }
        showingConfirm = true
    }

    func applySelected() {
        let selected = reviewCandidates.filter { candidate in
            candidate.isEligible && selectedCandidateIDs.contains(candidate.id)
        }
        guard !selected.isEmpty else {
            return
        }

        let log = unblockService.unblock(candidates: selected)
        selectedCandidateIDs.removeAll()
        screenState = .result(log)
    }

    func selectAllEligible() {
        selectedCandidateIDs = Set(reviewCandidates.filter(\.isEligible).map(\.id))
    }

    func clearSelection() {
        selectedCandidateIDs.removeAll()
    }

    func clear() {
        selectedCandidateIDs.removeAll()
        screenState = .empty
        scopedAccess.releaseAll()
    }

    func retryFailures() {
        guard let log = resultLog else {
            return
        }
        let urls = log.records
            .filter { $0.status == .skipped }
            .map(\.url)
        addURLs(urls)
    }

    func copyLogToClipboard() {
        guard let log = resultLog else {
            return
        }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(copy.clipboardString(for: log), forType: .string)
    }

    func revealResultsInFinder() {
        guard let log = resultLog else {
            return
        }
        let urls = log.records
            .filter { $0.status == .unblocked }
            .map(\.url)
        FinderReveal.reveal(urls)
    }

    private func mergeCandidates(current: [ReviewCandidate], incoming: [ReviewCandidate]) -> [ReviewCandidate] {
        var merged: [ReviewCandidate] = []
        var seen = Set<String>()

        for candidate in current + incoming {
            let key = candidate.url.standardizedFileURL.path
            if seen.insert(key).inserted {
                merged.append(candidate)
            }
        }

        return merged.sorted {
            if $0.parentPath == $1.parentPath {
                return $0.displayName.localizedStandardCompare($1.displayName) == .orderedAscending
            }
            return $0.parentPath.localizedStandardCompare($1.parentPath) == .orderedAscending
        }
    }
}
