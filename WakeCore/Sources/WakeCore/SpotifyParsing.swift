import Foundation

/// Lettura delle risposte della Web API di Spotify (formato dopo le modifiche di febbraio 2026:
/// `items[].item` al posto di `items[].track`; si accettano entrambi).
public enum SpotifyParsing {
    public struct Page<T> {
        public var items: [T]
        public var next: String?
    }

    static func object(_ data: Data) throws -> [String: Any] {
        guard let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw ParseError.notAnObject
        }
        if let err = obj["error"] as? [String: Any] {
            throw ParseError.api(status: err["status"] as? Int ?? 0, message: err["message"] as? String ?? "")
        }
        return obj
    }

    public enum ParseError: Error, Equatable, LocalizedError {
        case notAnObject
        case api(status: Int, message: String)

        public var errorDescription: String? {
            switch self {
            case .notAnObject: return "Risposta di Spotify non valida"
            case let .api(status, message): return "Spotify \(status): \(message)"
            }
        }
    }

    static func firstImage(_ any: Any?) -> String? {
        guard let images = any as? [[String: Any]], !images.isEmpty else { return nil }
        // la più piccola che sia almeno 200 px, altrimenti la prima
        let sorted = images.sorted { ($0["width"] as? Int ?? 0) < ($1["width"] as? Int ?? 0) }
        let pick = sorted.first { ($0["width"] as? Int ?? 0) >= 200 } ?? images[0]
        return pick["url"] as? String
    }

    public static func playlists(_ data: Data) throws -> Page<PlaylistInfo> {
        let obj = try object(data)
        let raw = obj["items"] as? [Any] ?? []
        let items: [PlaylistInfo] = raw.compactMap { any in
            guard let p = any as? [String: Any], let id = p["id"] as? String else { return nil }
            let totalHolder = (p["items"] as? [String: Any]) ?? (p["tracks"] as? [String: Any])
            return PlaylistInfo(id: id, name: p["name"] as? String ?? "Playlist",
                                imageURL: firstImage(p["images"]), total: totalHolder?["total"] as? Int ?? 0)
        }
        return Page(items: items, next: obj["next"] as? String)
    }

    public static func playlistItems(_ data: Data) throws -> Page<Track> {
        let obj = try object(data)
        let raw = obj["items"] as? [Any] ?? []
        let items: [Track] = raw.compactMap { any in
            guard let entry = any as? [String: Any] else { return nil }
            if entry["is_local"] as? Bool == true { return nil }
            guard let t = (entry["item"] as? [String: Any]) ?? (entry["track"] as? [String: Any]) else { return nil }
            if let type = t["type"] as? String, type != "track" { return nil }
            if t["is_local"] as? Bool == true { return nil }
            guard let uri = t["uri"] as? String, uri.hasPrefix("spotify:track:") else { return nil }
            let artists = (t["artists"] as? [[String: Any]] ?? []).compactMap { $0["name"] as? String }
            let album = t["album"] as? [String: Any]
            return Track(uri: uri, name: t["name"] as? String ?? "Senza titolo",
                         artist: artists.joined(separator: ", "), imageURL: firstImage(album?["images"]))
        }
        return Page(items: items, next: obj["next"] as? String)
    }

    /// Estrae l'id da un link o URI di playlist ("https://open.spotify.com/playlist/ID?si=..", "spotify:playlist:ID" o l'id).
    public static func playlistID(fromLink text: String) -> String? {
        let s = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("spotify:playlist:") {
            let id = String(s.dropFirst("spotify:playlist:".count))
            return isID(id) ? id : nil
        }
        if let url = URL(string: s), let host = url.host, host.contains("spotify") {
            let parts = url.pathComponents
            if let i = parts.firstIndex(of: "playlist"), i + 1 < parts.count, isID(parts[i + 1]) {
                return parts[i + 1]
            }
            return nil
        }
        return isID(s) ? s : nil
    }

    static func isID(_ s: String) -> Bool {
        s.count == 22 && s.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber) }
    }
}
