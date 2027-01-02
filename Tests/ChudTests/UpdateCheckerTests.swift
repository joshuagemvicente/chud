import XCTest
@testable import Chud

final class UpdateCheckerTests: XCTestCase {
    func testOnlyNewerVersionsAreOffered() {
        XCTAssertEqual(UpdateChecker.newerVersion(tag: "v0.3.0", than: "0.2.0"), "0.3.0")
        XCTAssertEqual(UpdateChecker.newerVersion(tag: "v0.10.0", than: "0.9.0"), "0.10.0")
        XCTAssertNil(UpdateChecker.newerVersion(tag: "v0.2.0", than: "0.2.0"))
        XCTAssertNil(UpdateChecker.newerVersion(tag: "v0.2.0", than: "0.3.0"))
    }

    func testInstallsOnlyAnIntactNewerApp() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let installed = try makeApp("0.9.0", in: folder.appending(path: "installed"))
        func version() -> String? {
            NSDictionary(contentsOf: installed.appending(path: "Contents/Info.plist"))?["CFBundleShortVersionString"] as? String
        }

        let damaged = folder.appending(path: "damaged")
        let app = try makeApp("0.10.0", in: damaged)
        try Data("changed".utf8).write(to: app.appending(path: "Contents/MacOS/Chud"))
        XCTAssertThrowsError(try UpdateInstaller.install(from: makeDiskImage(of: damaged), over: installed))
        XCTAssertEqual(version(), "0.9.0")

        let newer = folder.appending(path: "newer")
        _ = try makeApp("0.10.0", in: newer)
        let image = try makeDiskImage(of: newer)
        try UpdateInstaller.install(from: image, over: installed)
        XCTAssertEqual(version(), "0.10.0")
        XCTAssertThrowsError(try UpdateInstaller.install(from: image, over: installed), "same version again")
    }

    private func makeApp(_ version: String, in folder: URL) throws -> URL {
        let app = folder.appending(path: "Chud.app")
        let programs = app.appending(path: "Contents/MacOS")
        try FileManager.default.createDirectory(at: programs, withIntermediateDirectories: true)
        try FileManager.default.copyItem(atPath: "/usr/bin/true", toPath: programs.appending(path: "Chud").path)
        let info: NSDictionary = [
            "CFBundleIdentifier": "local.chud.test", "CFBundleExecutable": "Chud", "CFBundleShortVersionString": version,
        ]
        try info.write(to: app.appending(path: "Contents/Info.plist"))
        try run("/usr/bin/codesign", "--force", "--sign", "-", app.path)
        return app
    }

    private func makeDiskImage(of folder: URL) throws -> URL {
        let image = folder.appendingPathExtension("dmg")
        try run("/usr/bin/hdiutil", "create", "-quiet", "-fs", "HFS+", "-layout", "NONE", "-srcfolder", folder.path, image.path)
        return image
    }

    private func run(_ tool: String, _ arguments: String...) throws {
        let process = try Process.run(URL(filePath: tool), arguments: arguments)
        process.waitUntilExit()
        XCTAssertEqual(process.terminationStatus, 0, tool)
    }
}
