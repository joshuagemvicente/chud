import SwiftUI

/// The user's choice of light or dark. `system` follows the Mac.
enum Appearance: String, CaseIterable {
    case system, light, dark

    /// Nil means: use whatever the Mac is set to.
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }

    var next: Appearance {
        let all = Self.allCases
        return all[(all.firstIndex(of: self)! + 1) % all.count]
    }

    var icon: Icon {
        switch self {
        case .system: .system
        case .light: .light
        case .dark: .dark
        }
    }
}
