import Foundation

public enum DirectoryExpansionError: Error, Equatable, Sendable {
    case tooManyItems(limit: Int)
}

public struct ReviewCandidate: Identifiable, Equatable, Sendable {
    public var id: UUID
    public var url: URL
    public var displayName: String
    public var parentPath: String
    public var metadata: QuarantineMetadata
    public var safetyDecision: PathSafetyDecision

    public var isEligible: Bool {
        metadata.hasQuarantine && safetyDecision == .allowed
    }

    public init(
        id: UUID = UUID(),
        url: URL,
        displayName: String,
        parentPath: String,
        metadata: QuarantineMetadata,
        safetyDecision: PathSafetyDecision
    ) {
        self.id = id
        self.url = url
        self.displayName = displayName
        self.parentPath = parentPath
        self.metadata = metadata
        self.safetyDecision = safetyDecision
    }
}

public struct DirectoryExpansionService: Sendable {
    private let attributeClient: any ExtendedAttributeClient
    private let parser: QuarantineParser
    private let policy: PathSafetyPolicy
    private let limit: Int

    public init(
        attributeClient: any ExtendedAttributeClient = SystemExtendedAttributeClient(),
        parser: QuarantineParser = QuarantineParser(),
        policy: PathSafetyPolicy = PathSafetyPolicy(),
        limit: Int = 5_000
    ) {
        self.attributeClient = attributeClient
        self.parser = parser
        self.policy = policy
        self.limit = limit
    }

    public func candidates(for roots: [URL]) throws -> [ReviewCandidate] {
        var urls: [URL] = []
        var seen = Set<String>()

        for root in roots {
            try append(root, to: &urls, seen: &seen)
            if isDirectory(root), !isSymlink(root) {
                try enumerateDirectory(root, urls: &urls, seen: &seen)
            }
        }

        return try urls
            .map(candidate(for:))
            .sorted {
                if $0.parentPath == $1.parentPath {
                    return $0.displayName.localizedStandardCompare($1.displayName) == .orderedAscending
                }
                return $0.parentPath.localizedStandardCompare($1.parentPath) == .orderedAscending
            }
    }

    private func append(_ url: URL, to urls: inout [URL], seen: inout Set<String>) throws {
        guard urls.count < limit else {
            throw DirectoryExpansionError.tooManyItems(limit: limit)
        }
        let standardized = url.standardizedFileURL
        guard seen.insert(standardized.path).inserted else {
            return
        }
        urls.append(standardized)
    }

    private func enumerateDirectory(_ root: URL, urls: inout [URL], seen: inout Set<String>) throws {
        let keys: [URLResourceKey] = [.isDirectoryKey, .isSymbolicLinkKey, .volumeIsReadOnlyKey]
        guard let enumerator = FileManager.default.enumerator(
            at: root,
            includingPropertiesForKeys: keys,
            options: [.skipsPackageDescendants]
        ) else {
            return
        }

        for case let url as URL in enumerator {
            try append(url, to: &urls, seen: &seen)
        }
    }

    private func candidate(for url: URL) throws -> ReviewCandidate {
        let quarantineData = try? attributeClient.readAttribute(name: WelcomerAttribute.quarantine, at: url)
        let whereFromsData = try? attributeClient.readAttribute(name: WelcomerAttribute.whereFroms, at: url)
        let metadata = parser.parse(quarantineData: quarantineData, whereFromsData: whereFromsData)

        return ReviewCandidate(
            url: url,
            displayName: FileManager.default.displayName(atPath: url.path),
            parentPath: url.deletingLastPathComponent().path,
            metadata: metadata,
            safetyDecision: policy.decision(for: url)
        )
    }

    private func isDirectory(_ url: URL) -> Bool {
        (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true
    }

    private func isSymlink(_ url: URL) -> Bool {
        (try? url.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink) == true
    }
}
