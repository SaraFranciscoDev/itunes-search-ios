import Domain

actor SongRepositoryMock: SongRepository {
    private(set) var receivedQueries: [String] = []
    private var result: Result<[Song], any Error>

    init(result: Result<[Song], any Error> = .success([])) {
        self.result = result
    }

    func setResult(_ result: Result<[Song], any Error>) {
        self.result = result
    }

    func searchSongs(matching query: String) async throws -> [Song] {
        receivedQueries.append(query)
        return try result.get()
    }
}
