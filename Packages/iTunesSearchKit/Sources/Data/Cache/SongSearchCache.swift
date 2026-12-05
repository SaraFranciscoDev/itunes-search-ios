import Domain
import Foundation

actor SongSearchCache {
    // MARK: - Properties

    // Search results stay valid for 3 minutes, inside the 2 to 5 minutes the app is allowed to cache them.
    static let defaultTimeToLive: TimeInterval = 3 * 60

    private let timeToLive: TimeInterval
    private let now: @Sendable () -> Date
    private var entries: [String: Entry] = [:]


    // MARK: - Init

    init(timeToLive: TimeInterval = defaultTimeToLive, now: @escaping @Sendable () -> Date) {
        self.timeToLive = timeToLive
        self.now = now
    }


    // MARK: - Public Methods

    func songs(for query: String) -> [Song]? {
        let key = Self.key(for: query)
        guard let entry = entries[key] else { return nil }

        // An entry is valid for less than timeToLive: at exactly timeToLive it has already expired.
        guard now().timeIntervalSince(entry.storedAt) < timeToLive else {
            entries[key] = nil
            return nil
        }
        return entry.songs
    }

    func store(_ songs: [Song], for query: String) {
        entries[Self.key(for: query)] = Entry(songs: songs, storedAt: now())
    }


    // MARK: - Private Methods

    // "Radiohead" and " radiohead " are the same search for the API, so they share an entry.
    private static func key(for query: String) -> String {
        query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}

private struct Entry: Sendable {
    let songs: [Song]
    let storedAt: Date
}
