import Domain
import Foundation
import Testing
@testable import Data

private struct NetworkFailure: Error {}

struct DefaultSongRepositoryTests {
    private let clock = TestClock()
    private let remote = SongRepositoryMock()
    private let freshSongs = [Song.fixture(id: 1, title: "Let Down"), Song.fixture(id: 2, title: "No Surprises")]

    private func makeRepository() -> DefaultSongRepository {
        let clock = clock
        return DefaultSongRepository(remote: remote, cache: SongSearchCache(now: { clock.now() }))
    }

    @Test("the first search goes to the network and returns its songs")
    func firstSearchHitsTheNetwork() async throws {
        await remote.setResult(.success(freshSongs))
        let repository = makeRepository()

        let songs = try await repository.searchSongs(matching: "radiohead")

        #expect(songs == freshSongs)
        #expect(await remote.receivedQueries == ["radiohead"])
    }

    @Test("returns the cached songs without calling the network again within the TTL")
    func secondSearchWithinTimeToLiveUsesCache() async throws {
        await remote.setResult(.success(freshSongs))
        let repository = makeRepository()
        _ = try await repository.searchSongs(matching: "radiohead")
        await remote.setResult(.success([Song.fixture(id: 9, title: "Other")]))

        clock.advance(by: 60)
        let songs = try await repository.searchSongs(matching: "radiohead")

        #expect(songs == freshSongs)
        #expect(await remote.receivedQueries.count == 1)
    }

    @Test("calls the network again once the entry has expired and updates the cache")
    func expiredEntryCallsNetworkAndRefreshesCache() async throws {
        await remote.setResult(.success(freshSongs))
        let repository = makeRepository()
        _ = try await repository.searchSongs(matching: "radiohead")
        let newSongs = [Song.fixture(id: 9, title: "Karma Police")]
        await remote.setResult(.success(newSongs))

        clock.advance(by: SongSearchCache.defaultTimeToLive)
        let refreshed = try await repository.searchSongs(matching: "radiohead")
        let cached = try await repository.searchSongs(matching: "radiohead")

        #expect(refreshed == newSongs)
        #expect(cached == newSongs)
        #expect(await remote.receivedQueries.count == 2)
    }

    @Test("sends each different query to the network")
    func differentQueriesHitTheNetwork() async throws {
        await remote.setResult(.success(freshSongs))
        let repository = makeRepository()

        _ = try await repository.searchSongs(matching: "radiohead")
        _ = try await repository.searchSongs(matching: "muse")

        #expect(await remote.receivedQueries == ["radiohead", "muse"])
    }

    @Test("throws a network error without caching it, so the next search calls the network again")
    func networkErrorIsNotCached() async throws {
        await remote.setResult(.failure(NetworkFailure()))
        let repository = makeRepository()

        await #expect(throws: NetworkFailure.self) {
            try await repository.searchSongs(matching: "radiohead")
        }
        await remote.setResult(.success(freshSongs))
        let songs = try await repository.searchSongs(matching: "radiohead")

        #expect(songs == freshSongs)
        #expect(await remote.receivedQueries.count == 2)
    }

    @Test("throws CancellationError instead of returning cached songs when the task is already cancelled")
    func cancelledTaskDoesNotReturnCachedSongs() async throws {
        await remote.setResult(.success(freshSongs))
        let repository = makeRepository()
        _ = try await repository.searchSongs(matching: "radiohead")

        await #expect(throws: CancellationError.self) {
            try await withThrowingTaskGroup(of: [Song].self) { group in
                // A task added to a cancelled group starts cancelled, so there is no timing involved.
                group.cancelAll()
                group.addTask { try await repository.searchSongs(matching: "radiohead") }
                return try await group.next()
            }
        }
        #expect(await remote.receivedQueries.count == 1)
    }

    @Test("throws CancellationError and leaves the cache empty when the task is already cancelled")
    func cancelledTaskDoesNotFillTheCache() async throws {
        await remote.setResult(.success(freshSongs))
        let repository = makeRepository()

        await #expect(throws: CancellationError.self) {
            try await withThrowingTaskGroup(of: [Song].self) { group in
                // A task added to a cancelled group starts cancelled, so there is no timing involved.
                group.cancelAll()
                group.addTask { try await repository.searchSongs(matching: "radiohead") }
                return try await group.next()
            }
        }
        let songs = try await repository.searchSongs(matching: "radiohead")

        #expect(songs == freshSongs)
        #expect(await remote.receivedQueries.count == 2)
    }
}
