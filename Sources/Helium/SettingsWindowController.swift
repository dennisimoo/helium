import AppKit
import SwiftUI

class SettingsWindowController: NSObject {
    private var panel: NSPanel?

    var isVisible: Bool { panel?.isVisible ?? false }

    override init() {
        super.init()
        buildPanel()
    }

    private func buildPanel() {
        let screen = NSScreen.main ?? NSScreen.screens[0]
        let sf = screen.frame
        let w: CGFloat = 420
        let h: CGFloat = 340

        // NOT nonactivatingPanel — settings needs keyboard input
        let p = NSPanel(
            contentRect: NSRect(x: sf.midX - w/2, y: sf.midY - h/2, width: w, height: h),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        p.level = .floating
        p.backgroundColor = .clear
        p.isOpaque = false
        p.hasShadow = true
        p.isMovableByWindowBackground = true

        let host = NSHostingView(
            rootView: SettingsView().environmentObject(AppState.shared)
        )
        host.frame = NSRect(origin: .zero, size: CGSize(width: w, height: h))
        host.wantsLayer = true
        host.layer?.cornerRadius = 14
        host.layer?.masksToBounds = true
        p.contentView = host
        panel = p
    }

    func show() {
        panel?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func hide() {
        panel?.orderOut(nil)
    }
}
