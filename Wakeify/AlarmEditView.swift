import SwiftUI
import WakeCore

struct AlarmEditView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    @State var alarm: AlarmItem
    let isNew: Bool

    private var time: Binding<Date> {
        Binding(
            get: { Calendar.current.date(bySettingHour: alarm.hour, minute: alarm.minute, second: 0, of: Date()) ?? Date() },
            set: { d in
                alarm.hour = Calendar.current.component(.hour, from: d)
                alarm.minute = Calendar.current.component(.minute, from: d)
            })
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker("Ora", selection: time, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                        .frame(maxWidth: .infinity)
                }

                Section("Ripeti") {
                    HStack(spacing: 6) {
                        ForEach(Weekdays.displayOrder, id: \.self) { d in
                            let on = alarm.weekdays.contains(d)
                            Button {
                                if on { alarm.weekdays.remove(d) } else { alarm.weekdays.insert(d) }
                            } label: {
                                Text(String(Weekdays.short[d - 1].prefix(1)))
                                    .font(.headline)
                                    .frame(width: 38, height: 38)
                                    .background(Circle().fill(on ? Color.accentColor : Color.secondary.opacity(0.15)))
                                    .foregroundStyle(on ? .white : .primary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    Text(alarm.daysText).font(.footnote).foregroundStyle(.secondary)
                }

                Section("Nome") {
                    TextField("Sveglia", text: $alarm.label)
                }

                Section {
                    NavigationLink {
                        PlaylistPickerView(selectedID: $alarm.playlistID, selectedName: $alarm.playlistName)
                    } label: {
                        LabeledContent("Playlist", value: alarm.playlistName ?? "Scegli")
                    }
                    if let pid = alarm.playlistID {
                        if state.loadingPlaylists.contains(pid) {
                            HStack { ProgressView(); Text("Carico le canzoni…").foregroundStyle(.secondary) }
                        } else if let n = state.tracks[pid]?.count {
                            Text("\(n) canzoni: ogni mattina ne esce una a caso, senza ripetizioni finché non sono uscite tutte.")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                    if let t = alarm.nextTrack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Prossima canzone").font(.caption).foregroundStyle(.secondary)
                            Text(t.name).font(.headline)
                            Text(t.artist).font(.subheadline).foregroundStyle(.secondary)
                        }
                        Button("Estrai un'altra canzone") {
                            state.redraw(&alarm)
                        }
                    }
                } header: {
                    Text("Musica")
                }

                if !isNew {
                    Section {
                        Button("Prova adesso su Spotify") {
                            state.upsert(alarm)
                            state.play(alarmID: alarm.id, fromAlarm: false)
                        }
                        .disabled(alarm.nextTrack == nil)
                        Button("Elimina sveglia", role: .destructive) {
                            state.delete(alarm.id)
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle(isNew ? "Nuova sveglia" : "Modifica")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annulla") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salva") {
                        alarm.enabled = true
                        state.upsert(alarm)
                        Task {
                            if !state.alarmsAuthorized {
                                state.alarmsAuthorized = await AlarmScheduler.requestAuthorization()
                                await AlarmScheduler.reconcile(state)
                            }
                        }
                        dismiss()
                    }
                }
            }
            .onChange(of: alarm.playlistID) { _, pid in
                alarm.nextTrack = nil
                alarm.bag = ShuffleBag()
                guard let pid else { return }
                Task {
                    if state.tracks[pid] == nil { await state.refreshTracks(pid) }
                    state.redraw(&alarm)
                }
            }
        }
    }
}
