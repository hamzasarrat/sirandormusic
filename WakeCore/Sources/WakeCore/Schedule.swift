import Foundation

public enum Schedule {
    /// Prossima volta (strettamente dopo `after`) in cui suona una sveglia alle hour:minute nei giorni indicati.
    /// `weekdays` vuoto = il primo hour:minute utile, oggi o domani.
    public static func nextFire(hour: Int, minute: Int, weekdays: Set<Int>, after: Date,
                                calendar: Calendar = .current) -> Date? {
        let start = calendar.startOfDay(for: after)
        for offset in 0...7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: start),
                  let fire = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) else { continue }
            guard fire > after else { continue }
            if weekdays.isEmpty || weekdays.contains(calendar.component(.weekday, from: fire)) {
                return fire
            }
        }
        return nil
    }

    public static func nextFire(of alarm: AlarmItem, after: Date, calendar: Calendar = .current) -> Date? {
        nextFire(hour: alarm.hour, minute: alarm.minute, weekdays: alarm.weekdays, after: after, calendar: calendar)
    }

    /// "tra 7 h 5 min", "tra 12 min", "tra meno di un minuto".
    public static func countdownText(from now: Date, to fire: Date) -> String {
        let minutes = Int((fire.timeIntervalSince(now) / 60).rounded(.up))
        if minutes <= 1 { return "tra meno di un minuto" }
        let h = minutes / 60, m = minutes % 60
        if h == 0 { return "tra \(m) min" }
        if m == 0 { return "tra \(h) h" }
        return "tra \(h) h \(m) min"
    }
}
