import AppKit
import SwiftUI

@main
struct WelcomerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup("Welcomer") {
            ContentView(state: .shared)
                .frame(minWidth: 640, minHeight: 520)
        }
        .commands {
            WelcomerCommands()
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        Task { @MainActor in
            WelcomerViewState.shared.addURLs(urls)
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}
