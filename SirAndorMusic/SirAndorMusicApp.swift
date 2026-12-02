import SwiftUI

@main
struct SirAndorMusicApp: App {
    @StateObject private var state = AppState.shared
    @StateObject private var auth = SpotifyAuth.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(state)
                .environmentObject(auth)
                .onOpenURL { url in
                    // ritorno da Spotify dopo "autorizza e riproduci"
                    if SpotifyPlayer.shared.handle(url: url) {
                        state.spotifyPlaybackConfirmed()
                    }
                }
                .onReceive(NotificationCenter.default.publisher(for: .sirAndorMusicPendingPlay)) { _ in
                    state.handlePendingPlay()
                }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { state.didBecomeActive() }
        }
    }
}

extension Notification.Name {
    static let sirAndorMusicPendingPlay = Notification.Name("sirAndorMusicPendingPlay")
}
