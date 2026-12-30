import SwiftUI

/// Dooicons (MIT), stored in Resources/Icons, except `menubar`, which is Chud's own face. All Duo Solid: Duo Stroke is too faint at this size.
enum Icon: String {
    case done, edit, delete, quit, system, light, dark, menubar

    private static var cache: [Icon: NSImage] = [:]

    var nsImage: NSImage {
        if let cached = Self.cache[self] { return cached }
        guard let url = Bundle.main.url(forResource: rawValue, withExtension: "svg", subdirectory: "Icons"),
              let icon = NSImage(contentsOf: url)
        else { fatalError("Missing icon: Resources/Icons/\(rawValue).svg") }
        icon.isTemplate = true  // takes the surrounding text colour
        Self.cache[self] = icon
        return icon
    }

    func view(size: CGFloat) -> some View {
        Image(nsImage: nsImage).resizable().frame(width: size, height: size)
    }
}
