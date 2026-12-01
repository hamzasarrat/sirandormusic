import SwiftUI
import UIKit
import WakeCore

/// Schermo da comodino: orologio scuro, schermo sempre acceso. All'ora della sveglia fa partire Spotify da solo.
struct NightView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var now = Date()
    @State private var savedBrightness: CGFloat = 0.5
    @State private var triggeredFire: Date?
    private let tick = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 16) {
                Spacer()
                if let track = state.goodMorning {
                    Text("Buongiorno ☀️")
                        .font(.system(size: 40, weight: .semibold, design: .rounded))
                        .foregroundStyle(.orange)
                    Text(track.name).font(.title2).foregroundStyle(.white)
                    Text(track.artist).foregroundStyle(.gray)
                } else {
                    Text(now, format: .dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits))
                        .font(.system(size: 96, weight: .thin, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(Color(red: 1, green: 0.55, blue: 0.3).opacity(0.75))
                    if let next = state.upcoming(after: now) {
                        let alarm = next.0
                        let fire = next.1
                        Text("Sveglia alle \(alarm.timeText), \(Schedule.countdownText(from: now, to: fire))")
                            .foregroundStyle(.gray)
                        if let t = alarm.nextTrack {
                            Label("\(t.name) · \(t.artist)", systemImage: "music.note")
                                .font(.footnote)
                                .foregroundStyle(.green.opacity(0.6))
                                .lineLimit(1)
                                .padding(.horizontal)
                        }
                    } else {
                        Text("Nessuna sveglia attiva").foregroundStyle(.gray)
                    }
                }
                Spacer()
                Text("Tieni il telefono in carica e l'app aperta. Tocca per uscire.")
                    .font(.caption)
                    .foregroundStyle(.gray.opacity(0.5))
                    .padding(.bottom)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { dismiss() }
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .onAppear {
            state.goodMorning = nil
            UIApplication.shared.isIdleTimerDisabled = true
            savedBrightness = UIScreen.main.brightness
            UIScreen.main.brightness = 0.05
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            UIScreen.main.brightness = savedBrightness
            state.goodMorning = nil
        }
        .onReceive(tick) { date in
            now = date
            guard let next = state.upcoming(after: date), triggeredFire != next.1 else { return }
            let alarm = next.0
            let fire = next.1
            if fire.timeIntervalSince(date) <= 1.5 {
                triggeredFire = fire
                UIScreen.main.brightness = max(savedBrightness, 0.6)
                Task { await state.nightTrigger(alarm, fire: fire) }
            }
        }
    }
}
