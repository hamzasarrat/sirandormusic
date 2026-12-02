import Foundation
import WakeCore

/// Le poche chiamate alla Web API che servono (tutte disponibili in Development Mode).
enum SpotifyAPI {
    static let base = "https://api.spotify.com/v1"

    static func get(_ url: URL, token: String) async throws -> Data {
        var req = URLRequest(url: url)
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        for attempt in 0..<3 {
            let (data, response) = try await URLSession.shared.data(for: req)
            let http = response as? HTTPURLResponse
            if http?.statusCode == 429, attempt < 2 {
                let wait = Double(http?.value(forHTTPHeaderField: "Retry-After") ?? "2") ?? 2
                try await Task.sleep(nanoseconds: UInt64(min(wait, 10) * 1_000_000_000))
                continue
            }
            if http?.statusCode == 401 {
                await SpotifyAuth.shared.invalidateAccessToken()
            }
            if let code = http?.statusCode, code >= 400, (try? JSONSerialization.jsonObject(with: data)) == nil {
                throw SpotifyParsing.ParseError.api(status: code, message: HTTPURLResponse.localizedString(forStatusCode: code))
            }
            return data
        }
        throw SpotifyParsing.ParseError.api(status: 429, message: "troppe richieste, riprova tra poco")
    }

    static func displayName(token: String) async throws -> String? {
        let data = try await get(URL(string: "\(base)/me")!, token: token)
        let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        return (obj?["display_name"] as? String) ?? (obj?["id"] as? String)
    }

    static func myPlaylists(token: String) async throws -> [PlaylistInfo] {
        var url: URL? = URL(string: "\(base)/me/playlists?limit=50")
        var all: [PlaylistInfo] = []
        while let u = url, all.count < 1000 {
            let page = try SpotifyParsing.playlists(try await get(u, token: token))
            all += page.items
            url = page.next.flatMap(URL.init(string:))
        }
        return all
    }

    static func playlistTracks(id: String, token: String) async throws -> [Track] {
        var url: URL? = URL(string: "\(base)/playlists/\(id)/items?limit=50&additional_types=track")
        var all: [Track] = []
        while let u = url, all.count < 5000 {
            let page = try SpotifyParsing.playlistItems(try await get(u, token: token))
            all += page.items
            url = page.next.flatMap(URL.init(string:))
        }
        return all
    }

    static func playlistName(id: String, token: String) async throws -> String? {
        let data = try await get(URL(string: "\(base)/playlists/\(id)")!, token: token)
        let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        if let err = obj?["error"] as? [String: Any] {
            throw SpotifyParsing.ParseError.api(status: err["status"] as? Int ?? 0, message: err["message"] as? String ?? "")
        }
        return obj?["name"] as? String
    }
}
