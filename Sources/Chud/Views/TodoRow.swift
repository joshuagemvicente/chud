import SwiftUI

struct TodoRow: View {
    let todo: Todo
    let store: TodoStore
    let onLabelEditorOpen: () -> Void
    @Binding var isPickingLabels: Bool
    @State private var isHovering = false
    /// The text being edited, or nil when the row is not being edited.
    @State private var draft: String?

    private var labels: [Label] { store.labels.filter { todo.labels?.contains($0.id) == true } }

    var body: some View {
        VStack(spacing: 0) {
            row
            if isPickingLabels {
                LabelPicker(store: store, todo: todo, onEditorOpen: onLabelEditorOpen)
            }
        }
        .buttonStyle(.plain)
        .background(isActive ? Theme.hover : .clear, in: .rect(cornerRadius: Theme.innerRadius))
        .onHover { isHovering = $0 }
        .animation(Theme.fade, value: todo.done)
    }

    private var isActive: Bool { isHovering || isPickingLabels || draft != nil }

    private var row: some View {
        HStack(alignment: .top, spacing: 0) {
            if let draft {
                EditTodoField(text: draft, onSave: { store.edit(todo.id, text: $0); self.draft = nil }, onCancel: { self.draft = nil })
            } else {
                toggleButton
                HStack(spacing: 0) {
                    RowAction(icon: .label, name: "Labels", subject: todo.text) { isPickingLabels.toggle() }
                    RowAction(icon: .edit, name: "Edit", subject: todo.text, action: startEditing)
                    RowAction(icon: .delete, name: "Delete", subject: todo.text, action: delete)
                }
                .opacity(isActive ? 1 : 0)
            }
        }
    }

    private func startEditing() {
        isPickingLabels = false
        draft = todo.text
    }

    private func delete() { store.delete(todo.id) }

    private var toggleButton: some View {
        Button { store.toggle(todo.id) } label: {
            HStack(alignment: .top, spacing: 9) {
                Checkbox(isOn: todo.done)
                VStack(alignment: .leading, spacing: 5) {
                    Text(todo.text)
                        .strikethrough(todo.done)
                        .multilineTextAlignment(.leading)
                    if !labels.isEmpty {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: 4, alignment: .leading)],
                                  alignment: .leading, spacing: 4) {
                            ForEach(labels) { LabelChip(label: $0) }
                        }
                    }
                }
                .foregroundStyle(todo.done ? Theme.muted : Theme.text)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 8)
            .padding(.leading, 9)
            .contentShape(.rect)
        }
        .accessibilityLabel(todo.text)
        .accessibilityValue(([todo.done ? "Done" : "Not done"] + labels.map(\.text)).joined(separator: ", "))
        // The icon buttons are hidden until hover, so VoiceOver gets them as actions.
        .accessibilityAction(named: "Labels") { isPickingLabels.toggle() }
        .accessibilityAction(named: "Edit", startEditing)
        .accessibilityAction(named: "Delete", delete)
    }
}

/// An icon button at the end of a row.
struct RowAction: View {
    let icon: Icon
    let name: String
    /// What the button acts on, for VoiceOver.
    let subject: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            icon.view(size: 16)
                .foregroundStyle(Theme.text)
                .frame(width: 28, height: 32)
                .contentShape(.rect)
        }
        .help(name)
        .accessibilityLabel("\(name) \(subject)")
    }
}

struct Checkbox: View {
    let isOn: Bool

    var body: some View {
        ZStack {
            Circle().strokeBorder(Theme.muted, lineWidth: 1.5).padding(1.5).opacity(isOn ? 0 : 1)
            Icon.done.view(size: 18).opacity(isOn ? 1 : 0)
        }
        .frame(width: 18, height: 18)
        .padding(.vertical, -1)  // centres the icon on the first line of text
    }
}
