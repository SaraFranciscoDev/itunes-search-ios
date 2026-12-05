import Domain
import Foundation

// Puts the in-memory cache in front of the remote repository.
public struct DefaultSongRepository: SongRepository {
    // MARK: - Properties

    private let remote: any SongRepository
    private let cache: SongSearchCache


    // MARK: - Init

    public init(now: @escaping @Sendable () -> Date) {
        self.init(remote: RemoteSongRepository(client: URLSessionHTTPClient()), cache: SongSearchCache(now: now))
    }

    init(remote: any SongRepository, cache: SongSearchCache) {
        self.remote = remote
        self.cache = cache
    }


    // MARK: - Public Methods

    public func searchSongs(matching query: String) async throws -> [Song] {
        if let cachedSongs = await cache.songs(for: query) {
            // A cancelled search ends with CancellationError, even when the answer is already cached.
            try Task.checkCancellation()
            return cachedSongs
        }

        let songs = try await remote.searchSongs(matching: query)
        // A search that was cancelled while the response was on its way must not fill the cache.
        try Task.checkCancellation()
        await cache.store(songs, for: query)
        return songs
    }
}
