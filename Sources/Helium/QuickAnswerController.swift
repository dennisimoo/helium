import AppKit
import SwiftUI

class QuickAnswerController: NSObject {
    private var panel: NSPanel?
    private var hostView: NSHostingView<QuickAnswerView>?
    private let state = QuickAnswerState()

    var isVisible: Bool { panel?.isVisible ?? false }

    override init() {
        super.init()
        buildPanel()
    }

    private func buildPanel() {
        let screen = NSScreen.main ?? NSScreen.screens[0]
        let sf = screen.frame
        let w: CGFloat = 320
        let h: CGFloat = 110
        let margin: CGFloat = 24
        let rect = NSRect(x: sf.maxX - w - margin, y: sf.minY + margin, width: w, height: h)

        let p = NSPanel(contentRect: rect, styleMask: [.borderless, .nonactivatingPanel],
                        backing: .buffered, defer: false)
        p.isFloatingPanel = true
        p.level = .floating
        p.backgroundColor = .clear
        p.isOpaque = false
        p.hasShadow = true
        p.alphaValue = 0

        let host = NSHostingView(rootView: QuickAnswerView(state: state))
        host.frame = NSRect(origin: .zero, size: CGSize(width: w, height: h))
        host.wantsLayer = true
        host.layer?.cornerRadius = 12
        host.layer?.masksToBounds = true
        p.contentView = host
        hostView = host
        panel = p
    }

    func show() {
        state.text = ""
        panel?.alphaValue = 0
        panel?.orderFrontRegardless()
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.25
            panel?.animator().alphaValue = 1
        }
    }

    func hide() {
        NSAnimationContext.runAnimationGroup({ ctx in
            ctx.duration = 0.2
            panel?.animator().alphaValue = 0
        }, completionHandler: { [weak self] in
            self?.panel?.orderOut(nil)
            self?.state.text = ""
        })
    }

    func startStreaming(image: NSImage, prompt: String) {
        OpenAIService.shared.analyze(
            image: image,
            prompt: prompt,
            onChunk: { [weak self] chunk in self?.state.text += chunk },
            onDone: { }
        )
    }
}

class QuickAnswerState: ObservableObject {
    @Published var text = ""
}

struct QuickAnswerView: View {
    @ObservedObject var state: QuickAnswerState

    var body: some View {
        ZStack {
            VisualEffectView()
            Color.black.opacity(0.55)
            Text(state.text.isEmpty ? "" : state.text)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(0.92))
                .multilineTextAlignment(.leading)
                .lineSpacing(3)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .padding(14)
                .textSelection(.enabled)
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(0.1), lineWidth: 1))
    }
}

struct VisualEffectView: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let v = NSVisualEffectView()
        v.material = .hudWindow
        v.blendingMode = .behindWindow
        v.state = .active
        return v
    }
    func updateNSView(_ v: NSVisualEffectView, context: Context) {}
}
