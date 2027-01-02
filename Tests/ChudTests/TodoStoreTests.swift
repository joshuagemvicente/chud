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
        store.delete(store.todos[1].id)
        XCTAssertNil(store.error)

        let reopened = TodoStore(file: file)
        XCTAssertEqual(reopened.todos, store.todos)
        XCTAssertTrue(reopened.todos[0].done)
    }

    func testLabelsSurviveARestartAndDeletingOneTakesItOffEveryTodo() {
        let store = TodoStore(file: file)
        store.add("milk")
        store.add("eggs")
        let (milk, eggs) = (store.todos[0].id, store.todos[1].id)
        var shop = Label(text: " shop ", color: "red", icon: "cart")
        let home = Label(text: "home")

        store.addLabel(shop, to: milk)
        store.addLabel(home, to: milk)
        store.addLabel(Label(text: "  "), to: milk)
        store.toggleLabel(shop.id, on: eggs)
        XCTAssertEqual(store.labels.map(\.text), ["shop", "home"])
        XCTAssertEqual(store.todos.map(\.labels), [[shop.id, home.id], [shop.id]])

        shop.text = "errands"
        store.editLabel(shop)
        shop.text = " "
        store.editLabel(shop)
        store.toggleLabel(home.id, on: milk)
        XCTAssertNil(store.error)

        let reopened = TodoStore(file: file)
        XCTAssertEqual(reopened.labels, store.labels)
        XCTAssertEqual(reopened.labels.map(\.text), ["errands", "home"])
        XCTAssertEqual(reopened.todos.map(\.labels), [[shop.id], [shop.id]])

        reopened.deleteLabel(shop.id)
        XCTAssertEqual(TodoStore(file: file).labels, [home])
        XCTAssertEqual(TodoStore(file: file).todos.map(\.labels), [[], []])
    }

    /// Lists saved before labels existed, some with an icon on the to-do itself, must still open.
    func testListsFromBeforeLabelsStillOpen() throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data(#"[{"id":"\#(UUID())","text":"old","done":true},{"id":"\#(UUID())","text":"new","done":false,"icon":"cart"}]"#.utf8)
            .write(to: file)

        let store = TodoStore(file: file)
        XCTAssertNil(store.error)
        XCTAssertEqual(store.todos.map(\.text), ["old", "new"])
        XCTAssertNil(store.todos[0].labels)
    }

    func testEveryLabelIconHasAnImage() throws {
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
