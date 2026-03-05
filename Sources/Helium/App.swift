import SwiftUI

@main
struct HeliumApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // No main window — AppDelegate handles all windows
        Settings { EmptyView() }
    }
}
