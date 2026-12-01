import Foundation

/// Estrazione casuale senza ripetizioni: ogni canzone esce una volta prima che il giro ricominci,
/// e la prima del nuovo giro non è mai l'ultima del giro precedente.
/// Tiene conto dei cambi della playlist: canzoni aggiunte entrano subito, quelle tolte spariscono.
public struct ShuffleBag: Codable, Hashable, Sendable {
    public var played: Set<String>
    public var last: String?

    public init(played: Set<String> = [], last: String? = nil) {
        self.played = played
        self.last = last
    }

    public mutating func next<G: RandomNumberGenerator>(from all: [String], using rng: inout G) -> String? {
        let unique = Array(Set(all)).sorted()
        guard !unique.isEmpty else { return nil }
        played = played.intersection(unique)
        var candidates = unique.filter { !played.contains($0) }
        if candidates.isEmpty {
            played = []
            candidates = unique.count > 1 ? unique.filter { $0 != last } : unique
        }
        let pick = candidates.randomElement(using: &rng)!
        played.insert(pick)
        last = pick
        return pick
    }

    public mutating func next(from all: [String]) -> String? {
        var rng = SystemRandomNumberGenerator()
        return next(from: all, using: &rng)
    }
}
