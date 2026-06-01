import AppKit
import Foundation

@MainActor
enum FilePickerCoordinator {
    static func chooseURLs(copy: AppCopy) -> [URL] {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseFiles = true
        panel.canChooseDirectories = true
        panel.resolvesAliases = false
        panel.prompt = copy.openPanelPrompt
        panel.message = copy.openPanelMessage

        return panel.runModal() == .OK ? panel.urls : []
    }
}
