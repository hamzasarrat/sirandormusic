import Foundation
import SpotifyiOS
import UIKit

/// Riproduzione tramite l'app Spotify (SDK App Remote): apre Spotify, fa partire la canzone e torna qui.
/// Funziona solo con l'app in primo piano, per questo la sveglia ha il pulsante "Spotify" e c'è la modalità notte.
@MainActor
final class SpotifyPlayer: NSObject {
    static let shared = SpotifyPlayer()

    private var remote: SPTAppRemote?
    private var remoteClientID: String?

    private func appRemote(clientID: String) -> SPTAppRemote {
        if let r = remote, remoteClientID == clientID { return r }
        let config = SPTConfiguration(clientID: clientID, redirectURL: URL(string: SpotifyAuth.redirectURI)!)
        let r = SPTAppRemote(configuration: config, logLevel: .error)
        remote = r
        remoteClientID = clientID
        return r
    }

    /// `uri` vuoto = riprende l'ultima canzone ascoltata (usato per la prova iniziale).
    func play(uri: String, clientID: String) {
        appRemote(clientID: clientID).authorizeAndPlayURI(uri) { installed in
            guard !installed else { return }
            Task { @MainActor in
                // Spotify non installato: apri la pagina dell'App Store
                if let url = URL(string: "itms-apps://apps.apple.com/app/id324684580") {
                    UIApplication.shared.open(url)
                }
                AppState.shared.message = "Installa l'app Spotify per far partire le canzoni."
            }
        }
    }

    /// true se l'URL è il ritorno da Spotify con esito positivo.
    func handle(url: URL) -> Bool {
        let clientID = AppState.shared.clientID
        guard !clientID.isEmpty, let params = appRemote(clientID: clientID).authorizationParameters(from: url) else {
            return false
        }
        if let error = params[SPTAppRemoteErrorDescriptionKey] {
            AppState.shared.message = "Spotify: \(error)"
            return false
        }
        return params[SPTAppRemoteAccessTokenKey] != nil
    }
}
