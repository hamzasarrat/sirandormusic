import Foundation

public enum Version {
    /// Numero di build da un tag di release ("v1.0.42" -> 42).
    public static func build(fromTag tag: String) -> Int? {
        guard let last = tag.split(separator: ".").last else { return nil }
        return Int(last.filter(\.isNumber))
    }

    /// true se la release remota è più nuova della build installata.
    public static func isNewer(tag: String, than installedBuild: String) -> Bool {
        guard let remote = build(fromTag: tag) else { return false }
        guard let local = Int(installedBuild) else { return true }
        return remote > local
    }
}
