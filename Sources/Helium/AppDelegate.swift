import AppKit
import Carbon.HIToolbox

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var hotKeyRef1: EventHotKeyRef?
    var hotKeyRef2: EventHotKeyRef?
    var overlayController: OverlayWindowController?
    var quickController: QuickAnswerController?
    var settingsController: SettingsWindowController?
    var eventHandler: EventHandlerRef?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        setupMenuBar()
        setupHotKeys()
    }

    func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem?.button?.image = NSImage(systemSymbolName: "sparkles", accessibilityDescription: "Helium")
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Settings…", action: #selector(openSettings), keyEquivalent: ","))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit Helium", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        statusItem?.menu = menu
    }

    @objc func openSettings() {
        if settingsController == nil { settingsController = SettingsWindowController() }
        settingsController?.show()
    }

    func setupHotKeys() {
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let selfPtr = Unmanaged.passUnretained(self).toOpaque()
        InstallEventHandler(GetApplicationEventTarget(), { _, event, userData -> OSStatus in
            guard let ptr = userData else { return noErr }
            let del = Unmanaged<AppDelegate>.fromOpaque(ptr).takeUnretainedValue()
            var hkID = EventHotKeyID()
            GetEventParameter(event, EventParamName(kEventParamDirectObject),
                              EventParamType(typeEventHotKeyID), nil,
                              MemoryLayout<EventHotKeyID>.size, nil, &hkID)
            if hkID.id == 1 { del.mainHotKeyFired() }
            if hkID.id == 2 { del.quickHotKeyFired() }
            return noErr
        }, 1, &eventType, selfPtr, &eventHandler)

        var id1 = EventHotKeyID(signature: OSType(0x484C494D), id: 1)
        RegisterEventHotKey(49, UInt32(controlKey), id1, GetApplicationEventTarget(), 0, &hotKeyRef1)

        var id2 = EventHotKeyID(signature: OSType(0x484C494D), id: 2)
        RegisterEventHotKey(1, UInt32(controlKey | optionKey), id2, GetApplicationEventTarget(), 0, &hotKeyRef2)
    }

    func mainHotKeyFired() {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            if let c = self.overlayController, c.isVisible { c.hide() }
            else { self.showMainOverlay() }
        }
    }

    func quickHotKeyFired() {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            if let c = self.quickController, c.isVisible { c.hide() }
            else { self.showQuickAnswer() }
        }
    }

    func showMainOverlay() {
        guard !AppState.shared.apiKey.isEmpty else { openSettings(); return }
        ScreenCaptureManager.capture { image in
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                AppState.shared.streamingText = ""
                AppState.shared.isLoading = true
                if self.overlayController == nil { self.overlayController = OverlayWindowController() }
                self.overlayController?.show()
                guard let image else {
                    AppState.shared.isLoading = false
                    AppState.shared.streamingText = "Screen capture failed. Enable Helium in System Settings → Privacy → Screen Recording."
                    return
                }
                OpenAIService.shared.analyze(
                    image: image,
                    prompt: AppState.shared.customPrompt,
                    onChunk: { AppState.shared.streamingText += $0 },
                    onDone: { AppState.shared.isLoading = false }
                )
            }
        }
    }

    func showQuickAnswer() {
        guard !AppState.shared.apiKey.isEmpty else { openSettings(); return }
        ScreenCaptureManager.capture { image in
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                if self.quickController == nil { self.quickController = QuickAnswerController() }
                self.quickController?.show()
                guard let image else { return }
                self.quickController?.startStreaming(image: image,
                    prompt: "Give only the direct answer. One sentence max. No explanation.")
            }
        }
    }
}
