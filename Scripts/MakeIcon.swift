// Draws the app icon. Run `make icon` after changing it.
import AppKit
import SwiftUI

/// A paper note with a wavy bottom edge.
struct Note: Shape {
    func path(in r: CGRect) -> Path {
        let corner: CGFloat = 90, wave: CGFloat = 46, bumps = 3
        let step = r.width / CGFloat(bumps)
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.minY + corner))
        p.addQuadCurve(to: CGPoint(x: r.minX + corner, y: r.minY), control: r.origin)
        p.addLine(to: CGPoint(x: r.maxX - corner, y: r.minY))
        p.addQuadCurve(to: CGPoint(x: r.maxX, y: r.minY + corner), control: CGPoint(x: r.maxX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - wave))
        for i in 0..<bumps {
            let right = r.maxX - CGFloat(i) * step
            p.addCurve(to: CGPoint(x: right - step, y: r.maxY - wave),
                       control1: CGPoint(x: right - step * 0.08, y: r.maxY + wave * 0.75),
                       control2: CGPoint(x: right - step * 0.92, y: r.maxY + wave * 0.75))
        }
        p.closeSubpath()
        return p
    }
}

struct CheckSmile: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.minY + r.height * 0.45))
        p.addLine(to: CGPoint(x: r.minX + r.width * 0.36, y: r.maxY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY))
        return p
    }
}

struct AppIcon: View {
    let ink = Color(red: 0.17, green: 0.11, blue: 0.36)

    var body: some View {
        let tile = RoundedRectangle(cornerRadius: 186, style: .continuous)
        ZStack(alignment: .top) {
            LinearGradient(colors: [Color(red: 0.36, green: 0.93, blue: 0.76), Color(red: 0.16, green: 0.68, blue: 0.98),
                                    Color(red: 0.48, green: 0.36, blue: 0.98)],
                           startPoint: .topTrailing, endPoint: .bottomLeading)
            RadialGradient(colors: [Color(red: 1, green: 0.95, blue: 0.5).opacity(0.85), .clear],
                           center: .topTrailing, startRadius: 0, endRadius: 520)

            note.rotationEffect(.degrees(-5), anchor: .top).offset(y: 40)

            UnevenRoundedRectangle(bottomLeadingRadius: 52, bottomTrailingRadius: 52, style: .continuous)
                .fill(.black)
                .frame(width: 500, height: 124)
                .shadow(color: ink.opacity(0.35), radius: 14, y: 10)
        }
        .frame(width: 824, height: 824)
        .clipShape(tile)
        .overlay {
            tile.strokeBorder(LinearGradient(colors: [.white.opacity(0.55), .white.opacity(0.1)],
                                             startPoint: .top, endPoint: .bottom), lineWidth: 5)
        }
        .shadow(color: .black.opacity(0.28), radius: 18, y: 12)
        .frame(width: 1024, height: 1024)
    }

    private var note: some View {
        ZStack {
            Note()
                .fill(LinearGradient(colors: [Color(red: 1, green: 0.99, blue: 0.94), Color(red: 0.87, green: 0.87, blue: 1)],
                                     startPoint: .top, endPoint: .bottom))
                .overlay { Note().stroke(.white.opacity(0.9), lineWidth: 5) }
                .shadow(color: ink.opacity(0.4), radius: 26, y: 20)
            HStack(spacing: 128) { eye; eye }.offset(y: 0)
            HStack(spacing: 232) { cheek; cheek }.offset(y: 82)
            CheckSmile()
                .stroke(ink, style: StrokeStyle(lineWidth: 30, lineCap: .round, lineJoin: .round))
                .frame(width: 118, height: 66)
                .offset(x: 4, y: 104)
        }
        .frame(width: 430, height: 610)
    }

    private var eye: some View {
        Ellipse().fill(ink).frame(width: 68, height: 92)
            .overlay(alignment: .topTrailing) {
                Circle().fill(.white).frame(width: 24, height: 24).offset(x: -11, y: 14)
            }
    }

    private var cheek: some View {
        Ellipse().fill(Color(red: 1, green: 0.55, blue: 0.66).opacity(0.6)).frame(width: 72, height: 42)
    }
}

@main enum MakeIcon {
    @MainActor static func main() throws {
        let iconset = URL(fileURLWithPath: CommandLine.arguments[1])
        try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
        for points in [16, 32, 128, 256, 512] {
            for scale in [1, 2] {
                let renderer = ImageRenderer(content: AppIcon())
                renderer.scale = CGFloat(points * scale) / 1024
                let png = NSBitmapImageRep(cgImage: renderer.cgImage!).representation(using: .png, properties: [:])!
                try png.write(to: iconset.appending(path: "icon_\(points)x\(points)\(scale == 2 ? "@2x" : "").png"))
            }
        }
    }
}
