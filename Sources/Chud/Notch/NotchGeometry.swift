import AppKit

/// Where the notch is, in screen coordinates.
struct NotchGeometry {
    /// Zero on a display without a notch.
    var cutout = NSSize.zero
    /// The point on the top edge of the screen that the panel hangs from.
    var topCenter: NSPoint

    /// The display with the notch, or the primary display when none has one.
    static var current: NotchGeometry? {
        let screens = NSScreen.screens
        guard let screen = screens.first(where: { $0.safeAreaInsets.top > 0 }) ?? screens.first else { return nil }

        // macOS reports the usable areas either side of the camera; the cutout is the gap between them.
        guard let left = screen.auxiliaryTopLeftArea, let right = screen.auxiliaryTopRightArea else {
            return NotchGeometry(topCenter: NSPoint(x: screen.frame.midX, y: screen.frame.maxY))
        }
        return NotchGeometry(
            cutout: NSSize(width: right.minX - left.maxX, height: screen.safeAreaInsets.top),
            topCenter: NSPoint(x: (left.maxX + right.minX) / 2, y: screen.frame.maxY))
    }

    /// A window frame that fits `size`, centred on the notch.
    /// The width is always even: macOS rounds window origins, so an odd width would sit half a point off.
    func windowFrame(fitting size: NSSize) -> NSRect {
        let halfWidth = (size.width / 2).rounded(.up)
        let height = size.height.rounded(.up)
        return NSRect(x: topCenter.x - halfWidth, y: topCenter.y - height, width: halfWidth * 2, height: height)
    }
}
