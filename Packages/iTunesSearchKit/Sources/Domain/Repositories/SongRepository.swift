// Throws `SearchError`, or `CancellationError` when the calling task is cancelled.
public protocol SongRepository: Sendable {
    func searchSongs(matching query: String) async throws -> [Song]
}
