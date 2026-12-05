import Domain
import Testing

struct DefaultSearchSongsUseCaseTests {
    @Test("passes the trimmed query to the repository and returns its songs")
    func passesTrimmedQueryAndReturnsSongs() async throws {
        let songs = [Song.fixture(id: 1), Song.fixture(id: 2)]
        let repository = SongRepositoryMock(result: .success(songs))
        let useCase = DefaultSearchSongsUseCase(repository: repository)

        let result = try await useCase.execute(query: "  \nmuse resistance \n ")

        #expect(result == songs)
        #expect(await repository.receivedQueries == ["muse resistance"])
    }

    @Test("returns no songs without calling the repository for a blank query", arguments: ["", "   ", "\n", " \n\t "])
    func blankQueryReturnsEmptyWithoutCallingRepository(query: String) async throws {
        let repository = SongRepositoryMock(result: .success([.fixture()]))
        let useCase = DefaultSearchSongsUseCase(repository: repository)

        let result = try await useCase.execute(query: query)

        #expect(result.isEmpty)
        #expect(await repository.receivedQueries.isEmpty)
    }

    @Test("propagates the repository search error unchanged")
    func propagatesSearchError() async {
        let repository = SongRepositoryMock(result: .failure(SearchError.noConnection))
        let useCase = DefaultSearchSongsUseCase(repository: repository)

        await #expect(throws: SearchError.noConnection) {
            try await useCase.execute(query: "muse")
        }
    }

    @Test("propagates the repository CancellationError unchanged")
    func propagatesCancellationError() async {
        let repository = SongRepositoryMock(result: .failure(CancellationError()))
        let useCase = DefaultSearchSongsUseCase(repository: repository)

        await #expect(throws: CancellationError.self) {
            try await useCase.execute(query: "muse")
        }
    }
}
