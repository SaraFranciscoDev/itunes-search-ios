import Domain

@MainActor
final class SuspendedSearchSongsUseCaseMock: SearchSongsUseCase {
    // MARK: - Properties

    private var pendingCalls: [String: CheckedContinuation<[Song], any Error>] = [:]
    private var callWaiters: [String: CheckedContinuation<Void, Never>] = [:]


    // MARK: - Public Methods

    func execute(query: String) async throws -> [Song] {
        try await withCheckedThrowingContinuation { continuation in
            pendingCalls[query] = continuation
            callWaiters.removeValue(forKey: query)?.resume()
        }
    }

    func waitForCall(_ query: String) async {
        guard pendingCalls[query] == nil else { return }
        await withCheckedContinuation { continuation in
            callWaiters[query] = continuation
        }
    }

    func respond(to query: String, with result: Result<[Song], any Error>) {
        pendingCalls.removeValue(forKey: query)?.resume(with: result)
    }
}
