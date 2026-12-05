import Domain

actor SongRepositoryMock: SongRepository {
    private(set) var receivedQueries: [String] = []
    private let result: Result<[Song], any Error>

    init(result: Result<[Song], any Error> = .success([])) {
        self.result = result
    }

    func searchSongs(matching query: String) async throws -> [Song] {
        try Task.checkCancellation()
        receivedQueries.append(query)
        return try result.get()
    }
}
