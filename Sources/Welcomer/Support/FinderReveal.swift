import AppKit
import Foundation

enum FinderReveal {
    static func reveal(_ urls: [URL]) {
        guard !urls.isEmpty else {
            return
        }
        NSWorkspace.shared.activateFileViewerSelecting(urls)
    }
}
