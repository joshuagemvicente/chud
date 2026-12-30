import SwiftUI

/// The black surface that grows out of the notch, and everything on it.
struct PanelView: View {
    let store: TodoStore
    let state: PanelState

    var body: some View {
        content
            .frame(width: Theme.panelWidth)
            .fixedSize()
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { state.contentHeight = $0 }
            .opacity(state.isOpen ? 1 : 0)
            .animation(Theme.fade, value: state.isOpen)
            .disabled(!state.isOpen)
            .accessibilityHidden(!state.isOpen)
            .frame(width: state.surfaceSize.width, height: state.surfaceSize.height, alignment: .top)
            .background(.black)
            .clipShape(NotchShape(
                shoulder: state.isOpen ? Theme.shoulder : 0,
                radius: state.isOpen ? Theme.radius : Theme.closedRadius))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea()
            .environment(\.colorScheme, .dark)
    }

    private var content: some View {
        VStack(spacing: 0) {
            header
            NewTodoField(isPinned: state.isPinned, onAdd: store.add)
                .padding(.horizontal, Theme.padding)
                .padding(.top, 8)
            if let error = store.error { errorMessage(error) }
            if !store.todos.isEmpty { TodoList(store: store).padding(.top, 6) }
        }
        .padding(.bottom, Theme.padding)
        .font(.system(size: 13))
        .foregroundStyle(Theme.text)
    }

    /// Sits either side of the camera, level with the menu bar.
    private var header: some View {
        HStack {
            Text(summary).monospacedDigit()
            Spacer()
            Button { NSApp.terminate(nil) } label: {
                Icon.quit.view(size: 18).foregroundStyle(Theme.text).frame(width: 32, height: 32).contentShape(.rect)
            }
            .buttonStyle(.plain)
            .help("Quit Chud")
            .accessibilityLabel("Quit Chud")
        }
        .font(.system(size: 12, weight: .medium))
        .foregroundStyle(Theme.muted)
        .padding(.leading, Theme.padding + 10)
        .padding(.trailing, Theme.padding)
        .frame(height: max(state.cutout.height, 32))
    }

    private var summary: String {
        if store.todos.isEmpty { return "To-do" }
        let left = store.todos.count { !$0.done }
        return left == 0 ? "All done" : "\(left) left"
    }

    private func errorMessage(_ message: String) -> some View {
        Text(message)
            .foregroundStyle(Theme.warning)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Theme.padding + 10)
            .padding(.top, 10)
    }
}
