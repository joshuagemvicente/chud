import SwiftUI

struct TodoRow: View {
    let todo: Todo
    let onToggle: () -> Void
    let onEdit: (String) -> Void
    let onIconChange: (TodoIcon?) -> Void
    let onDelete: () -> Void
    @Binding var isPickingIcon: Bool
    @State private var isHovering = false
    /// The text being edited, or nil when the row is not being edited.
    @State private var draft: String?

    private var icon: TodoIcon? { todo.icon.flatMap(TodoIcon.init) }

    var body: some View {
        VStack(spacing: 0) {
            row
            if isPickingIcon {
                IconPicker(selected: icon) { onIconChange($0); isPickingIcon = false }
            }
        }
        .buttonStyle(.plain)
        .background(isActive ? Theme.hover : .clear, in: .rect(cornerRadius: Theme.innerRadius))
        .onHover { isHovering = $0 }
        .animation(Theme.fade, value: todo.done)
    }

    private var isActive: Bool { isHovering || isPickingIcon || draft != nil }

    private var row: some View {
        HStack(alignment: .top, spacing: 0) {
            if let draft {
                EditTodoField(text: draft, onSave: { onEdit($0); self.draft = nil }, onCancel: { self.draft = nil })
            } else {
                toggleButton
                HStack(spacing: 0) {
                    actionButton(.chooseIcon, "Choose icon") { isPickingIcon.toggle() }
                    actionButton(.edit, "Edit", action: startEditing)
                    actionButton(.delete, "Delete", action: onDelete)
                }
                .opacity(isActive ? 1 : 0)
            }
        }
    }

    private func startEditing() {
        isPickingIcon = false
        draft = todo.text
    }

    private var toggleButton: some View {
        Button(action: onToggle) {
            HStack(alignment: .top, spacing: 9) {
                checkbox
                if let icon {
                    Image(nsImage: icon.nsImage)
                        .resizable()
                        .frame(width: 18, height: 18)
                        .padding(.vertical, -1)
                        .foregroundStyle(todo.done ? Theme.muted : Theme.text)
                }
                Text(todo.text)
                    .strikethrough(todo.done)
                    .foregroundStyle(todo.done ? Theme.muted : Theme.text)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 8)
            .padding(.leading, 9)
            .contentShape(.rect)
        }
        .accessibilityLabel(todo.text)
        .accessibilityValue(todo.done ? "Done" : "Not done")
        // The icon buttons are hidden until hover, so VoiceOver gets them as actions.
        .accessibilityAction(named: "Choose icon") { isPickingIcon.toggle() }
        .accessibilityAction(named: "Edit", startEditing)
        .accessibilityAction(named: "Delete", onDelete)
    }

    private func actionButton(_ icon: Icon, _ name: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            icon.view(size: 16)
                .foregroundStyle(Theme.text)
                .frame(width: 28, height: 32)
                .contentShape(.rect)
        }
        .help(name)
        .accessibilityLabel("\(name) \(todo.text)")
    }

    private var checkbox: some View {
        ZStack {
            Circle().strokeBorder(Theme.muted, lineWidth: 1.5).padding(1.5).opacity(todo.done ? 0 : 1)
            Icon.done.view(size: 18).opacity(todo.done ? 1 : 0)
        }
        .frame(width: 18, height: 18)
        .padding(.vertical, -1)  // centres the icon on the first line of text
    }
}
