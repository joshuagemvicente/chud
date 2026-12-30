// Draws the background of the installer window. Icon positions are in Scripts/installer.py.
import AppKit
import SwiftUI

struct Background: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.62, green: 0.56, blue: 1), Color(red: 0.45, green: 0.78, blue: 1),
                                    Color(red: 0.47, green: 0.93, blue: 0.8)],
                           startPoint: .bottomLeading, endPoint: .topTrailing)
            RadialGradient(colors: [Color(red: 1, green: 0.92, blue: 0.5), .clear],
                           center: UnitPoint(x: 1, y: 0.3), startRadius: 0, endRadius: 300)
            RadialGradient(colors: [Color(red: 1, green: 0.66, blue: 0.86).opacity(0.8), .clear],
                           center: UnitPoint(x: 0.1, y: 1), startRadius: 0, endRadius: 280)
            HStack(spacing: 10) { glass; glass }.padding(10).padding(.bottom, 10)
            // Blends into the window's title bar.
            LinearGradient(colors: [.white, .white.opacity(0)], startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 0.4))
            Image(systemName: "arrow.right")
                .font(.system(size: 42, weight: .bold))
                .foregroundStyle(.white)
                .shadow(color: Color(red: 0.2, green: 0.2, blue: 0.6).opacity(0.35), radius: 5, y: 2)
                .position(x: 320, y: 195)
        }
        .frame(width: 640, height: 400)
    }

    private var glass: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(.white.opacity(0.22))
            .strokeBorder(.white.opacity(0.35), lineWidth: 1)
    }
}

@main enum MakeInstallerBackground {
    @MainActor static func main() throws {
        for (scale, suffix) in [(1, ""), (2, "@2x")] {
            let renderer = ImageRenderer(content: Background())
            renderer.scale = CGFloat(scale)
            let png = NSBitmapImageRep(cgImage: renderer.cgImage!).representation(using: .png, properties: [:])!
            try png.write(to: URL(fileURLWithPath: "\(CommandLine.arguments[1])/installer\(suffix).png"))
        }
    }
}
