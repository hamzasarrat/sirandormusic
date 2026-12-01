import XCTest
@testable import WakeCore

/// Generatore deterministico per i test.
struct SeededRNG: RandomNumberGenerator {
    var state: UInt64
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

final class ShuffleBagTests: XCTestCase {
    func testEverySongOncePerRound() {
        var bag = ShuffleBag()
        var rng = SeededRNG(state: 1)
        let all = (1...10).map { "spotify:track:\($0)" }
        var seen: [String] = []
        for _ in 0..<10 { seen.append(bag.next(from: all, using: &rng)!) }
        XCTAssertEqual(Set(seen), Set(all))
    }

    func testNoImmediateRepeatAcrossRounds() {
        let all = ["a", "b", "c"]
        for seed in 0..<50 {
            var bag = ShuffleBag()
            var rng = SeededRNG(state: UInt64(seed))
            var previous: String?
            for _ in 0..<30 {
                let pick = bag.next(from: all, using: &rng)!
                XCTAssertNotEqual(pick, previous)
                previous = pick
            }
        }
    }

    func testPlaylistChanges() {
        var bag = ShuffleBag(played: ["a", "b", "gone"], last: "b")
        var rng = SeededRNG(state: 3)
        let pick = bag.next(from: ["a", "b", "new"], using: &rng)
        XCTAssertEqual(pick, "new")
        XCTAssertFalse(bag.played.contains("gone"))
    }

    func testSingleSongAndEmpty() {
        var bag = ShuffleBag()
        XCTAssertEqual(bag.next(from: ["x"]), "x")
        XCTAssertEqual(bag.next(from: ["x"]), "x")
        XCTAssertNil(bag.next(from: []))
    }
}

final class ScheduleTests: XCTestCase {
    var cal: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Rome")!
        return c
    }()

    func date(_ y: Int, _ mo: Int, _ d: Int, _ h: Int, _ mi: Int) -> Date {
        cal.date(from: DateComponents(year: y, month: mo, day: d, hour: h, minute: mi))!
    }

    func testWeekdaysSkipWeekend() {
        // venerdì 4 dicembre 2026 alle 8:00, sveglia feriale alle 7:00 -> lunedì 7
        let fire = Schedule.nextFire(hour: 7, minute: 0, weekdays: [2, 3, 4, 5, 6], after: date(2026, 12, 4, 8, 0), calendar: cal)
        XCTAssertEqual(fire, date(2026, 12, 7, 7, 0))
    }

    func testSameDayLater() {
        let fire = Schedule.nextFire(hour: 7, minute: 30, weekdays: [], after: date(2026, 12, 1, 6, 0), calendar: cal)
        XCTAssertEqual(fire, date(2026, 12, 1, 7, 30))
    }

    func testOneShotTomorrow() {
        let fire = Schedule.nextFire(hour: 7, minute: 30, weekdays: [], after: date(2026, 12, 1, 7, 30), calendar: cal)
        XCTAssertEqual(fire, date(2026, 12, 2, 7, 30))
    }

    func testCountdown() {
        let now = date(2026, 12, 1, 22, 0)
        XCTAssertEqual(Schedule.countdownText(from: now, to: date(2026, 12, 2, 7, 5)), "tra 9 h 5 min")
        XCTAssertEqual(Schedule.countdownText(from: now, to: date(2026, 12, 1, 22, 12)), "tra 12 min")
    }

    func testDaysText() {
        XCTAssertEqual(AlarmItem(weekdays: [2, 3, 4, 5, 6]).daysText, "Giorni feriali")
        XCTAssertEqual(AlarmItem(weekdays: [1, 2]).daysText, "Lun Dom")
        XCTAssertEqual(AlarmItem(weekdays: []).daysText, "Una volta")
    }
}

final class SpotifyParsingTests: XCTestCase {
    func testPlaylistItemsNewAndOldFormat() throws {
        let json = """
        {"items":[
          {"item":{"type":"track","uri":"spotify:track:1","name":"Uno","artists":[{"name":"A"},{"name":"B"}],
                   "album":{"images":[{"url":"big","width":640},{"url":"mid","width":300},{"url":"small","width":64}]}}},
          {"track":{"type":"track","uri":"spotify:track:2","name":"Due","artists":[{"name":"C"}]}},
          {"is_local":true,"item":{"uri":"spotify:local:x","name":"Locale"}},
          {"item":{"type":"episode","uri":"spotify:episode:9","name":"Podcast"}},
          {"item":null}
        ],"next":"https://api.spotify.com/v1/playlists/x/items?offset=50"}
        """.data(using: .utf8)!
        let page = try SpotifyParsing.playlistItems(json)
        XCTAssertEqual(page.items.map(\.uri), ["spotify:track:1", "spotify:track:2"])
        XCTAssertEqual(page.items[0].artist, "A, B")
        XCTAssertEqual(page.items[0].imageURL, "mid")
        XCTAssertNotNil(page.next)
    }

    func testPlaylists() throws {
        let json = """
        {"items":[{"id":"p1","name":"Mattina","items":{"total":12}},{"id":"p2","name":"Vecchia","tracks":{"total":3}}],"next":null}
        """.data(using: .utf8)!
        let page = try SpotifyParsing.playlists(json)
        XCTAssertEqual(page.items.map(\.total), [12, 3])
        XCTAssertNil(page.next)
    }

    func testApiError() {
        let json = #"{"error":{"status":403,"message":"Forbidden"}}"#.data(using: .utf8)!
        XCTAssertThrowsError(try SpotifyParsing.playlistItems(json)) { err in
            XCTAssertEqual(err as? SpotifyParsing.ParseError, .api(status: 403, message: "Forbidden"))
        }
    }

    func testPlaylistLink() {
        let id = "37i9dQZF1DXcBWIGoYBM5M"
        XCTAssertEqual(SpotifyParsing.playlistID(fromLink: "https://open.spotify.com/playlist/\(id)?si=abc"), id)
        XCTAssertEqual(SpotifyParsing.playlistID(fromLink: "https://open.spotify.com/intl-it/playlist/\(id)"), id)
        XCTAssertEqual(SpotifyParsing.playlistID(fromLink: "spotify:playlist:\(id)"), id)
        XCTAssertEqual(SpotifyParsing.playlistID(fromLink: " \(id) "), id)
        XCTAssertNil(SpotifyParsing.playlistID(fromLink: "https://open.spotify.com/track/\(id)"))
        XCTAssertNil(SpotifyParsing.playlistID(fromLink: "ciao"))
    }
}

final class VersionTests: XCTestCase {
    func testCompare() {
        XCTAssertTrue(Version.isNewer(tag: "v1.0.12", than: "11"))
        XCTAssertFalse(Version.isNewer(tag: "v1.0.12", than: "12"))
        XCTAssertFalse(Version.isNewer(tag: "boh", than: "1"))
        XCTAssertEqual(Version.build(fromTag: "v1.0.7"), 7)
    }
}
