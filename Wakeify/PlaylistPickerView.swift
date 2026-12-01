import SwiftUI
import WakeCore

struct PlaylistPickerView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedID: String?
    @Binding var selectedName: String?

    @State private var playlists: [PlaylistInfo] = []
    @State private var loading = false
    @State private var error: String?
    @State private var link = ""

    var body: some View {
        List {
            if !state.spotifyReady {
                Text("Prima collega Spotify dall'ingranaggio nella schermata principale.")
                    .foregroundStyle(.secondary)
            }
            Section {
                TextField("Incolla il link di una playlist", text: $link)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Button("Usa questo link") { Task { await useLink() } }
                    .disabled(SpotifyParsing.playlistID(fromLink: link) == nil)
            } footer: {
                Text("In Spotify: ⋯ sulla playlist › Condividi › Copia link. Con le regole attuali di Spotify funzionano le playlist sue o di cui è collaboratrice.")
            }

            Section("Le tue playlist") {
                if loading { ProgressView() }
                if let error { Text(error).foregroundStyle(.red).font(.footnote) }
                ForEach(playlists) { p in
                    Button {
                        select(id: p.id, name: p.name)
                    } label: {
                        HStack {
                            AsyncImage(url: p.imageURL.flatMap(URL.init(string:))) { img in
                                img.resizable().scaledToFill()
                            } placeholder: {
                                Color.secondary.opacity(0.2)
                            }
                            .frame(width: 44, height: 44)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                            VStack(alignment: .leading) {
                                Text(p.name).foregroundStyle(.primary)
                                if p.total > 0 {
                                    Text("\(p.total) brani").font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            if p.id == selectedID { Image(systemName: "checkmark").foregroundStyle(.tint) }
                        }
                    }
                }
            }
        }
        .navigationTitle("Playlist")
        .task { await load() }
        .refreshable { await load() }
    }

    private func select(id: String, name: String) {
        selectedID = id
        selectedName = name
        dismiss()
    }

    private func load() async {
        guard state.spotifyReady else { return }
        loading = true
        defer { loading = false }
        do {
            let token = try await SpotifyAuth.shared.validToken(clientID: state.clientID)
            playlists = try await SpotifyAPI.myPlaylists(token: token)
            error = nil
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func useLink() async {
        guard let id = SpotifyParsing.playlistID(fromLink: link) else { return }
        var name = "Playlist"
        if state.spotifyReady, let token = try? await SpotifyAuth.shared.validToken(clientID: state.clientID),
           let n = try? await SpotifyAPI.playlistName(id: id, token: token) {
            name = n
        }
        select(id: id, name: name)
    }
}
