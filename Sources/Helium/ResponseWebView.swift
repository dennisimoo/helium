import WebKit
import SwiftUI

private let baseHTML = """
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.min.css">
<script src="https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/marked@13/marked.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/marked-katex-extension@5/lib/index.umd.js"
        onload="window._ready=true; flush()"></script>
<style>
* { box-sizing: border-box; margin: 0; padding: 0; }
body {
  background: transparent;
  color: rgba(255,255,255,0.92);
  font-family: -apple-system, BlinkMacSystemFont, sans-serif;
  font-size: 14px;
  line-height: 1.65;
  padding: 10px 14px;
  word-wrap: break-word;
}
.msg { margin-bottom: 12px; }
.msg:last-child { margin-bottom: 0; }
.user {
  color: rgba(255,255,255,0.45);
  font-size: 12px;
  padding: 4px 8px;
  background: rgba(255,255,255,0.06);
  border-radius: 8px;
  display: inline-block;
  max-width: 100%;
}
.assistant p { margin-bottom: 6px; }
.assistant p:last-child { margin-bottom: 0; }
strong { color: #fff; font-weight: 600; }
em { font-style: italic; }
h1,h2,h3,h4 { color: #fff; font-weight: 600; margin: 8px 0 4px; }
h1 { font-size: 16px; } h2 { font-size: 15px; } h3 { font-size: 14px; }
code {
  font-family: 'SF Mono', Menlo, monospace;
  font-size: 12px;
  background: rgba(255,255,255,0.12);
  padding: 1px 5px;
  border-radius: 4px;
}
pre { background: rgba(255,255,255,0.08); border-radius: 6px; padding: 10px; overflow-x: auto; margin: 6px 0; }
pre code { background: none; padding: 0; }
ul, ol { padding-left: 18px; margin-bottom: 6px; }
li { margin-bottom: 2px; }
.katex { color: inherit; }
.katex-display { margin: 6px 0; overflow-x: auto; }
</style>
</head>
<body>
<div id="out"></div>
<script>
var _pending = null;
function flush() {
  if (_pending !== null && window._ready) {
    marked.use(markedKatex({ throwOnError: false, output: 'html' }));
    render(_pending);
    _pending = null;
  }
}
function render(md) {
  document.getElementById('out').innerHTML = marked.parse(md);
  window.scrollTo(0, document.body.scrollHeight);
}
function update(md) {
  if (!window._ready) { _pending = md; return; }
  render(md);
}
</script>
</body>
</html>
"""

struct ResponseWebView: NSViewRepresentable {
    let text: String

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> WKWebView {
        let wv = WKWebView(frame: .zero)
        wv.setValue(false, forKey: "drawsBackground")
        wv.navigationDelegate = context.coordinator
        context.coordinator.webView = wv
        wv.loadHTMLString(baseHTML, baseURL: nil)
        return wv
    }

    func updateNSView(_ wv: WKWebView, context: Context) {
        context.coordinator.push(text)
    }

    class Coordinator: NSObject, WKNavigationDelegate {
        var webView: WKWebView?
        var loaded = false
        var latest = ""

        func push(_ text: String) {
            latest = text
            guard loaded else { return }
            inject(text)
        }

        func inject(_ text: String) {
            guard let data = try? JSONEncoder().encode(text),
                  let js = String(data: data, encoding: .utf8) else { return }
            webView?.evaluateJavaScript("update(\(js))") { _, _ in }
        }

        func webView(_ wv: WKWebView, didFinish _: WKNavigation!) {
            loaded = true
            inject(latest)
        }
    }
}
