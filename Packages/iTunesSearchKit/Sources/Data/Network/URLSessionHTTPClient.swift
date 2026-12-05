import Foundation

struct URLSessionHTTPClient: HTTPClient {
    // MARK: - Properties

    private let session: URLSession


    // MARK: - Init

    init(session: URLSession = .shared) {
        self.session = session
    }


    // MARK: - Public Methods

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        try await session.data(for: request)
    }
}
