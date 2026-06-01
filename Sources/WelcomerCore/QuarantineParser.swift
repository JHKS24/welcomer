import Foundation

public struct QuarantineParser: Sendable {
    public init() {}

    public func parse(quarantineData: Data?, whereFromsData: Data?) -> QuarantineMetadata {
        let rawValue = quarantineData.flatMap { String(data: $0, encoding: .utf8) }
        let parts = rawValue?.split(separator: ";", omittingEmptySubsequences: false).map(String.init) ?? []
        let flags = nonEmptyPart(parts, at: 0)
        let quarantineDate = nonEmptyPart(parts, at: 1).flatMap { Int($0, radix: 16) }.map {
            Date(timeIntervalSinceReferenceDate: TimeInterval($0))
        }
        let agentName = nonEmptyPart(parts, at: 2)
        let identifier = nonEmptyPart(parts, at: 3)
        let whereFroms = parseWhereFroms(whereFromsData)
        let origin = originDisplayString(whereFroms: whereFroms, agentName: agentName)

        return QuarantineMetadata(
            hasQuarantine: rawValue != nil,
            rawValue: rawValue,
            flags: flags,
            quarantineDate: quarantineDate,
            agentName: agentName,
            quarantineIdentifier: identifier,
            whereFroms: whereFroms,
            originDisplayString: origin
        )
    }

    private func nonEmptyPart(_ parts: [String], at index: Int) -> String? {
        guard parts.indices.contains(index) else {
            return nil
        }
        let value = parts[index]
        return value.isEmpty ? nil : value
    }

    private func parseWhereFroms(_ data: Data?) -> [String] {
        guard let data else {
            return []
        }
        let propertyList = try? PropertyListSerialization.propertyList(from: data, format: nil)
        return propertyList as? [String] ?? []
    }

    private func originDisplayString(whereFroms: [String], agentName: String?) -> String {
        for value in whereFroms {
            if let url = URL(string: value), let host = url.host, !host.isEmpty {
                return host
            }
            if !value.isEmpty {
                return value
            }
        }
        if let agentName, !agentName.isEmpty {
            return "\(agentName)로 다운로드"
        }
        return "출처 정보 없음"
    }
}
