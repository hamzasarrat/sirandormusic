import SwiftUI
import WakeCore

struct ContentView: View {
    @EnvironmentObject var state: AppState
    @EnvironmentObject var auth: SpotifyAuth
    @State private var editing: AlarmItem?
    @State private var showSetup = false
    @State private var showNight = false

    var body: some View {
        NavigationStack {
            List {
                if let tag = state.updateTag {
                    Section {
                        Button {
                            Updater.openSideStore()
                        } label: {
                            Label("Aggiornamento \(tag) disponibile: apri SideStore", systemImage: "arrow.down.circle.fill")
                        }
                    }
                }

                if !state.spotifyReady {
                    Section {
                        Button { showSetup = true } label: {
                            Label("Collega Spotify", systemImage: "music.note")
                        }
                    } footer: {
                        Text("Serve una volta sola, per leggere le playlist.")
                    }
                }

                if !state.alarmsAuthorized {
                    Section {
                        Button {
                            Task {
                                state.alarmsAuthorized = await AlarmScheduler.requestAuthorization()
                                await AlarmScheduler.reconcile(state)
                            }
                        } label: {
                            Label("Consenti le sveglie", systemImage: "alarm")
                        }
                    } footer: {
                        Text("Senza questo permesso le sveglie non suonano. Se l'hai negato: Impostazioni › SirAndorMusic › Sveglie.")
                    }
                }

                Section {
                    if state.alarms.isEmpty {
                        Text("Nessuna sveglia. Tocca + per crearne una.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(state.alarms) { alarm in
                        AlarmRow(alarm: alarm)
                            .contentShape(Rectangle())
                            .onTapGesture { editing = alarm }
                    }
                    .onDelete { offsets in
                        for i in offsets { state.delete(state.alarms[i].id) }
                    }
                } header: {
                    if let next = state.upcoming() {
                        Text("Prossima \(Schedule.countdownText(from: Date(), to: next.1))")
                    }
                }

                if !state.alarms.isEmpty {
                    Section {
                        Button { showNight = true } label: {
                            Label("Modalità notte", systemImage: "moon.stars.fill")
                        }
                    } footer: {
                        Text("Lascia l'app aperta sul comodino, in carica: all'ora della sveglia parte da sola la canzone su Spotify. Se blocchi il telefono suona la sveglia normale con il pulsante Spotify.")
                    }
                }
            }
            .navigationTitle("SirAndorMusic")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showSetup = true } label: { Image(systemName: "gearshape") }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editing = AlarmItem(playlistID: state.alarms.last?.playlistID,
                                            playlistName: state.alarms.last?.playlistName)
                    } label: { Image(systemName: "plus") }
                }
            }
            .sheet(item: $editing) { alarm in
                AlarmEditView(alarm: alarm, isNew: !state.alarms.contains { $0.id == alarm.id })
            }
            .sheet(isPresented: $showSetup) { SetupView() }
            .fullScreenCover(isPresented: $showNight) { NightView() }
            .alert("SirAndorMusic", isPresented: Binding(get: { state.message != nil }, set: { if !$0 { state.message = nil } })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(state.message ?? "")
            }
            .refreshable {
                for id in Set(state.alarms.compactMap(\.playlistID)) { await state.refreshTracks(id) }
                await state.checkForUpdate(force: true)
            }
        }
    }
}

struct AlarmRow: View {
    @EnvironmentObject var state: AppState
    let alarm: AlarmItem

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(alarm.timeText)
                    .font(.system(size: 44, weight: .light, design: .rounded))
                    .monospacedDigit()
                Text([alarm.label, alarm.daysText].filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if let t = alarm.nextTrack {
                    Label("\(t.name) · \(t.artist)", systemImage: "music.note")
                        .font(.footnote)
                        .lineLimit(1)
                        .foregroundStyle(.green)
                } else if let name = alarm.playlistName {
                    Label(name, systemImage: "music.note.list")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    Label("Nessuna playlist", systemImage: "exclamationmark.triangle")
                        .font(.footnote)
                        .foregroundStyle(.orange)
                }
            }
            .opacity(alarm.enabled ? 1 : 0.45)
            Spacer()
            Toggle("", isOn: Binding(get: { alarm.enabled }, set: { state.setEnabled(alarm.id, $0) }))
                .labelsHidden()
        }
        .padding(.vertical, 4)
    }
}
