import SwiftUI

/// The grid of icons that a label can have.
struct IconPicker: View {
    let selected: TodoIcon?
    /// Called with nil when the icon is removed.
    let onChange: (TodoIcon?) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 9)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 0) {
            option(nil, image: Icon.noIcon.nsImage, name: "No icon")
            ForEach(TodoIcon.allCases, id: \.self) { icon in
                option(icon, image: icon.nsImage, name: icon.rawValue.capitalized)
            }
        }
        .padding(.horizontal, 6)
        .padding(.bottom, 6)
    }

    private func option(_ icon: TodoIcon?, image: NSImage, name: String) -> some View {
        PickerOption(name: name, isSelected: icon == selected) {
            onChange(icon)
        } content: {
            Image(nsImage: image).resizable().frame(width: 18, height: 18)
        }
    }
}

/// One choice in a row or grid of them.
struct PickerOption<Content: View>: View {
    let name: String
    let isSelected: Bool
    let action: () -> Void
    @ViewBuilder let content: Content
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            content
                .frame(maxWidth: .infinity)
                .frame(height: 32)
                .background(isHovering ? Theme.hover : .clear, in: .rect(cornerRadius: 6))
                .overlay {
                    RoundedRectangle(cornerRadius: 6).strokeBorder(isSelected ? Theme.outline : .clear, lineWidth: 1)
                }
                .contentShape(.rect)
        }
        .onHover { isHovering = $0 }
        .help(name)
        .accessibilityLabel(name)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
