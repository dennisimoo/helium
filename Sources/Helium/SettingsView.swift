import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var state: AppState
    @State private var apiKeyDraft = ""
    @State private var promptDraft = ""
    @State private var showKey = false

    var body: some View {
        ZStack {
            GlassBackground()

            VStack(alignment: .leading, spacing: 16) {
                Text("Helium")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))

                Divider().background(.white.opacity(0.12))

                VStack(alignment: .leading, spacing: 6) {
                    Text("OpenAI API Key")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.55))
                    HStack(spacing: 6) {
                        Group {
                            if showKey {
                                TextField("sk-…", text: $apiKeyDraft)
                            } else {
                                SecureField("sk-…", text: $apiKeyDraft)
                            }
                        }
                        .font(.system(size: 13, design: .monospaced))
                        .foregroundStyle(.white)
                        .textFieldStyle(.plain)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 7))
                        .overlay(RoundedRectangle(cornerRadius: 7).stroke(.white.opacity(0.12)))

                        Button(showKey ? "hide" : "show") { showKey.toggle() }
                            .buttonStyle(.plain)
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.4))
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Prompt")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.55))
                    TextEditor(text: $promptDraft)
                        .font(.system(size: 12))
                        .foregroundStyle(.white)
                        .scrollContentBackground(.hidden)
                        .padding(8)
                        .frame(height: 72)
                        .background(.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 7))
                        .overlay(RoundedRectangle(cornerRadius: 7).stroke(.white.opacity(0.12)))
                }

                HStack(spacing: 16) {
                    Text("⌃ Space  — capture & analyze")
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.3))
                    Spacer()
                    Text("gpt-5-mini-2025-08-07")
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.3))
                }

                Spacer()

                HStack {
                    Spacer()
                    Button("Save") {
                        state.apiKey = apiKeyDraft
                        state.customPrompt = promptDraft
                        (NSApp.delegate as? AppDelegate)?.settingsController?.hide()
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 7)
                    .background(.white.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 7))
                    .keyboardShortcut(.return)
                }
            }
            .padding(22)
        }
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(.white.opacity(0.1), lineWidth: 1))
        .shadow(color: .black.opacity(0.5), radius: 40)
        .onAppear {
            apiKeyDraft = state.apiKey
            promptDraft = state.customPrompt
        }
    }
}

typealias GlassBackground = VisualEffectView
