import Foundation

struct Todo: Codable, Identifiable, Equatable {
    var id = UUID()
    var text: String
    var done = false
    /// A `TodoIcon` name. Kept as text so a name this version doesn't know can't make the whole list unreadable.
    var icon: String?
}
