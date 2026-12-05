import Foundation
@testable import Data

actor HTTPClientMock: HTTPClient {
    private(set) var receivedRequests: [URLRequest] = []
    private let result: Result<(Data, URLResponse), any Error>

    init(result: Result<(Data, URLResponse), any Error>) {
        self.result = result
    }

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        receivedRequests.append(request)
        return try result.get()
    }
}
