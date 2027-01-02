import Foundation
import Observation

/// The to-dos and their labels. Every change is saved straight away, to two JSON files in the same folder.
@Observable final class TodoStore {
    private(set) var todos: [Todo] = []
    private(set) var labels: [Label] = []
    private(set) var error: String?
    @ObservationIgnored private let file: URL
    private var labelsFile: URL { file.deletingLastPathComponent().appending(path: "labels.json") }

    init(file: URL) {
        self.file = file
        todos = read(file)
        labels = read(labelsFile)
    }

    private func read<Item: Decodable>(_ file: URL) -> [Item] {
        guard FileManager.default.fileExists(atPath: file.path) else { return [] }
        do {
            return try JSONDecoder().decode([Item].self, from: Data(contentsOf: file))
        } catch {
            // Keep the unreadable list: the next save would overwrite it.
            let backup = file.appendingPathExtension("bad-\(Int(Date().timeIntervalSince1970))")
            try? FileManager.default.moveItem(at: file, to: backup)
            self.error = "Couldn't read the list. Old file kept as \(backup.lastPathComponent)"
            return []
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

    func delete(_ id: UUID) {
        todos.removeAll { $0.id == id }
        save()
    }

    /// Makes a label and puts it on a to-do. Blank names are ignored.
    func addLabel(_ label: Label, to todo: UUID) {
        guard let label = trimmed(label) else { return }
        labels.append(label)
        toggleLabel(label.id, on: todo)
    }

    /// Blank names are ignored, keeping the old label.
    func editLabel(_ label: Label) {
        guard let label = trimmed(label), let i = labels.firstIndex(where: { $0.id == label.id }) else { return }
        labels[i] = label
        save()
    }

    /// Also takes it off every to-do.
    func deleteLabel(_ id: UUID) {
        labels.removeAll { $0.id == id }
        for i in todos.indices { todos[i].labels?.removeAll { $0 == id } }
        save()
    }

    func toggleLabel(_ id: UUID, on todo: UUID) {
        guard let i = todos.firstIndex(where: { $0.id == todo }) else { return }
        var ids = todos[i].labels ?? []
        if ids.contains(id) { ids.removeAll { $0 == id } } else { ids.append(id) }
        todos[i].labels = ids
        save()
    }

    private func trimmed(_ label: Label) -> Label? {
        var label = label
        label.text = label.text.trimmingCharacters(in: .whitespacesAndNewlines)
        return label.text.isEmpty ? nil : label
    }

    private func save() {
        do {
            try FileManager.default.createDirectory(
                at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(todos).write(to: file, options: .atomic)
            try JSONEncoder().encode(labels).write(to: labelsFile, options: .atomic)
            error = nil
        } catch {
            self.error = "Couldn't save: \(error.localizedDescription)"
        }
    }
}
