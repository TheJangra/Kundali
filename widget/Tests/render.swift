// Renders the real widget views to PNGs on macOS (compiled with -D PREVIEW).
import AppKit
import SwiftUI

enum PreviewArt {
    static func load(_ name: String) -> NSImage {
        NSImage(contentsOfFile: "WardrobeWidget/Assets.xcassets/\(name).imageset/\(name).png")!
    }
}

@main
struct Render {
    @MainActor static func main() {
        let midnight = Calendar.current.startOfDay(for: Date())
        let hours = (0..<48).map { i -> HourWeather in
            let h = i % 24
            return HourWeather(date: midnight.addingTimeInterval(Double(i) * 3600),
                               feels: h < 11 ? 3 : h < 17 ? 15 : 7, rainChance: h >= 17 ? 70 : 0, rain: 0, uv: 2)
        }
        let plan = makePlan(hours: hours, now: midnight.addingTimeInterval(8 * 3600), offset: 0)
        let state = WardrobeState(plan: plan, feels: 3, place: "Oakville", offset: 0)
        let sizes: [(String, WidgetSize, CGSize)] = [
            ("small", .small, CGSize(width: 158, height: 158)),
            ("medium", .medium, CGSize(width: 338, height: 158)),
            ("large", .large, CGSize(width: 338, height: 354)),
        ]
        try! FileManager.default.createDirectory(atPath: "previews", withIntermediateDirectories: true)
        for (name, size, frame) in sizes {
            let view = WardrobeView(state: state, size: size)
                .frame(width: frame.width, height: frame.height)
                .background(WardrobeBackground())
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            let renderer = ImageRenderer(content: view)
            renderer.scale = 3
            let bitmap = NSBitmapImageRep(cgImage: renderer.cgImage!)
            try! bitmap.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "previews/\(name).png"))
        }
    }
}
