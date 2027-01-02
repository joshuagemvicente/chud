import SwiftUI

/// Grows with its rows up to `Theme.maxListHeight`, then scrolls.
struct TodoList: View {
    let store: TodoStore
    @State private var rowsHeight: CGFloat = 0
    /// The to-do whose label picker is open. Only one is open at a time.
    @State private var pickingLabelsFor: UUID?
    @Environment(\.isEnabled) private var isPanelOpen

    private var overflows: Bool { rowsHeight > Theme.maxListHeight }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(store.todos) { todo in
                        TodoRow(
                            todo: todo,
                            store: store,
                            onLabelEditorOpen: { scroll(proxy, to: todo.id, anchor: nil) },
                            isPickingLabels: Binding(
                                get: { pickingLabelsFor == todo.id },
                                set: { pickingLabelsFor = $0 ? todo.id : nil }))
                    }
                }
                .padding(.horizontal, Theme.padding)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { rowsHeight = $0 }
            }
            .scrollIndicators(.never)
            .scrollBounceBehavior(.basedOnSize)
            .contentMargins(.bottom, overflows ? Theme.scrollFade : 0, for: .scrollContent)
            .frame(height: min(rowsHeight, Theme.maxListHeight))
            .mask(alignment: .bottom) { fadeAtBottom }
            .onChange(of: store.todos.count) { old, new in
                guard new > old, let newest = store.todos.last?.id else { return }
                pickingLabelsFor = nil
                scroll(proxy, to: newest, anchor: .bottom)
            }
            .onChange(of: pickingLabelsFor) { _, id in
                if let id { scroll(proxy, to: id, anchor: nil) }  // just far enough to show the whole picker
            }
            .onChange(of: isPanelOpen) { _, isOpen in if !isOpen { pickingLabelsFor = nil } }
        }
    }

    /// Waits until the taller list is laid out.
    private func scroll(_ proxy: ScrollViewProxy, to id: UUID, anchor: UnitPoint?) {
        DispatchQueue.main.async { proxy.scrollTo(id, anchor: anchor) }
    }

    private var fadeAtBottom: some View {
        VStack(spacing: 0) {
            Color.black
            LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom)
                .frame(height: overflows ? Theme.scrollFade : 0)
        }
    }
}
