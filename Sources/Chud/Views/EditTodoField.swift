import SwiftUI

/// Replaces a row's text while editing. Enter or clicking away saves, Esc cancels.
struct EditTodoField: View {
    @State var text: String
    let onSave: (String) -> Void
    let onCancel: () -> Void
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField("Edit to-do", text: $text, axis: .vertical)
            .textFieldStyle(.plain)
            .focused($isFocused)
            .onSubmit { onSave(text) }
            .onExitCommand(perform: onCancel)
            .onChange(of: isFocused) { _, focused in
                if focused { moveCursorToEnd() } else { onSave(text) }
            }
            .onAppear { isFocused = true }
            .padding(.vertical, 8)
            .padding(.leading, 36)  // lines up with the text of the other rows
            .padding(.trailing, 10)
            .overlay {
                RoundedRectangle(cornerRadius: Theme.innerRadius).strokeBorder(.white.opacity(0.45), lineWidth: 1)
            }
    }

    /// macOS selects everything on focus, so the first key typed would erase the to-do.
    private func moveCursorToEnd() {
        DispatchQueue.main.async {
            NSApp.sendAction(#selector(NSResponder.moveToEndOfDocument(_:)), to: nil, from: nil)
        }
    }
}
