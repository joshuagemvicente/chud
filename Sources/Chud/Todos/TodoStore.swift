import Foundation
import Observation

/// The list of to-dos. Every change is saved to a JSON file straight away.
@Observable final class TodoStore {
    private(set) var todos: [Todo] = []
    private(set) var error: String?
    @ObservationIgnored private let file: URL

    init(file: URL) {
        self.file = file
        guard FileManager.default.fileExists(atPath: file.path) else { return }
        do {
            todos = try JSONDecoder().decode([Todo].self, from: Data(contentsOf: file))
        } catch {
            // Keep the unreadable list: the next save would overwrite it.
            let backup = file.appendingPathExtension("bad-\(Int(Date().timeIntervalSince1970))")
            try? FileManager.default.moveItem(at: file, to: backup)
            self.error = "Couldn't read the list. Old file kept as \(backup.lastPathComponent)"
        }
    }

    func add(_ text: String) {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        todos.append(Todo(text: text))
        save()
    }

    func toggle(_ id: UUID) {
        guard let i = todos.firstIndex(where: { $0.id == id }) else { return }
        todos[i].done.toggle()
        save()
    }

    /// Blank text is ignored, keeping the old wording.
    func edit(_ id: UUID, text: String) {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, let i = todos.firstIndex(where: { $0.id == id }), todos[i].text != text else { return }
        todos[i].text = text
        save()
    }

    /// Nil removes the icon.
    func setIcon(_ id: UUID, to icon: TodoIcon?) {
        guard let i = todos.firstIndex(where: { $0.id == id }) else { return }
        todos[i].icon = icon?.rawValue
        save()
    }

    func delete(_ id: UUID) {
        todos.removeAll { $0.id == id }
        save()
    }

    private func save() {
        do {
            try FileManager.default.createDirectory(
                at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(todos).write(to: file, options: .atomic)
            error = nil
        } catch {
            self.error = "Couldn't save: \(error.localizedDescription)"
        }
    }
}
