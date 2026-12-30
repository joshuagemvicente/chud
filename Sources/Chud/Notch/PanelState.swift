import AppKit
import Observation

/// What the window (`NotchPanel`) and its content (`PanelView`) both need to know.
@Observable final class PanelState {
    var isOpen = false
    /// Opened by hand rather than by hovering, so it stays open until closed by hand.
    var isPinned = false
    /// Size of the camera cutout. Zero on a display without a notch.
    var cutout = NSSize.zero
    /// Height the content needs when open, measured by `PanelView`.
    var contentHeight: CGFloat = 0
    /// Size of the black shape as currently drawn. Animates towards `targetSize`.
    var surfaceSize = NSSize.zero

    var openSize: NSSize {
        NSSize(width: Theme.panelWidth + Theme.shoulder * 2, height: contentHeight)
    }

    var targetSize: NSSize {
        if isOpen { return openSize }
        if cutout.height > 0 {
            // Hidden inside the cutout, so nothing spills past the real notch.
            return NSSize(width: cutout.width - Theme.closedInset * 2, height: cutout.height - Theme.closedInset)
        }
        return NSSize(width: 180, height: 4)  // no notch: a thin handle on the top edge
    }
}
