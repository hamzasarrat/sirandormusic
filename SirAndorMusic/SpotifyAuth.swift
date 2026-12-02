import CryptoKit
import Foundation
import Security

/// Login Spotify con PKCE (nessun segreto nell'app). Serve solo per leggere le playlist.
/// Da febbraio 2026 l'app sviluppatore Spotify deve appartenere a un account Premium.
@MainActor
final class SpotifyAuth: ObservableObject {
    static let shared = SpotifyAuth()
    static let redirectURI = "sirandormusic://callback"
    static let scopes = "playlist-read-private playlist-read-collaborative user-read-private"

    @Published private(set) var isLoggedIn: Bool
    @Published private(set) var userName: String?

    private var accessToken: String?
    private var expiry: Date = .distantPast

    init() {
        isLoggedIn = Keychain.get("refresh_token") != nil
        userName = UserDefaults.standard.string(forKey: "spotifyUserName")
    }

    struct LoginRequest {
        let url: URL
        let verifier: String
        let state: String
    }

    func loginRequest(clientID: String) -> LoginRequest {
        let verifier = Self.randomString(64)
        let state = Self.randomString(16)
        var c = URLComponents(string: "https://accounts.spotify.com/authorize")!
        c.queryItems = [
            .init(name: "client_id", value: clientID),
            .init(name: "response_type", value: "code"),
            .init(name: "redirect_uri", value: Self.redirectURI),
            .init(name: "code_challenge_method", value: "S256"),
            .init(name: "code_challenge", value: Self.challenge(verifier)),
            .init(name: "scope", value: Self.scopes),
            .init(name: "state", value: state),
        ]
        return LoginRequest(url: c.url!, verifier: verifier, state: state)
    }

    func finishLogin(callback: URL, request: LoginRequest, clientID: String) async throws {
        let items = URLComponents(url: callback, resolvingAgainstBaseURL: false)?.queryItems ?? []
        if let err = items.first(where: { $0.name == "error" })?.value {
            throw AuthError.message(err == "access_denied" ? "Accesso negato" : err)
        }
        guard items.first(where: { $0.name == "state" })?.value == request.state,
              let code = items.first(where: { $0.name == "code" })?.value else {
            throw AuthError.message("Risposta di Spotify non valida")
        }
        try await tokenRequest([
            "grant_type": "authorization_code",
            "code": code,
            "redirect_uri": Self.redirectURI,
            "client_id": clientID,
            "code_verifier": request.verifier,
        ])
        isLoggedIn = true
        if let token = accessToken, let name = try? await SpotifyAPI.displayName(token: token) {
            userName = name
            UserDefaults.standard.set(name, forKey: "spotifyUserName")
        }
    }

    func logout() {
        Keychain.set(nil, for: "refresh_token")
        accessToken = nil
        expiry = .distantPast
        isLoggedIn = false
        userName = nil
        UserDefaults.standard.removeObject(forKey: "spotifyUserName")
    }

    func validToken(clientID: String) async throws -> String {
        if let t = accessToken, expiry > Date().addingTimeInterval(60) { return t }
        guard let refresh = Keychain.get("refresh_token") else {
            isLoggedIn = false
            throw AuthError.message("Accedi di nuovo a Spotify")
        }
        try await tokenRequest(["grant_type": "refresh_token", "refresh_token": refresh, "client_id": clientID])
        guard let t = accessToken else { throw AuthError.message("Token Spotify mancante") }
        return t
    }

    func invalidateAccessToken() {
        accessToken = nil
        expiry = .distantPast
    }

    private func tokenRequest(_ params: [String: String]) async throws {
        var req = URLRequest(url: URL(string: "https://accounts.spotify.com/api/token")!)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        req.httpBody = Self.form(params).data(using: .utf8)
        let (data, response) = try await URLSession.shared.data(for: req)
        let obj = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] ?? [:]
        guard (response as? HTTPURLResponse)?.statusCode == 200, let token = obj["access_token"] as? String else {
            let desc = obj["error_description"] as? String ?? obj["error"] as? String ?? "errore sconosciuto"
            if obj["error"] as? String == "invalid_grant" { logout() }
            throw AuthError.message("Login Spotify: \(desc)")
        }
        accessToken = token
        expiry = Date().addingTimeInterval(TimeInterval(obj["expires_in"] as? Int ?? 3600))
        if let refresh = obj["refresh_token"] as? String {
            Keychain.set(refresh, for: "refresh_token")
        }
    }

    enum AuthError: LocalizedError {
        case message(String)
        var errorDescription: String? {
            switch self { case let .message(m): return m }
        }
    }

    // MARK: - PKCE

    static func randomString(_ bytes: Int) -> String {
        var data = Data(count: bytes)
        _ = data.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, bytes, $0.baseAddress!) }
        return base64url(data)
    }

    static func challenge(_ verifier: String) -> String {
        base64url(Data(SHA256.hash(data: Data(verifier.utf8))))
    }

    static func base64url(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    static func form(_ params: [String: String]) -> String {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        return params.map { k, v in
            "\(k)=\(v.addingPercentEncoding(withAllowedCharacters: allowed) ?? v)"
        }.joined(separator: "&")
    }
}

/// Portachiavi per il refresh token (con ripiego su UserDefaults se il portachiavi non è disponibile).
enum Keychain {
    private static let service = "sirandormusic"

    static func set(_ value: String?, for key: String) {
        let base: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
        ]
        SecItemDelete(base as CFDictionary)
        UserDefaults.standard.removeObject(forKey: "kc." + key)
        guard let value else { return }
        var add = base
        add[kSecValueData as String] = Data(value.utf8)
        add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
        if SecItemAdd(add as CFDictionary, nil) != errSecSuccess {
            UserDefaults.standard.set(value, forKey: "kc." + key)
        }
    }

    static func get(_ key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var out: AnyObject?
        if SecItemCopyMatching(query as CFDictionary, &out) == errSecSuccess, let data = out as? Data {
            return String(data: data, encoding: .utf8)
        }
        return UserDefaults.standard.string(forKey: "kc." + key)
    }
}
