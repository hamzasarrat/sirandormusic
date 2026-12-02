import AlarmKit
import AppIntents
import Foundation

/// Pulsante "Spotify" della sveglia: ferma il suono e apre l'app, che fa partire la canzone del giorno.
struct PlaySpotifyIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Ascolta su Spotify"
    static var description = IntentDescription("Ferma la sveglia e fa partire su Spotify la canzone estratta.")
    static var openAppWhenRun: Bool = true
    static var isDiscoverable: Bool = false

    @Parameter(title: "Sveglia")
    var alarmID: String

    init() {}

    init(alarmID: String) {
        self.alarmID = alarmID
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        if let id = UUID(uuidString: alarmID) {
            try? AlarmManager.shared.stop(id: id)
        }
        PendingWake.set(alarmID)
        NotificationCenter.default.post(name: .sirAndorMusicPendingPlay, object: nil)
        return .result()
    }
}
