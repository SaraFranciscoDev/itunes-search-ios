import Foundation

public struct DefaultSearchSongsUseCase: SearchSongsUseCase {
    // MARK: - Properties

    private let repository: any SongRepository


    // MARK: - Init

    public init(repository: any SongRepository) {
        self.repository = repository
    }


    // MARK: - Public Methods

    public func execute(query: String) async throws -> [Song] {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else { return [] }

        return try await repository.searchSongs(matching: trimmedQuery)
    }
}
