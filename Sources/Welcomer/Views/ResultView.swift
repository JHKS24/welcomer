import SwiftUI
import WelcomerCore

struct ResultView: View {
    @ObservedObject var state: WelcomerViewState
    let log: WelcomeRunLog

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: failedRecords.isEmpty ? "checkmark.seal" : "exclamationmark.triangle")
                .font(.system(size: 42, weight: .regular))
                .foregroundStyle(failedRecords.isEmpty ? Color.green : Color.orange)

            Text(headline)
                .font(.title2.weight(.semibold))

            Text(failedRecords.isEmpty ? state.copy.successSubheadline : state.copy.failedSubheadline)
                .foregroundStyle(.secondary)

            List {
                if !successfulRecords.isEmpty {
                    Section(state.copy.successSection) {
                        ForEach(successfulRecords) { record in
                            ResultRow(state: state, record: record)
                        }
                    }
                }

                if !failedRecords.isEmpty {
                    Section(state.copy.failedSection) {
                        ForEach(failedRecords) { record in
                            ResultRow(state: state, record: record)
                        }
                    }
                }
            }
            .frame(minHeight: 180)

            HStack {
                if failedRecords.isEmpty {
                    Button(state.copy.revealInFinder) {
                        state.revealResultsInFinder()
                    }
                } else {
                    Button(state.copy.logCopy) {
                        state.copyLogToClipboard()
                    }

                    Button(state.copy.retry) {
                        state.retryFailures()
                    }
                }

                Spacer()

                Button(state.copy.addOtherFiles) {
                    state.chooseFiles()
                }

                Button(failedRecords.isEmpty ? state.copy.done : state.copy.close) {
                    state.clear()
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    private var successfulRecords: [WelcomeLogRecord] {
        log.records.filter { $0.status == .unblocked }
    }

    private var failedRecords: [WelcomeLogRecord] {
        log.records.filter { $0.status == .skipped }
    }

    private var headline: String {
        if failedRecords.isEmpty {
            return state.copy.successHeadline(count: successfulRecords.count)
        }
        if successfulRecords.isEmpty {
            return state.copy.allFailedHeadline
        }
        return state.copy.mixedHeadline(total: log.records.count, successful: successfulRecords.count)
    }
}

private struct ResultRow: View {
    @ObservedObject var state: WelcomerViewState
    let record: WelcomeLogRecord

    var body: some View {
        HStack(spacing: 10) {
            Image(nsImage: NSWorkspace.shared.icon(forFile: record.url.path))
                .resizable()
                .frame(width: 24, height: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(record.url.lastPathComponent)
                    .lineLimit(1)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
        }
    }

    private var detail: String {
        switch record.status {
        case .unblocked:
            return record.url.deletingLastPathComponent().path
        case .skipped:
            return state.copy.unblockFailureReason(record.failure)
        }
    }
}
