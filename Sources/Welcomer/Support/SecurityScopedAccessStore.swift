import Foundation

final class SecurityScopedAccessStore {
    private struct Entry {
        var url: URL
        var didStartAccessing: Bool
    }

    private var entriesByPath: [String: Entry] = [:]

    func retain(_ urls: [URL]) {
        for url in urls {
            let standardized = url.standardizedFileURL
            let key = standardized.path
            guard entriesByPath[key] == nil else {
                continue
            }
            entriesByPath[key] = Entry(
                url: url,
                didStartAccessing: url.startAccessingSecurityScopedResource()
            )
        }
    }

    func releaseAll() {
        for entry in entriesByPath.values where entry.didStartAccessing {
            entry.url.stopAccessingSecurityScopedResource()
        }
        entriesByPath.removeAll()
    }

    deinit {
        releaseAll()
    }
}
