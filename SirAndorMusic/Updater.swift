import Foundation
import UIKit
import WakeCore

/// Aggiornamenti: ogni build di GitHub Actions pubblica una release `v1.0.N` con SirAndorMusic.ipa e aggiorna la
/// sorgente SideStore. L'app controlla l'ultima release e, se è più nuova, manda a SideStore per installarla.
enum Updater {
    static let repo = "hamzasarrat/sirandormusic"
    static let sourceURL = "https://raw.githubusercontent.com/\(repo)/sidestore/source.json"

    static var installedBuild: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "0"
    }

    static var installedVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
    }

    static func newerRelease() async -> String? {
        guard let url = URL(string: "https://api.github.com/repos/\(repo)/releases/latest") else { return nil }
        var req = URLRequest(url: url)
        req.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        guard let (data, _) = try? await URLSession.shared.data(for: req),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let tag = obj["tag_name"] as? String else { return nil }
        return Version.isNewer(tag: tag, than: installedBuild) ? tag : nil
    }

    @MainActor
    static func openSideStore() {
        open("sidestore://") { ok in
            if !ok { open("https://github.com/\(repo)/releases/latest") }
        }
    }

    @MainActor
    static func addSourceToSideStore() {
        let encoded = sourceURL.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? sourceURL
        open("sidestore://source?url=\(encoded)") { ok in
            if !ok { UIPasteboard.general.string = sourceURL }
        }
    }

    @MainActor
    private static func open(_ s: String, done: @escaping (Bool) -> Void = { _ in }) {
        guard let url = URL(string: s) else { return done(false) }
        UIApplication.shared.open(url, options: [:], completionHandler: done)
    }
}
