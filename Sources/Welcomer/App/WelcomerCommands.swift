import SwiftUI

struct WelcomerCommands: Commands {
    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button(WelcomerViewState.shared.copy.menuOpenFiles) {
                WelcomerViewState.shared.chooseFiles()
            }
            .keyboardShortcut("o", modifiers: [.command])

            Button(WelcomerViewState.shared.copy.menuClearList) {
                WelcomerViewState.shared.clear()
            }
            .keyboardShortcut(.delete, modifiers: [.command])
        }

        CommandMenu(WelcomerViewState.shared.copy.menuSelection) {
            Button(WelcomerViewState.shared.copy.menuSelectAll) {
                WelcomerViewState.shared.selectAllEligible()
            }
            .keyboardShortcut("a", modifiers: [.command])

            Button(WelcomerViewState.shared.copy.menuClearSelection) {
                WelcomerViewState.shared.clearSelection()
            }
            .keyboardShortcut("a", modifiers: [.command, .shift])
        }
    }
}
