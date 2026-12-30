import SwiftUI

/// The surface is always black so it reads as part of the camera housing, in light and dark mode alike.
enum Theme {
    static let text = Color.white.opacity(0.92)
    static let muted = Color.white.opacity(0.6)
    static let field = Color.white.opacity(0.1)
    static let hover = Color.white.opacity(0.08)
    static let warning = Color.orange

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
