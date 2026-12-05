import Domain

@MainActor
final class SearchSongsUseCaseMock: SearchSongsUseCase {
    // MARK: - Properties

    private(set) var receivedQueries: [String] = []
    private let result: Result<[Song], any Error>


    // MARK: - Init

    init(result: Result<[Song], any Error>) {
        self.result = result
    }


    // MARK: - Public Methods

    func execute(query: String) async throws -> [Song] {
        receivedQueries.append(query)
        return try result.get()
    }
}
