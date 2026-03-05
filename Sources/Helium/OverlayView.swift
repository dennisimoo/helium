import SwiftUI

struct OverlayView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        ZStack {
            GlassBackground()
            Color.black.opacity(0.38)

            VStack(spacing: 0) {
                // drag handle
                HStack {
                    Spacer()
                    RoundedRectangle(cornerRadius: 2)
                        .fill(.white.opacity(0.25))
                        .frame(width: 36, height: 4)
                    Spacer()
                }
                .frame(height: 18)
                .contentShape(Rectangle())

                if !state.streamingText.isEmpty {
                    ResponseWebView(text: state.streamingText)
                } else {
                    Spacer()
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(.white.opacity(0.1), lineWidth: 1))
        .shadow(color: .black.opacity(0.5), radius: 30)
    }
}
