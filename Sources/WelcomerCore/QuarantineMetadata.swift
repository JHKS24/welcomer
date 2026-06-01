import Foundation

public struct QuarantineMetadata: Equatable, Sendable {
    public var hasQuarantine: Bool
    public var rawValue: String?
    public var flags: String?
    public var quarantineDate: Date?
    public var agentName: String?
    public var quarantineIdentifier: String?
    public var whereFroms: [String]
    public var originDisplayString: String

    public init(
        hasQuarantine: Bool,
        rawValue: String?,
        flags: String?,
        quarantineDate: Date?,
        agentName: String?,
        quarantineIdentifier: String?,
        whereFroms: [String],
        originDisplayString: String
    ) {
        self.hasQuarantine = hasQuarantine
        self.rawValue = rawValue
        self.flags = flags
        self.quarantineDate = quarantineDate
        self.agentName = agentName
        self.quarantineIdentifier = quarantineIdentifier
        self.whereFroms = whereFroms
        self.originDisplayString = originDisplayString
    }
}
