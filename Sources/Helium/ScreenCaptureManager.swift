import AppKit
import CoreGraphics
import ScreenCaptureKit

enum ScreenCaptureManager {
    static func capture(completion: @escaping (NSImage?) -> Void) {
        if #available(macOS 14.0, *) {
            captureWithSCKit(completion: completion)
        } else {
            captureWithCGDisplay(completion: completion)
        }
    }

    @available(macOS 14.0, *)
    private static func captureWithSCKit(completion: @escaping (NSImage?) -> Void) {
        SCShareableContent.getWithCompletionHandler { content, error in
            if let error {
                let code = (error as NSError).code
                NSLog("[Helium] SCShareableContent error %d: %@", code, error.localizedDescription)
                DispatchQueue.main.async {
                    NSWorkspace.shared.open(
                        URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")!
                    )
                }
                completion(nil)
                return
            }

            guard let display = content?.displays.first else {
                NSLog("[Helium] No displays returned")
                completion(nil)
                return
            }

            NSLog("[Helium] Display: %d x %d", display.width, display.height)

            // Exclude only our own overlay window from the capture
            let filter = SCContentFilter(display: display, excludingWindows: [])
            let config = SCStreamConfiguration()
            config.width = display.width
            config.height = display.height
            config.scalesToFit = false
            config.capturesAudio = false

            SCScreenshotManager.captureImage(contentFilter: filter, configuration: config) { cgImage, err in
                if let err {
                    NSLog("[Helium] SCScreenshotManager error: %@", err.localizedDescription)
                    completion(nil)
                    return
                }
                guard let cgImage else {
                    NSLog("[Helium] SCScreenshotManager returned nil image")
                    completion(nil)
                    return
                }
                NSLog("[Helium] Captured %d x %d via SCKit", cgImage.width, cgImage.height)
                let size = NSSize(width: display.width, height: display.height)
                completion(NSImage(cgImage: cgImage, size: size))
            }
        }
    }

    private static func captureWithCGDisplay(completion: @escaping (NSImage?) -> Void) {
        let id = CGMainDisplayID()
        guard let cg = CGDisplayCreateImage(id) else { completion(nil); return }
        let size = NSSize(width: CGFloat(cg.width) / 2, height: CGFloat(cg.height) / 2)
        completion(NSImage(cgImage: cg, size: size))
    }

    static func prepareForAPI(_ image: NSImage, maxDimension: CGFloat = 1920) -> Data? {
        let size = image.size
        let scale = min(maxDimension / max(size.width, size.height), 1.0)
        let newSize = NSSize(width: size.width * scale, height: size.height * scale)

        let rep = NSBitmapImageRep(bitmapDataPlanes: nil,
                                   pixelsWide: Int(newSize.width),
                                   pixelsHigh: Int(newSize.height),
                                   bitsPerSample: 8,
                                   samplesPerPixel: 4,
                                   hasAlpha: true,
                                   isPlanar: false,
                                   colorSpaceName: .deviceRGB,
                                   bytesPerRow: 0,
                                   bitsPerPixel: 0)
        guard let rep else { return nil }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        image.draw(in: NSRect(origin: .zero, size: newSize))
        NSGraphicsContext.restoreGraphicsState()
        return rep.representation(using: .jpeg, properties: [.compressionFactor: 0.8])
    }
}
