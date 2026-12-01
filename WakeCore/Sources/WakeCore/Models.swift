import Foundation

/// Una canzone di una playlist Spotify.
public struct Track: Codable, Hashable, Identifiable, Sendable {
    public var uri: String
    public var name: String
    public var artist: String
    public var imageURL: String?
    public var id: String { uri }

    public init(uri: String, name: String, artist: String, imageURL: String? = nil) {
        self.uri = uri
        self.name = name
        self.artist = artist
        self.imageURL = imageURL
    }
}

/// Una playlist dell'utente.
public struct PlaylistInfo: Codable, Hashable, Identifiable, Sendable {
    public var id: String
    public var name: String
    public var imageURL: String?
    public var total: Int

    public init(id: String, name: String, imageURL: String? = nil, total: Int = 0) {
        self.id = id
        self.name = name
        self.imageURL = imageURL
        self.total = total
    }
}

/// Una sveglia. `weekdays` usa la numerazione di Calendar (1 = domenica ... 7 = sabato); vuoto = una volta sola.
public struct AlarmItem: Codable, Hashable, Identifiable, Sendable {
    public var id: UUID
    public var hour: Int
    public var minute: Int
    public var weekdays: Set<Int>
    public var enabled: Bool
    public var label: String
    public var playlistID: String?
    public var playlistName: String?
    /// La canzone già estratta per la prossima volta (si vede nella sveglia e nell'app).
    public var nextTrack: Track?
    /// Canzoni già uscite dall'ultimo giro completo della playlist (per non ripeterle).
    public var bag: ShuffleBag

    public init(id: UUID = UUID(), hour: Int = 7, minute: Int = 0, weekdays: Set<Int> = [2, 3, 4, 5, 6],
                enabled: Bool = true, label: String = "", playlistID: String? = nil, playlistName: String? = nil,
                nextTrack: Track? = nil, bag: ShuffleBag = ShuffleBag()) {
        self.id = id
        self.hour = hour
        self.minute = minute
        self.weekdays = weekdays
        self.enabled = enabled
        self.label = label
        self.playlistID = playlistID
        self.playlistName = playlistName
        self.nextTrack = nextTrack
        self.bag = bag
    }

    public var timeText: String { String(format: "%02d:%02d", hour, minute) }

    /// "Lun Mar Mer Gio Ven", "Tutti i giorni", "Una volta".
    public var daysText: String {
        if weekdays.isEmpty { return "Una volta" }
        if weekdays.count == 7 { return "Tutti i giorni" }
        if weekdays == [2, 3, 4, 5, 6] { return "Giorni feriali" }
        if weekdays == [1, 7] { return "Weekend" }
        let order = [2, 3, 4, 5, 6, 7, 1]
        return order.filter { weekdays.contains($0) }.map { Weekdays.short[$0 - 1] }.joined(separator: " ")
    }
}

public enum Weekdays {
    /// Indice 0 = domenica, come Calendar.weekday - 1.
    public static let short = ["Dom", "Lun", "Mar", "Mer", "Gio", "Ven", "Sab"]
    /// Ordine di visualizzazione all'italiana (lunedì primo), in numerazione Calendar.
    public static let displayOrder = [2, 3, 4, 5, 6, 7, 1]
}
