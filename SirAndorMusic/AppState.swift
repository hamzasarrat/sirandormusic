import Foundation
import SwiftUI
import WakeCore

/// Stato dell'app, salvato in un file JSON sul telefono. Nessun account: solo il login Spotify.
@MainActor
final class AppState: ObservableObject {
    static let shared = AppState()

    @Published var alarms: [AlarmItem] = []
    @Published var clientID: String = ""
    @Published var tracks: [String: [Track]] = [:]
    @Published var tracksUpdated: [String: Date] = [:]
    @Published var message: String?
    @Published var updateTag: String?
    @Published var alarmsAuthorized = false
    @Published var loadingPlaylists: Set<String> = []
    /// Modalità notte: sveglie già fatte partire da Spotify (id -> orario), per non rimetterle in AlarmKit prima dell'ora.
    @Published var handled: [UUID: Date] = [:]
    @Published var goodMorning: Track?

    var backupAlarmID: UUID?
    var scheduledSignatures: [UUID: String] = [:]
    var oneShotFire: [UUID: Date] = [:]
    private var lastUpdateCheck: Date?

    private struct Saved: Codable {
        var alarms: [AlarmItem]
        var clientID: String
        var tracks: [String: [Track]]
        var tracksUpdated: [String: Date]
        var backupAlarmID: UUID?
        var scheduledSignatures: [UUID: String]?
        var oneShotFire: [UUID: Date]?
    }

    private var fileURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("sirandormusic.json")
    }

    init() {
        if let data = try? Data(contentsOf: fileURL), let s = try? JSONDecoder().decode(Saved.self, from: data) {
            alarms = s.alarms
            clientID = s.clientID
            tracks = s.tracks
            tracksUpdated = s.tracksUpdated
            backupAlarmID = s.backupAlarmID
            scheduledSignatures = s.scheduledSignatures ?? [:]
            oneShotFire = s.oneShotFire ?? [:]
        }
    }

    func save() {
        let s = Saved(alarms: alarms, clientID: clientID, tracks: tracks, tracksUpdated: tracksUpdated,
                      backupAlarmID: backupAlarmID, scheduledSignatures: scheduledSignatures, oneShotFire: oneShotFire)
        if let data = try? JSONEncoder().encode(s) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }

    var spotifyReady: Bool { !clientID.isEmpty && SpotifyAuth.shared.isLoggedIn }

    // MARK: - Ciclo di vita

    func didBecomeActive() {
        alarmsAuthorized = AlarmScheduler.isAuthorized
        disableExpiredOneShots()
        handlePendingPlay()
        Task {
            await AlarmScheduler.reconcile(self)
            await refreshStalePlaylists()
            await checkForUpdate()
        }
    }

    /// Chiamata dal pulsante "Spotify" della sveglia (vedi PlaySpotifyIntent).
    func handlePendingPlay() {
        guard let raw = PendingWake.take(), let id = UUID(uuidString: raw) else { return }
        play(alarmID: id, fromAlarm: true)
    }

    private func disableExpiredOneShots() {
        let now = Date()
        for i in alarms.indices where alarms[i].enabled && alarms[i].weekdays.isEmpty {
            if let fire = oneShotFire[alarms[i].id], fire < now.addingTimeInterval(-60) {
                alarms[i].enabled = false
                oneShotFire[alarms[i].id] = nil
            }
        }
        save()
    }

    // MARK: - Sveglie

    func upsert(_ alarm: AlarmItem) {
        var a = alarm
        if a.nextTrack == nil || !(tracks[a.playlistID ?? ""] ?? []).contains(where: { $0.uri == a.nextTrack?.uri }) {
            redraw(&a)
        }
        if let i = alarms.firstIndex(where: { $0.id == a.id }) {
            alarms[i] = a
        } else {
            alarms.append(a)
        }
        alarms.sort { ($0.hour, $0.minute) < ($1.hour, $1.minute) }
        save()
        Task { await AlarmScheduler.reconcile(self) }
    }

    func delete(_ id: UUID) {
        alarms.removeAll { $0.id == id }
        save()
        Task { await AlarmScheduler.reconcile(self) }
    }

    func setEnabled(_ id: UUID, _ on: Bool) {
        guard let i = alarms.firstIndex(where: { $0.id == id }) else { return }
        alarms[i].enabled = on
        save()
        Task { await AlarmScheduler.reconcile(self) }
    }

    /// Estrae una canzone a caso dalla playlist della sveglia, senza ripetizioni finché non sono uscite tutte.
    func redraw(_ alarm: inout AlarmItem) {
        guard let pid = alarm.playlistID, let list = tracks[pid], !list.isEmpty,
              let uri = alarm.bag.next(from: list.map(\.uri)) else {
            alarm.nextTrack = nil
            return
        }
        alarm.nextTrack = list.first { $0.uri == uri }
    }

    func reroll(_ id: UUID) {
        guard let i = alarms.firstIndex(where: { $0.id == id }) else { return }
        var a = alarms[i]
        redraw(&a)
        alarms[i] = a
        save()
        Task { await AlarmScheduler.reconcile(self) }
    }

    /// Fa partire su Spotify la canzone estratta. Se viene dalla sveglia, ne estrae subito una nuova per la prossima volta.
    func play(alarmID: UUID, fromAlarm: Bool) {
        guard let i = alarms.firstIndex(where: { $0.id == alarmID }) else { return }
        var a = alarms[i]
        if a.nextTrack == nil { redraw(&a) }
        guard let track = a.nextTrack else {
            message = "La playlist di questa sveglia è vuota o non è ancora stata caricata."
            return
        }
        guard !clientID.isEmpty else {
            message = "Prima configura Spotify (ingranaggio in alto)."
            return
        }
        SpotifyPlayer.shared.play(uri: track.uri, clientID: clientID)
        if fromAlarm {
            goodMorning = track
            redraw(&a)
            if a.weekdays.isEmpty { a.enabled = false }
        }
        alarms[i] = a
        save()
        if fromAlarm { Task { await AlarmScheduler.reconcile(self) } }
    }

    // MARK: - Modalità notte

    /// Prossima sveglia attiva e quando suona.
    func upcoming(after now: Date = Date()) -> (AlarmItem, Date)? {
        alarms.filter(\.enabled)
            .compactMap { a in Schedule.nextFire(of: a, after: now.addingTimeInterval(-5)).map { (a, $0) } }
            .filter { pair in handled[pair.0.id] != pair.1 }
            .min { $0.1 < $1.1 }
    }

    /// Con l'app aperta sul comodino: all'ora giusta parte Spotify da solo.
    /// La sveglia di sistema viene spostata 2 minuti dopo come riserva e tolta appena Spotify conferma.
    func nightTrigger(_ alarm: AlarmItem, fire: Date) async {
        handled[alarm.id] = fire
        await AlarmScheduler.cancel(alarm.id, state: self)
        await AlarmScheduler.scheduleBackup(at: fire.addingTimeInterval(120), for: alarm, state: self)
        play(alarmID: alarm.id, fromAlarm: true)
    }

    func spotifyPlaybackConfirmed() {
        Task { await AlarmScheduler.cancelBackup(self) }
    }

    // MARK: - Playlist

    func refreshTracks(_ playlistID: String) async {
        guard spotifyReady, !loadingPlaylists.contains(playlistID) else { return }
        loadingPlaylists.insert(playlistID)
        defer { loadingPlaylists.remove(playlistID) }
        do {
            let token = try await SpotifyAuth.shared.validToken(clientID: clientID)
            let list = try await SpotifyAPI.playlistTracks(id: playlistID, token: token)
            tracks[playlistID] = list
            tracksUpdated[playlistID] = Date()
            var changed = false
            for i in alarms.indices where alarms[i].playlistID == playlistID {
                if alarms[i].nextTrack == nil || !list.contains(where: { $0.uri == alarms[i].nextTrack?.uri }) {
                    var a = alarms[i]
                    redraw(&a)
                    alarms[i] = a
                    changed = true
                }
            }
            save()
            if changed { await AlarmScheduler.reconcile(self) }
            if list.isEmpty { message = "La playlist non contiene canzoni utilizzabili." }
        } catch {
            message = "Non riesco a leggere la playlist: \(error.localizedDescription)"
        }
    }

    func refreshStalePlaylists() async {
        guard spotifyReady else { return }
        let ids = Set(alarms.compactMap(\.playlistID))
        for id in ids where (tracksUpdated[id] ?? .distantPast) < Date().addingTimeInterval(-6 * 3600) {
            await refreshTracks(id)
        }
    }

    // MARK: - Aggiornamenti

    func checkForUpdate(force: Bool = false) async {
        if !force, let last = lastUpdateCheck, last > Date().addingTimeInterval(-3600) { return }
        lastUpdateCheck = Date()
        updateTag = await Updater.newerRelease()
    }
}

/// Richiesta di riproduzione lasciata dal pulsante della sveglia, letta quando l'app si apre.
enum PendingWake {
    private static let key = "pendingWakeAlarmID"
    private static let timeKey = "pendingWakeTime"

    static func set(_ id: String) {
        UserDefaults.standard.set(id, forKey: key)
        UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: timeKey)
    }

    static func take() -> String? {
        guard let id = UserDefaults.standard.string(forKey: key) else { return nil }
        let t = UserDefaults.standard.double(forKey: timeKey)
        UserDefaults.standard.removeObject(forKey: key)
        // richieste più vecchie di 10 minuti non valgono più
        return Date().timeIntervalSince1970 - t < 600 ? id : nil
    }
}
