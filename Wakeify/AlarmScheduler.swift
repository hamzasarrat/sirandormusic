import AlarmKit
import Foundation
import SwiftUI
import WakeCore

struct WakeMetadata: AlarmMetadata {
    var alarmID: String
}

/// Le sveglie vere vivono in AlarmKit (iOS 26): suonano anche col silenzioso, in Full immersione e a telefono bloccato.
/// Il pulsante "Spotify" ferma la sveglia e apre l'app, che fa partire la canzone estratta.
@MainActor
enum AlarmScheduler {
    static var manager: AlarmManager { AlarmManager.shared }

    static var isAuthorized: Bool { manager.authorizationState == .authorized }

    static func requestAuthorization() async -> Bool {
        switch manager.authorizationState {
        case .authorized: return true
        case .denied: return false
        default: break
        }
        return (try? await manager.requestAuthorization()) == .authorized
    }

    private static func weekday(_ n: Int) -> Locale.Weekday {
        switch n {
        case 1: return .sunday
        case 2: return .monday
        case 3: return .tuesday
        case 4: return .wednesday
        case 5: return .thursday
        case 6: return .friday
        default: return .saturday
        }
    }

    private static func title(for alarm: AlarmItem) -> String {
        if let t = alarm.nextTrack { return "🎵 \(t.name) · \(t.artist)" }
        return alarm.label.isEmpty ? "Sveglia" : alarm.label
    }

    private static func signature(_ alarm: AlarmItem) -> String {
        "\(alarm.hour):\(alarm.minute)|\(alarm.weekdays.sorted())|\(title(for: alarm))"
    }

    private static func attributes(title: String, alarmID: UUID) -> AlarmAttributes<WakeMetadata> {
        let alert = AlarmPresentation.Alert(
            title: LocalizedStringResource(stringLiteral: title),
            stopButton: AlarmButton(text: "Stop", textColor: .white, systemImageName: "stop.fill"),
            secondaryButton: AlarmButton(text: "Spotify", textColor: .green, systemImageName: "play.fill"),
            secondaryButtonBehavior: .custom)
        return AlarmAttributes(presentation: AlarmPresentation(alert: alert),
                               metadata: WakeMetadata(alarmID: alarmID.uuidString),
                               tintColor: .orange)
    }

    private static func schedule(_ alarm: AlarmItem) async throws {
        let time = Alarm.Schedule.Relative.Time(hour: alarm.hour, minute: alarm.minute)
        let repeats: Alarm.Schedule.Relative.Recurrence = alarm.weekdays.isEmpty
            ? .never
            : .weekly(Weekdays.displayOrder.filter { alarm.weekdays.contains($0) }.map(weekday))
        let config = AlarmManager.AlarmConfiguration<WakeMetadata>(
            schedule: .relative(.init(time: time, repeats: repeats)),
            attributes: attributes(title: title(for: alarm), alarmID: alarm.id),
            secondaryIntent: PlaySpotifyIntent(alarmID: alarm.id.uuidString),
            sound: .default)
        _ = try await manager.schedule(id: alarm.id, configuration: config)
    }

    /// Allinea AlarmKit alle sveglie dell'app: toglie quelle sparite, (ri)mette quelle cambiate.
    static func reconcile(_ state: AppState) async {
        guard isAuthorized else { return }
        let existing = (try? manager.alarms) ?? []
        let byID = Dictionary(existing.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        let now = Date()

        var wanted = Set(state.alarms.filter(\.enabled).map(\.id))
        if let b = state.backupAlarmID { wanted.insert(b) }
        for alarm in existing where !wanted.contains(alarm.id) {
            try? manager.cancel(id: alarm.id)
            state.scheduledSignatures[alarm.id] = nil
        }

        for alarm in state.alarms where alarm.enabled {
            // modalità notte: già partita da Spotify, si rimette solo dopo l'orario (altrimenti suonerebbe oggi)
            if let fire = state.handled[alarm.id], fire.addingTimeInterval(3) > now {
                let wait = fire.addingTimeInterval(4).timeIntervalSince(now)
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: UInt64(max(wait, 1) * 1_000_000_000))
                    await reconcile(state)
                }
                continue
            }
            if let current = byID[alarm.id] {
                if current.state == .alerting { continue }
                if state.scheduledSignatures[alarm.id] == signature(alarm) { continue }
                try? manager.cancel(id: alarm.id)
            }
            do {
                try await schedule(alarm)
                state.scheduledSignatures[alarm.id] = signature(alarm)
                if alarm.weekdays.isEmpty {
                    state.oneShotFire[alarm.id] = Schedule.nextFire(of: alarm, after: now)
                }
            } catch {
                state.message = "Non sono riuscito a impostare la sveglia delle \(alarm.timeText): \(error.localizedDescription)"
            }
        }
        state.save()
    }

    static func cancel(_ id: UUID, state: AppState) async {
        try? manager.cancel(id: id)
        state.scheduledSignatures[id] = nil
        state.save()
    }

    static func scheduleBackup(at date: Date, for alarm: AlarmItem, state: AppState) async {
        await cancelBackup(state)
        let id = UUID()
        let config = AlarmManager.AlarmConfiguration<WakeMetadata>(
            schedule: .fixed(date),
            attributes: attributes(title: title(for: alarm), alarmID: alarm.id),
            secondaryIntent: PlaySpotifyIntent(alarmID: alarm.id.uuidString),
            sound: .default)
        do {
            _ = try await manager.schedule(id: id, configuration: config)
            state.backupAlarmID = id
            state.save()
        } catch {
            state.message = "Sveglia di riserva non impostata: \(error.localizedDescription)"
        }
    }

    static func cancelBackup(_ state: AppState) async {
        guard let id = state.backupAlarmID else { return }
        try? manager.cancel(id: id)
        state.backupAlarmID = nil
        state.save()
    }
}
