import SwiftUI

/// Grows with its rows up to `Theme.maxListHeight`, then scrolls.
struct TodoList: View {
    let store: TodoStore
    @State private var rowsHeight: CGFloat = 0

    private var overflows: Bool { rowsHeight > Theme.maxListHeight }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(store.todos) { todo in
                        TodoRow(
                            todo: todo,
                            onToggle: { store.toggle(todo.id) },
                            onEdit: { store.edit(todo.id, text: $0) },
                            onDelete: { store.delete(todo.id) })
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
            .onChange(of: rowsHeight) { old, new in
                // Show a to-do that was just added below the fold, once the taller list is laid out.
                guard old > 0 && new > old, let newest = store.todos.last?.id else { return }
                DispatchQueue.main.async { proxy.scrollTo(newest, anchor: .bottom) }
            }
        }
    }

    private var fadeAtBottom: some View {
        VStack(spacing: 0) {
            Color.black
            LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom)
                .frame(height: overflows ? Theme.scrollFade : 0)
        }
    }
}
