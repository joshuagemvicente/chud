import SwiftUI

/// Opens under a to-do. Puts labels on it, and is where labels are made, changed and deleted.
struct LabelPicker: View {
    let store: TodoStore
    let todo: Todo
    /// The editor is taller than the list, so the row may need scrolling into view.
    let onEditorOpen: () -> Void
    /// The label being made or changed, or nil when showing the list.
    @State private var draft: Label?

    var body: some View {
        if let draft {
            LabelEditor(label: draft, onSave: save, onCancel: { self.draft = nil })
        } else {
            VStack(spacing: 0) {
                ForEach(store.labels, content: row)
                Button { edit(Label(text: "")) } label: {
                    Text("New label…")
                        .foregroundStyle(Theme.muted)
                        .frame(maxWidth: .infinity, minHeight: 32, alignment: .leading)
                        .contentShape(.rect)
                }
            }
            .padding(.leading, 36)  // lines up with the text of the to-do
            .padding(.bottom, 4)
        }
    }

    private func row(_ label: Label) -> some View {
        let isOn = todo.labels?.contains(label.id) == true
        return HStack(spacing: 0) {
            Button { store.toggleLabel(label.id, on: todo.id) } label: {
                HStack(spacing: 9) {
                    Checkbox(isOn: isOn)
                    LabelChip(label: label)
                }
                .frame(maxWidth: .infinity, minHeight: 32, alignment: .leading)
                .contentShape(.rect)
            }
            .accessibilityLabel(label.text)
            .accessibilityAddTraits(isOn ? .isSelected : [])
            RowAction(icon: .edit, name: "Edit label", subject: label.text) { edit(label) }
            RowAction(icon: .delete, name: "Delete label from every to-do", subject: label.text) {
                store.deleteLabel(label.id)
            }
        }
    }

    private func edit(_ label: Label) {
        draft = label
        onEditorOpen()
    }

    private func save(_ label: Label) {
        if store.labels.contains(where: { $0.id == label.id }) {
            store.editLabel(label)
        } else {
            store.addLabel(label, to: todo.id)
        }
        draft = nil
    }
}

/// Enter saves, Esc cancels.
private struct LabelEditor: View {
    @State var label: Label
    let onSave: (Label) -> Void
    let onCancel: () -> Void
    @FocusState private var isFocused: Bool

    private var isBlank: Bool { label.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        VStack(spacing: 4) {
            TextField("Label name", text: $label.text, prompt: Text("Label name").foregroundStyle(Theme.muted))
                .textFieldStyle(.plain)
                .focused($isFocused)
                .onSubmit { if !isBlank { onSave(label) } }
                .onAppear { isFocused = true }
                .padding(.horizontal, 10)
                .frame(height: 32)
                .background(Theme.field, in: .rect(cornerRadius: Theme.innerRadius))
                .padding(.horizontal, 6)
            HStack(spacing: 0) {
                colorOption(nil, name: "No colour")
                ForEach(LabelColor.allCases, id: \.self) { colorOption($0, name: $0.rawValue.capitalized) }
            }
            .padding(.horizontal, 6)
            IconPicker(selected: label.icon.flatMap(TodoIcon.init)) { label.icon = $0?.rawValue }
            HStack(spacing: 0) {
                Spacer()
                textButton("Cancel", action: onCancel)
                textButton("Save") { onSave(label) }
                    .disabled(isBlank)
                    .opacity(isBlank ? 0.4 : 1)
            }
            .padding(.trailing, 6)
        }
        .padding(.bottom, 4)
        .onExitCommand(perform: onCancel)
    }

    private func colorOption(_ color: LabelColor?, name: String) -> some View {
        PickerOption(name: name, isSelected: label.color == color?.rawValue) {
            label.color = color?.rawValue
        } content: {
            if let color {
                Circle().fill(color.color).frame(width: 14, height: 14)
            } else {
                Icon.noIcon.view(size: 18)
            }
        }
    }

    private func textButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).fontWeight(.medium).padding(.horizontal, 10).frame(height: 32).contentShape(.rect)
        }
    }
}
