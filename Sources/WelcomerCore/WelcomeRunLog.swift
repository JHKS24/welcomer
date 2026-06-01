import Foundation

public enum WelcomeLogStatus: Equatable, Sendable {
    case unblocked
    case skipped
}

public struct WelcomeLogRecord: Identifiable, Equatable, Sendable {
    public var id: UUID
    public var url: URL
    public var status: WelcomeLogStatus
    public var failure: WelcomeFailure?
    public var timestamp: Date

    public init(
        id: UUID = UUID(),
        url: URL,
        status: WelcomeLogStatus,
        failure: WelcomeFailure? = nil,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.url = url
        self.status = status
        self.failure = failure
        self.timestamp = timestamp
    }
}

public struct WelcomeRunLog: Equatable, Sendable {
    public var runID: UUID
    public var startedAt: Date
    public var finishedAt: Date
    public var records: [WelcomeLogRecord]

    public init(
        runID: UUID = UUID(),
        startedAt: Date,
        finishedAt: Date,
        records: [WelcomeLogRecord]
    ) {
        self.runID = runID
        self.startedAt = startedAt
        self.finishedAt = finishedAt
        self.records = records
    }

    public var clipboardString: String {
        let formatter = ISO8601DateFormatter()
        var lines = [
            "Welcomer run: \(runID.uuidString)",
            "Started: \(formatter.string(from: startedAt))",
            "Finished: \(formatter.string(from: finishedAt))",
            ""
        ]

        for record in records {
            switch record.status {
            case .unblocked:
                lines.append("[unblocked] \(record.url.path)")
            case .skipped:
                let reason = record.failure?.localizedReason ?? "알 수 없는 오류"
                lines.append("[skipped: \(reason)] \(record.url.path)")
            }
        }

        return lines.joined(separator: "\n")
    }
}
