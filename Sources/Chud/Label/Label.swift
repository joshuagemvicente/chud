import Foundation

struct Label: Codable, Identifiable, Equatable {
    var id = UUID()
    var text: String
    /// A `LabelColor` name. Like `icon`, kept as text so a name this version doesn't know can't make the whole list unreadable.
    var color: String?
    /// A `TodoIcon` name.
    var icon: String?
}
