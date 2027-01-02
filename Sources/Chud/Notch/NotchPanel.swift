import AppKit
import SwiftUI

/// The borderless window over the notch. Decides when to open and close, and how big to be.
final class NotchPanel: NSPanel {
    private let state = PanelState()
    private var animationCount = 0

    init(store: TodoStore, updates: UpdateChecker) {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        configureWindow()
        installContent(store: store, updates: updates)
        observeChanges()
        moveToNotch()
        orderFrontRegardless()
    }

    // MARK: Setup

    private func configureWindow() {
        level = .statusBar + 1  // above the menu bar
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        backgroundColor = .clear
        isOpaque = false
        hasShadow = false
        hidesOnDeactivate = false
        becomesKeyOnlyIfNeeded = true
    }

    private func installContent(store: TodoStore, updates: UpdateChecker) {
        let host = NSHostingView(rootView: PanelView(store: store, updates: updates, state: state))
        host.sizingOptions = []  // the panel sets the size, not the content
        host.addTrackingArea(NSTrackingArea(
            rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self))
        contentView = host
    }

    private func observeChanges() {
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(moveToNotch),
                           name: NSApplication.didChangeScreenParametersNotification, object: nil)
        center.addObserver(self, selector: #selector(lostKeyboard),
                           name: NSWindow.didResignKeyNotification, object: self)
        followContentHeight()
    }

    // Borderless windows refuse the keyboard, and macOS keeps windows below the menu bar, by default.
    override var canBecomeKey: Bool { true }
    override func constrainFrameRect(_ rect: NSRect, to screen: NSScreen?) -> NSRect { rect }

    /// Clicking a button doesn't give this panel the keyboard, so take it when a button starts text editing.
    @discardableResult
    override func makeFirstResponder(_ responder: NSResponder?) -> Bool {
        let accepted = super.makeFirstResponder(responder)
        if accepted && state.isOpen && (responder is NSTextField || responder is NSText) { makeKey() }
        return accepted
    }

    // MARK: Opening and closing

    // Short delay in, so crossing the menu bar doesn't open it; longer out, to forgive a slip.
    override func mouseEntered(with event: NSEvent) { followPointer(after: 0.08) }
    override func mouseExited(with event: NSEvent) { followPointer(after: 0.25) }
    @objc private func lostKeyboard() { followPointer(after: 0.25) }

    /// Esc
    override func cancelOperation(_ sender: Any?) { setOpen(false) }

    func openByHand() {
        setOpen(true)
        state.isPinned = true
    }

    func toggleByHand() {
        if state.isOpen { setOpen(false) } else { openByHand() }
    }

    /// Opens under the pointer and closes without it, unless pinned or the user is typing.
    private func followPointer(after delay: TimeInterval) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [self] in
            // The pointer sits exactly on maxY at the screen edge, which contains() excludes.
            let isHovering = frame.insetBy(dx: -1, dy: -1).contains(NSEvent.mouseLocation)
            let isTyping = isKeyWindow && firstResponder is NSText
            setOpen(isHovering || (state.isOpen && (isTyping || state.isPinned)))
        }
    }

    private func setOpen(_ open: Bool) {
        guard open != state.isOpen else { return }
        if !open { state.isPinned = false }
        animateSurface { self.state.isOpen = open }
        if !open && isKeyWindow { returnKeyboard() }
    }

    /// Reordering the window hands the keyboard back to the app the user was in.
    private func returnKeyboard() {
        makeFirstResponder(nil)
        orderOut(nil)
        orderFrontRegardless()
    }

    // MARK: Size and position

    @objc private func moveToNotch() {
        state.cutout = NotchGeometry.current?.cutout ?? .zero
        state.surfaceSize = state.targetSize
        fitWindow(to: state.surfaceSize)
    }

    /// Resizes the open panel as to-dos are added and removed.
    private func followContentHeight() {
        withObservationTracking { _ = state.contentHeight } onChange: { [weak self] in
            DispatchQueue.main.async {
                guard let self else { return }
                self.followContentHeight()  // first: the height can change again while animateSurface lays out
                if self.state.isOpen { self.animateSurface {} }
            }
        }
    }

    /// Makes the window big enough first, animates the black shape inside it, then trims the window.
    private func animateSurface(_ change: @escaping () -> Void) {
        let applyChange = {
            change()
            self.state.surfaceSize = self.state.targetSize
        }
        if NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            applyChange()
            fitWindow(to: state.surfaceSize)
            return
        }
        let (now, open) = (state.surfaceSize, state.openSize)
        fitWindow(to: NSSize(width: max(now.width, open.width), height: max(now.height, open.height)))
        contentView?.layoutSubtreeIfNeeded()
        // Only the latest animation may trim: an older one can finish while a newer one is still moving.
        animationCount += 1
        let count = animationCount
        withAnimation(Theme.spring, applyChange) { [weak self] in
            guard let self, self.animationCount == count else { return }
            self.fitWindow(to: self.state.surfaceSize)
        }
    }

    private func fitWindow(to size: NSSize) {
        guard let geometry = NotchGeometry.current else { return }
        setFrame(geometry.windowFrame(fitting: size), display: true)
    }
}
