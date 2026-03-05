import AppKit
import SwiftUI
import Combine

private let kFrameKey = "helium_overlay_frame"
private let kResetMinutes: Double = 5

class OverlayWindowController: NSObject {
    private var panel: DraggablePanel?
    private var escMonitor: Any?
    private var cancellables = Set<AnyCancellable>()
    private var resetTimer: Timer?

    var isVisible: Bool { panel?.isVisible ?? false }

    override init() {
        super.init()
        buildPanel()
        observeLoadingFinished()
    }

    private func buildPanel() {
        let screen = NSScreen.main ?? NSScreen.screens[0]
        let sf = screen.frame
        let w: CGFloat = 480
        let h: CGFloat = 340

        var origin = CGPoint(x: sf.midX - w/2, y: sf.midY - h/2)
        if let saved = UserDefaults.standard.string(forKey: kFrameKey) {
            let r = NSRectFromString(saved)
            if r.width > 0 { origin = r.origin }
        }

        let p = DraggablePanel(
            contentRect: NSRect(origin: origin, size: CGSize(width: w, height: h)),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        p.isFloatingPanel = true
        p.level = .floating
        p.backgroundColor = .clear
        p.isOpaque = false
        p.hasShadow = true
        p.isMovableByWindowBackground = true
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        p.acceptsMouseMovedEvents = true
        p.onMoved = { frame in
            UserDefaults.standard.set(NSStringFromRect(frame), forKey: kFrameKey)
        }

        let host = NSHostingView(
            rootView: OverlayView().environmentObject(AppState.shared)
        )
        host.frame = NSRect(origin: .zero, size: CGSize(width: w, height: h))
        host.wantsLayer = true
        host.layer?.cornerRadius = 14
        host.layer?.masksToBounds = true
        p.contentView = host
        panel = p
    }

    private func observeLoadingFinished() {}

    func show() {
        panel?.orderFrontRegardless()
        escMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.keyCode == 53 { self?.hide(); return nil }
            return event
        }
        scheduleResetTimer()
    }

    func hide() {
        OpenAIService.shared.stop()
        panel?.orderOut(nil)
        if let m = escMonitor { NSEvent.removeMonitor(m); escMonitor = nil }
        scheduleResetTimer()
    }

    private func scheduleResetTimer() {
        resetTimer?.invalidate()
        resetTimer = Timer.scheduledTimer(withTimeInterval: kResetMinutes * 60, repeats: false) { [weak self] _ in
            DispatchQueue.main.async { self?.resetAndCenter() }
        }
    }

    private func resetAndCenter() {
        AppState.shared.streamingText = ""
        guard let screen = NSScreen.main, let p = panel else { return }
        let sf = screen.frame
        let origin = CGPoint(x: sf.midX - p.frame.width/2, y: sf.midY - p.frame.height/2)
        p.setFrameOrigin(origin)
        UserDefaults.standard.set(NSStringFromRect(p.frame), forKey: kFrameKey)
    }
}

class DraggablePanel: NSPanel {
    var onMoved: ((NSRect) -> Void)?
    override func mouseUp(with event: NSEvent) {
        super.mouseUp(with: event)
        onMoved?(frame)
    }
}
