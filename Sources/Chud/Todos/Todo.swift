import Foundation

struct Todo: Codable, Identifiable, Equatable {
    var id = UUID()
    var text: String
    var done = false
}
