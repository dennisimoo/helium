import Foundation
import AppKit

class AppState: ObservableObject {
    static let shared = AppState()

    @Published var apiKey: String {
        didSet { UserDefaults.standard.set(apiKey, forKey: "helium_openai_api_key") }
    }
    @Published var customPrompt: String {
        didSet { UserDefaults.standard.set(customPrompt, forKey: "helium_custom_prompt") }
    }
    @Published var streamingText = ""
    @Published var isLoading = false

    private init() {
        apiKey = UserDefaults.standard.string(forKey: "helium_openai_api_key") ?? ""
        customPrompt = UserDefaults.standard.string(forKey: "helium_custom_prompt")
            ?? "Look at this screenshot. Lead with the direct answer in bold, then briefly explain why or show your work. Be concise."
    }
}
