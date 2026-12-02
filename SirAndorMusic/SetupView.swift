import AuthenticationServices
import SwiftUI
import UIKit

struct SetupView: View {
    @EnvironmentObject var state: AppState
    @EnvironmentObject var auth: SpotifyAuth
    @Environment(\.dismiss) private var dismiss
    @Environment(\.webAuthenticationSession) private var webAuth
    @State private var clientID = ""
    @State private var busy = false
    @State private var error: String?

    private var bundleID: String { Bundle.main.bundleIdentifier ?? "?" }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("1. Apri developer.spotify.com/dashboard con il tuo account Spotify (Premium) e tocca **Create app**.")
                    copyRow("Redirect URI", SpotifyAuth.redirectURI)
                    copyRow("Bundle ID (iOS)", bundleID)
                    Text("Spunta **Web API** e **iOS**, salva e copia il **Client ID**.")
                    Link("Apri la dashboard di Spotify", destination: URL(string: "https://developer.spotify.com/dashboard")!)
                } header: {
                    Text("App Spotify (una volta sola)")
                }

                Section("2. Client ID") {
                    TextField("Incolla qui il Client ID", text: $clientID)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .font(.system(.body, design: .monospaced))
                }

                Section {
                    if auth.isLoggedIn {
                        LabeledContent("Collegato come", value: auth.userName ?? "Spotify")
                        Button("Prova: fai partire Spotify") {
                            saveClientID()
                            SpotifyPlayer.shared.play(uri: "", clientID: state.clientID)
                        }
                        Button("Scollega Spotify", role: .destructive) { auth.logout() }
                    } else {
                        Button {
                            Task { await login() }
                        } label: {
                            HStack {
                                Text("3. Accedi a Spotify")
                                if busy { Spacer(); ProgressView() }
                            }
                        }
                        .disabled(clientID.trimmingCharacters(in: .whitespaces).count < 20 || busy)
                    }
                    if let error { Text(error).foregroundStyle(.red).font(.footnote) }
                } footer: {
                    Text("\"Prova\" serve anche a dare il consenso nell'app Spotify la prima volta, così la mattina parte senza domande.")
                }

                Section("Aggiornamenti") {
                    LabeledContent("Versione", value: "\(Updater.installedVersion) (\(Updater.installedBuild))")
                    Button("Aggiungi la sorgente a SideStore") { Updater.addSourceToSideStore() }
                    Button("Controlla aggiornamenti") { Task { await state.checkForUpdate(force: true) } }
                    if let tag = state.updateTag {
                        Button("Installa \(tag) da SideStore") { Updater.openSideStore() }
                    }
                }
            }
            .navigationTitle("Impostazioni")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fine") {
                        saveClientID()
                        dismiss()
                    }
                }
            }
            .onAppear { clientID = state.clientID }
        }
    }

    private func copyRow(_ title: String, _ value: String) -> some View {
        Button {
            UIPasteboard.general.string = value
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.caption).foregroundStyle(.secondary)
                HStack {
                    Text(value).font(.system(.footnote, design: .monospaced)).foregroundStyle(.primary)
                    Spacer()
                    Image(systemName: "doc.on.doc").foregroundStyle(.tint)
                }
            }
        }
    }

    private func saveClientID() {
        let id = clientID.trimmingCharacters(in: .whitespacesAndNewlines)
        if id != state.clientID {
            state.clientID = id
            state.save()
        }
    }

    private func login() async {
        saveClientID()
        busy = true
        defer { busy = false }
        do {
            let request = auth.loginRequest(clientID: state.clientID)
            let callback = try await webAuth.authenticate(using: request.url, callbackURLScheme: "sirandormusic")
            try await auth.finishLogin(callback: callback, request: request, clientID: state.clientID)
            error = nil
            await state.refreshStalePlaylists()
        } catch let e as ASWebAuthenticationSessionError where e.code == .canceledLogin {
            // annullato
        } catch {
            self.error = error.localizedDescription
        }
    }
}
