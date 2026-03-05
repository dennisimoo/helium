import Foundation
import AppKit

class OpenAIService: NSObject {
    static let shared = OpenAIService()
    private var task: URLSessionDataTask?
    private var lineBuffer = ""
    private var rawBuffer = Data()

    func analyze(image: NSImage, prompt: String, onChunk: @escaping (String) -> Void, onDone: @escaping () -> Void) {
        guard let imageData = ScreenCaptureManager.prepareForAPI(image) else {
            onChunk("Screen capture failed. Enable Helium in System Settings → Privacy → Screen Recording.")
            onDone()
            return
        }
        let base64 = imageData.base64EncodedString()

        var request = URLRequest(url: URL(string: "https://api.openai.com/v1/chat/completions")!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(AppState.shared.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30

        let body: [String: Any] = [
            "model": "gpt-4o-mini",
            "stream": true,
            "messages": [[
                "role": "user",
                "content": [
                    ["type": "text", "text": prompt],
                    ["type": "image_url", "image_url": ["url": "data:image/jpeg;base64,\(base64)", "detail": "auto"]]
                ]
            ]]
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        NSLog("[Helium] Sending, image %d bytes", imageData.count)

        task?.cancel()
        lineBuffer = ""
        rawBuffer = Data()

        let ctx = StreamContext(onChunk: onChunk, onDone: onDone)
        self.ctx = ctx

        let config = URLSessionConfiguration.default
        config.httpAdditionalHeaders = ["Accept": "text/event-stream"]
        let session = URLSession(configuration: config, delegate: self, delegateQueue: nil)
        task = session.dataTask(with: request)
        task?.resume()
    }

    func stop() {
        task?.cancel()
        task = nil
    }

    // context for current stream
    private var ctx: StreamContext?
}

private class StreamContext {
    let onChunk: (String) -> Void
    let onDone: () -> Void
    init(onChunk: @escaping (String) -> Void, onDone: @escaping () -> Void) {
        self.onChunk = onChunk
        self.onDone = onDone
    }
}

extension OpenAIService: URLSessionDataDelegate {
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse, completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        if let h = response as? HTTPURLResponse { NSLog("[Helium] HTTP %d", h.statusCode) }
        completionHandler(.allow)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        rawBuffer.append(data)
        guard let text = String(data: data, encoding: .utf8) else { return }
        lineBuffer += text
        var lines = lineBuffer.components(separatedBy: "\n")
        lineBuffer = lines.removeLast()

        for line in lines {
            guard line.hasPrefix("data: ") else { continue }
            let payload = String(line.dropFirst(6))
            if payload == "[DONE]" {
                DispatchQueue.main.async { self.ctx?.onDone() }
                return
            }
            guard let d = payload.data(using: .utf8),
                  let json = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
                  let choices = json["choices"] as? [[String: Any]],
                  let delta = choices.first?["delta"] as? [String: Any],
                  let content = delta["content"] as? String else { continue }
            DispatchQueue.main.async { self.ctx?.onChunk(content) }
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard let error, (error as NSError).code != NSURLErrorCancelled else {
            DispatchQueue.main.async { self.ctx?.onDone() }
            return
        }
        DispatchQueue.main.async {
            self.ctx?.onChunk("\nError: \(error.localizedDescription)")
            self.ctx?.onDone()
        }
    }
}
