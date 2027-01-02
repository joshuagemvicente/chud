import Foundation

/// Swaps an installed app for the one inside a disk image. The old app stays untouched if anything goes wrong.
enum UpdateInstaller {
    enum Failure: Error { case wrongApp, commandFailed(String) }

    static func install(from dmg: URL, over app: URL) throws {
        let files = FileManager.default
        // On the same disk as the app, so the swap is a single step.
        let folder = try files.url(for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: app, create: true)
        defer { try? files.removeItem(at: folder) }
        let disk = folder.appending(path: "disk")
        let newApp = folder.appending(path: "Chud.app")

        try run("/usr/bin/hdiutil", "attach", "-nobrowse", "-readonly", "-mountpoint", disk.path, dmg.path)
        defer { try? run("/usr/bin/hdiutil", "detach", "-force", disk.path) }
        try files.copyItem(at: disk.appending(path: "Chud.app"), to: newApp)

        // Catches a damaged app. It can't prove who made it: Chud is not signed with a developer certificate.
        try run("/usr/bin/codesign", "--verify", "--deep", "--strict", newApp.path)
        let (old, new) = try (info(of: app), info(of: newApp))
        // A release whose version wasn't raised would otherwise be offered again after every update.
        guard new.id == old.id, UpdateChecker.newerVersion(tag: new.version, than: old.version) != nil
        else { throw Failure.wrongApp }

        _ = try files.replaceItemAt(app, withItemAt: newApp, options: .usingNewMetadataOnly)
    }

    /// Read from the file, because `Bundle` remembers what it read before the swap.
    private static func info(of app: URL) throws -> (id: String, version: String) {
        let info = NSDictionary(contentsOf: app.appending(path: "Contents/Info.plist"))
        guard let id = info?["CFBundleIdentifier"] as? String, let version = info?["CFBundleShortVersionString"] as? String
        else { throw Failure.wrongApp }
        return (id, version)
    }

    private static func run(_ tool: String, _ arguments: String...) throws {
        let process = Process()
        process.executableURL = URL(filePath: tool)
        process.arguments = arguments
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        try process.run()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else { throw Failure.commandFailed(tool) }
    }
}
