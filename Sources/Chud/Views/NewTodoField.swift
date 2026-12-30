import SwiftUI

struct NewTodoField: View {
    let isPinned: Bool
    let onAdd: (String) -> Void
    @State private var draft = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField("New to-do", text: $draft, prompt: Text("What needs doing?").foregroundStyle(Theme.muted))
            .textFieldStyle(.plain)
            .focused($isFocused)
            .onSubmit { onAdd(draft); draft = "" }
            .padding(.horizontal, 10)
            .frame(height: 34)
            .background(Theme.field, in: .rect(cornerRadius: Theme.innerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.innerRadius)
                    .strokeBorder(.white.opacity(isFocused ? 0.45 : 0), lineWidth: 1)
            }
            .contentShape(.rect)
            .onTapGesture { isFocused = true }
            // Opened by hand: ready to type. Hovering must not take the keyboard from another app.
            .onChange(of: isPinned) { _, pinned in if pinned { isFocused = true } }
    }
}
