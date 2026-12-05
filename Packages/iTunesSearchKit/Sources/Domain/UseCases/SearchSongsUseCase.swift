// A blank query returns no songs without searching.
// Throws `SearchError`, or `CancellationError` when the calling task is cancelled.
public protocol SearchSongsUseCase: Sendable {
    func execute(query: String) async throws -> [Song]
}
