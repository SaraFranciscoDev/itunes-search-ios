import Domain
import Foundation

struct RemoteSongRepository: SongRepository {
    // MARK: - Properties

    private let client: any HTTPClient
    private let decoder = JSONDecoder()


    // MARK: - Init

    init(client: any HTTPClient) {
        self.client = client
    }


    // MARK: - Public Methods

    func searchSongs(matching query: String) async throws -> [Song] {
        let (data, response) = try await fetch(SongSearchRequest.make(term: query))
        // The task may have been cancelled while the response was on its way.
        try Task.checkCancellation()

        guard let httpResponse = response as? HTTPURLResponse, (200..<300).contains(httpResponse.statusCode) else {
            throw SearchError.serviceUnavailable
        }

        do {
            return SongMapper.songs(from: try decoder.decode(SearchResponseDTO.self, from: data))
        } catch {
            throw SearchError.invalidResponse
        }
    }


    // MARK: - Private Methods

    private func fetch(_ request: URLRequest) async throws -> (Data, URLResponse) {
        do {
            return try await client.data(for: request)
        } catch let error as URLError {
            throw Self.translate(error)
        } catch let error as CancellationError {
            throw error
        } catch {
            throw SearchError.serviceUnavailable
        }
    }

    private static func translate(_ error: URLError) -> any Error {
        switch error.code {
        case .cancelled:
            CancellationError()
        case .notConnectedToInternet, .networkConnectionLost, .timedOut, .cannotFindHost, .cannotConnectToHost,
             .dataNotAllowed, .internationalRoamingOff:
            SearchError.noConnection
        default:
            SearchError.serviceUnavailable
        }
    }
}
