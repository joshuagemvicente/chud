import SwiftUI

struct LabelChip: View {
    let label: Label

    private var tint: Color { label.color.flatMap(LabelColor.init)?.color ?? Theme.muted }

    var body: some View {
        HStack(spacing: 4) {
            if let icon = label.icon.flatMap(TodoIcon.init) {
                Image(nsImage: icon.nsImage).resizable().frame(width: 12, height: 12).foregroundStyle(tint)
            } else {
                Circle().fill(tint).frame(width: 7, height: 7)
            }
            Text(label.text).lineLimit(1)
        }
        .font(.system(size: 11))
        .padding(.horizontal, 7)
        .padding(.vertical, 2)
        .background(tint.opacity(0.18), in: .capsule)
    }
}

extension LabelColor {
    var color: Color {
        switch self {
        case .red: .red
        case .orange: .orange
        case .yellow: .yellow
        case .green: .green
        case .blue: .blue
        case .purple: .purple
        case .pink: .pink
        }
    }
}
