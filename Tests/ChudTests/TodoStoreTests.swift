import XCTest
@testable import Chud

final class TodoStoreTests: XCTestCase {
    private let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    private var file: URL { folder.appending(path: "todos.json") }

    override func tearDown() { try? FileManager.default.removeItem(at: folder) }

    func testChangesSurviveARestart() {
        let store = TodoStore(file: file)
        store.add("  milk ")
        store.add("   ")
        store.add("eggs")
        XCTAssertEqual(store.todos.map(\.text), ["milk", "eggs"])

        store.edit(store.todos[0].id, text: " oat milk ")
        store.edit(store.todos[1].id, text: "  ")
        XCTAssertEqual(store.todos.map(\.text), ["oat milk", "eggs"])

        store.toggle(store.todos[0].id)
        store.setIcon(store.todos[0].id, to: .cart)
        store.delete(store.todos[1].id)
        XCTAssertNil(store.error)

        let reopened = TodoStore(file: file)
        XCTAssertEqual(reopened.todos, store.todos)
        XCTAssertTrue(reopened.todos[0].done)
        XCTAssertEqual(reopened.todos[0].icon, "cart")
    }

    /// Lists saved before icons existed, or by a newer version with more of them, must still open.
    func testMissingAndUnknownIconsStillOpen() throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data(#"[{"id":"\#(UUID())","text":"old","done":true},{"id":"\#(UUID())","text":"new","done":false,"icon":"zebra"}]"#.utf8)
            .write(to: file)

        let store = TodoStore(file: file)
        XCTAssertNil(store.error)
        XCTAssertEqual(store.todos.map(\.text), ["old", "new"])
        XCTAssertNil(store.todos[0].icon)
    }

    func testEveryTodoIconHasAnImage() throws {
        let folder = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../../Resources/Icons/Todo")
        let files = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
        XCTAssertEqual(
            Set(files.map { $0.deletingPathExtension().lastPathComponent }), Set(TodoIcon.allCases.map(\.rawValue)))
    }

    func testUnreadableListIsKeptAsABackup() throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data("broken".utf8).write(to: file)

        let store = TodoStore(file: file)
        XCTAssertNotNil(store.error)
        store.add("new")

        let backups = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
            .filter { $0.lastPathComponent.contains("bad-") }
        XCTAssertEqual(backups.count, 1)
        XCTAssertEqual(try String(contentsOf: backups[0], encoding: .utf8), "broken")
    }
}
