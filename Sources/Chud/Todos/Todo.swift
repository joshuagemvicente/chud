import Foundation

struct Todo: Codable, Identifiable, Equatable {
    var id = UUID()
    var text: String
    var done = false
    /// The ids of its `Label`s. Nil in lists saved before labels existed.
    var labels: [UUID]?
}
