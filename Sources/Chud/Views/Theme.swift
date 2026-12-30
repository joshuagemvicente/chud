import SwiftUI

enum Theme {
    // `primary` is near-black in light mode and near-white in dark mode.
    static let text = Color.primary
    static let muted = Color.primary.opacity(0.7)
    static let field = Color.primary.opacity(0.1)
    static let hover = Color.primary.opacity(0.08)
    static let outline = Color.primary.opacity(0.45)

    static func surface(_ scheme: ColorScheme) -> Color { scheme == .dark ? .black : Color(white: 0.98) }
    static func warning(_ scheme: ColorScheme) -> Color { scheme == .dark ? .orange : Color(red: 0.7, green: 0.27, blue: 0) }
    /// Dark mode blends into the notch without an edge; light mode needs one against white windows.
    static func edge(_ scheme: ColorScheme) -> Color { scheme == .dark ? .clear : .black.opacity(0.15) }

    static let panelWidth: CGFloat = 360
    static let maxListHeight: CGFloat = 320
    static let scrollFade: CGFloat = 16
    static let padding: CGFloat = 12
    static let radius: CGFloat = 22
    static let innerRadius = radius - padding  // concentric with the panel corners
    static let shoulder: CGFloat = 10

    // At rest, hidden behind the camera cutout.
    static let closedInset: CGFloat = 4
    static let closedRadius: CGFloat = 12

    // Critically damped: an overshoot would be cut off by the window edge.
    static let spring = Animation.spring(response: 0.35, dampingFraction: 1)
    static let fade = Animation.linear(duration: 0.15)
}
