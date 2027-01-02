import SwiftUI

/// The surface that grows out of the notch, and everything on it.
struct PanelView: View {
    let store: TodoStore
    let updates: UpdateChecker
    let state: PanelState
    @State private var isShowingVersion = false
    @AppStorage("appearance") private var appearance = Appearance.system
    @Environment(\.colorScheme) private var systemScheme

    private var scheme: ColorScheme { appearance.colorScheme ?? systemScheme }

    var body: some View {
        let shape = NotchShape(
            shoulder: state.isOpen ? Theme.shoulder : 0,
            radius: state.isOpen ? Theme.radius : Theme.closedRadius)
        content
            .frame(width: Theme.panelWidth)
            .fixedSize()
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { state.contentHeight = $0 }
            .opacity(state.isOpen ? 1 : 0)
            .animation(Theme.fade, value: state.isOpen)
            .disabled(!state.isOpen)
            .accessibilityHidden(!state.isOpen)
            .frame(width: state.surfaceSize.width, height: state.surfaceSize.height, alignment: .top)
            // At rest it is always black, to disappear into the notch.
            .background(state.isOpen ? Theme.surface(scheme) : .black)
            .overlay { shape.stroke(state.isOpen ? Theme.edge(scheme) : .clear, lineWidth: 2).allowsHitTesting(false) }
            .clipShape(shape)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea()
            .environment(\.colorScheme, scheme)
    }

    private var content: some View {
        VStack(spacing: 0) {
            header
            NewTodoField(isPinned: state.isPinned, onAdd: store.add)
                .padding(.horizontal, Theme.padding)
                .padding(.top, 8)
            if let error = store.error { errorMessage(error) }
            if !store.todos.isEmpty { TodoList(store: store).padding(.top, 6) }
            if let version = updates.newVersion { updateButton(version) }
        }
        .padding(.bottom, Theme.padding)
        .font(.system(size: 13))
        .foregroundStyle(Theme.text)
    }

    /// Sits either side of the camera, level with the menu bar.
    private var header: some View {
        HStack(spacing: 0) {
            Text(isShowingVersion ? version : summary)
                .monospacedDigit()
                .frame(minWidth: 60, maxHeight: .infinity, alignment: .leading)  // steady, so hovering can't flicker
                .contentShape(.rect)
                .onHover { isShowingVersion = $0 }
                .accessibilityLabel(summary)
                .accessibilityHint(version)
            Spacer()
            headerButton(appearance.icon, "Appearance: \(appearance.rawValue.capitalized)") { appearance = appearance.next }
            headerButton(.quit, "Quit Chud") { NSApp.terminate(nil) }
        }
        .font(.system(size: 12, weight: .medium))
        .foregroundStyle(Theme.muted)
        .padding(.leading, Theme.padding + 10)
        .padding(.trailing, Theme.padding)
        .frame(height: max(state.cutout.height, 32))
    }

    private func headerButton(_ icon: Icon, _ name: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            icon.view(size: 18).foregroundStyle(Theme.text).frame(width: 32, height: 32).contentShape(.rect)
        }
        .buttonStyle(.plain)
        .help(name)
        .accessibilityLabel(name)
    }

    private var version: String {
        "v\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?")"
    }

    private var summary: String {
        if store.todos.isEmpty { return "To-do" }
        let left = store.todos.count { !$0.done }
        return left == 0 ? "All done" : "\(left) left"
    }

    /// Installs the new version, or opens the download page if that didn't work.
    private func updateButton(_ version: String) -> some View {
        let (message, action) = switch updates.progress {
        case .notStarted: ("Chud \(version) is out", "Update")
        case .installing: ("Updating to \(version)…", "")
        case .failed: ("Couldn't update to \(version)", "Download")
        }
        return Button {
            if updates.progress == .failed { NSWorkspace.shared.open(UpdateChecker.downloadPage) } else { updates.install() }
        } label: {
            HStack {
                Text(message).foregroundStyle(Theme.muted)
                Spacer()
                Text(action).fontWeight(.medium)
            }
            .padding(.horizontal, 10)
            .frame(height: 32)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(updates.progress == .installing)
        .padding(.horizontal, Theme.padding)
        .padding(.top, 6)
    }

    private func errorMessage(_ message: String) -> some View {
        Text(message)
            .foregroundStyle(Theme.warning(scheme))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Theme.padding + 10)
            .padding(.top, 10)
    }
}
