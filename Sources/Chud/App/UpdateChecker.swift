import AppKit
import Observation

/// Asks GitHub whether a newer Chud has been released, and installs it when the user says so.
@MainActor @Observable final class UpdateChecker {
    static let downloadPage = URL(string: "https://github.com/joshuagemvicente/chud/releases/latest")!
    private static let installer = downloadPage.appending(path: "download/Chud.dmg")
    private static let latestRelease = URL(string: "https://api.github.com/repos/joshuagemvicente/chud/releases/latest")!

    /// Nil when Chud is up to date, or GitHub couldn't be reached.
    private(set) var newVersion: String?
    private(set) var progress = Progress.notStarted

    enum Progress { case notStarted, installing, failed }

    private struct Release: Decodable { let tag_name: String }

    /// Checks now and every six hours, because Chud can stay open for weeks.
    func start() {
        Task {
            while true {
                await check()
                try? await Task.sleep(for: .seconds(6 * 60 * 60))
            }
        }
    }

    /// Downloads the new version, swaps it in and reopens Chud. Needs no server: GitHub hosts the installer.
    func install() {
        guard progress != .installing else { return }
        progress = .installing
        Task {
            do {
                let (dmg, response) = try await URLSession.shared.download(from: Self.installer)
                defer { try? FileManager.default.removeItem(at: dmg) }
                guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
                let app = Bundle.main.bundleURL
                try await Task.detached { try UpdateInstaller.install(from: dmg, over: app) }.value

                let configuration = NSWorkspace.OpenConfiguration()
                configuration.createsNewApplicationInstance = true
                try await NSWorkspace.shared.openApplication(at: app, configuration: configuration)
                NSApp.terminate(nil)
            } catch {
                NSLog("Update failed: \(error)")
                progress = .failed
            }
        }
    }

    private func check() async {
        // A failed check is not worth bothering the user with: the next one will do.
        guard let current = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String,
              let (data, _) = try? await URLSession.shared.data(from: Self.latestRelease),
              let tag = try? JSONDecoder().decode(Release.self, from: data).tag_name
        else { return }
        newVersion = Self.newerVersion(tag: tag, than: current)
    }

    /// The version in a tag such as "v0.3.0", if it is newer than `current`.
    nonisolated static func newerVersion(tag: String, than current: String) -> String? {
        let version = tag.hasPrefix("v") ? String(tag.dropFirst()) : tag
        return current.compare(version, options: .numeric) == .orderedAscending ? version : nil
    }
}
