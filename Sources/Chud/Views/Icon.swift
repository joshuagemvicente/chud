import SwiftUI

/// Chud's own buttons. Dooicons (MIT), stored in Resources/Icons, except `menubar`, which is Chud's own face.
/// All Duo Solid: Duo Stroke is too faint at this size.
enum Icon: String {
    case done, edit, delete, quit, system, light, dark, menubar, chooseIcon, noIcon

    var nsImage: NSImage { .icon(rawValue) }

    func view(size: CGFloat) -> some View {
        Image(nsImage: nsImage).resizable().frame(width: size, height: size)
    }
}

extension TodoIcon {
    var nsImage: NSImage { .icon("Todo/\(rawValue)") }
}

private var cache: [String: NSImage] = [:]

private extension NSImage {
    /// `path` is inside Resources/Icons, without the extension.
    static func icon(_ path: String) -> NSImage {
        if let cached = cache[path] { return cached }
        guard let url = Bundle.main.resourceURL?.appending(path: "Icons/\(path).svg"),
              let icon = NSImage(contentsOf: url)
        else { fatalError("Missing icon: Resources/Icons/\(path).svg") }
        icon.isTemplate = true  // takes the surrounding text colour
        cache[path] = icon
        return icon
    }
}
