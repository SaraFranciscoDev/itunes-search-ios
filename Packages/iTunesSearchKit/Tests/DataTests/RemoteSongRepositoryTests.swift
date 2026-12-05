import Domain
import Foundation
import Testing
@testable import Data

private struct UnexpectedError: Error {}

struct RemoteSongRepositoryTests {
    @Test("returns the mapped songs and sends the search request for the query")
    func returnsMappedSongs() async throws {
        let client = HTTPClientMock(
            result: .success((try SearchSongsFixture.data(), HTTPURLResponse.make(statusCode: 200)))
        )
        let repository = RemoteSongRepository(client: client)

        let songs = try await repository.searchSongs(matching: "radiohead")

        let requests = await client.receivedRequests
        let url = try #require(requests.first?.url)
        let components = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))
        #expect(songs.map(\.title) == ["Let Down", "No Surprises"])
        #expect(requests.count == 1)
        #expect(components.queryItems?.first { $0.name == "term" }?.value == "radiohead")
    }

    @Test("throws serviceUnavailable on a non-2xx status", arguments: [404, 500, 503])
    func nonSuccessStatusThrowsServiceUnavailable(statusCode: Int) async throws {
        let client = HTTPClientMock(
            result: .success((try SearchSongsFixture.data(), HTTPURLResponse.make(statusCode: statusCode)))
        )
        let repository = RemoteSongRepository(client: client)

        await #expect(throws: SearchError.serviceUnavailable) {
            try await repository.searchSongs(matching: "radiohead")
        }
    }

    @Test("throws serviceUnavailable when the response is not an HTTP response")
    func nonHTTPResponseThrowsServiceUnavailable() async throws {
        let response = URLResponse(
            url: URL(filePath: "/search"), mimeType: nil, expectedContentLength: 0, textEncodingName: nil
        )
        let client = HTTPClientMock(result: .success((try SearchSongsFixture.data(), response)))
        let repository = RemoteSongRepository(client: client)

        await #expect(throws: SearchError.serviceUnavailable) {
            try await repository.searchSongs(matching: "radiohead")
        }
    }

    @Test("throws invalidResponse when a 200 body can't be decoded")
    func undecodableBodyThrowsInvalidResponse() async {
        let client = HTTPClientMock(result: .success((Data("not json".utf8), HTTPURLResponse.make(statusCode: 200))))
        let repository = RemoteSongRepository(client: client)

        await #expect(throws: SearchError.invalidResponse) {
            try await repository.searchSongs(matching: "radiohead")
        }
    }

    @Test(
        "throws noConnection on connectivity errors",
        arguments: [
            URLError.Code.notConnectedToInternet, .timedOut, .networkConnectionLost, .cannotFindHost,
            .cannotConnectToHost, .dataNotAllowed, .internationalRoamingOff
        ]
    )
    func connectivityErrorThrowsNoConnection(code: URLError.Code) async {
        let client = HTTPClientMock(result: .failure(URLError(code)))
        let repository = RemoteSongRepository(client: client)

        await #expect(throws: SearchError.noConnection) {
            try await repository.searchSongs(matching: "radiohead")
        }
    }

    @Test("throws serviceUnavailable on any other URLError")
    func otherURLErrorThrowsServiceUnavailable() async {
        let client = HTTPClientMock(result: .failure(URLError(.badServerResponse)))
        let repository = RemoteSongRepository(client: client)

        await #expect(throws: SearchError.serviceUnavailable) {
            try await repository.searchSongs(matching: "radiohead")
        }
    }

    @Test("throws serviceUnavailable on an error that is not a URLError")
    func unexpectedErrorThrowsServiceUnavailable() async {
        let client = HTTPClientMock(result: .failure(UnexpectedError()))
        let repository = RemoteSongRepository(client: client)

        await #expect(throws: SearchError.serviceUnavailable) {
            try await repository.searchSongs(matching: "radiohead")
        }
    }

    @Test("passes a CancellationError from the client through unchanged")
    func clientCancellationErrorPassesThrough() async {
        let client = HTTPClientMock(result: .failure(CancellationError()))
        let repository = RemoteSongRepository(client: client)

        await #expect(throws: CancellationError.self) {
            try await repository.searchSongs(matching: "radiohead")
        }
    }

    @Test("throws CancellationError, not a SearchError, on URLError.cancelled")
    func cancelledURLErrorThrowsCancellationError() async {
        let client = HTTPClientMock(result: .failure(URLError(.cancelled)))
        let repository = RemoteSongRepository(client: client)

        await #expect(throws: CancellationError.self) {
            try await repository.searchSongs(matching: "radiohead")
        }
    }

    @Test("throws CancellationError when the response arrives after the calling task was cancelled")
    func lateResponseAfterCancellationThrowsCancellationError() async throws {
        let client = HTTPClientMock(
            result: .success((try SearchSongsFixture.data(), HTTPURLResponse.make(statusCode: 200)))
        )
        let repository = RemoteSongRepository(client: client)

        await #expect(throws: CancellationError.self) {
            try await withThrowingTaskGroup(of: [Song].self) { group in
                // A task added to a cancelled group starts cancelled, so there is no timing involved.
                group.cancelAll()
                group.addTask { try await repository.searchSongs(matching: "radiohead") }
                return try await group.next()
            }
        }
    }
}
