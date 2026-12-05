import Domain
import Foundation
import Testing
@testable import Data

struct SongSearchCacheTests {
    private let clock = TestClock()
    private let songs = [Song.fixture(id: 1, title: "Let Down"), Song.fixture(id: 2, title: "No Surprises")]

    private func makeCache() -> SongSearchCache {
        let clock = clock
        return SongSearchCache(now: { clock.now() })
    }

    @Test("returns nil for a query that was never stored")
    func returnsNilForUnknownQuery() async {
        let cache = makeCache()

        let cached = await cache.songs(for: "radiohead")

        #expect(cached == nil)
    }

    @Test("returns the stored songs while the entry is still valid")
    func returnsSongsWhileValid() async {
        let cache = makeCache()
        await cache.store(songs, for: "radiohead")

        clock.advance(by: 60)

        #expect(await cache.songs(for: "radiohead") == songs)
    }

    @Test("returns nil once the entry has expired")
    func returnsNilWhenExpired() async {
        let cache = makeCache()
        await cache.store(songs, for: "radiohead")

        clock.advance(by: 10 * 60)

        #expect(await cache.songs(for: "radiohead") == nil)
    }

    @Test("keeps the entry valid one second before the TTL")
    func entryIsValidOneSecondBeforeTimeToLive() async {
        let cache = makeCache()
        await cache.store(songs, for: "radiohead")

        clock.advance(by: SongSearchCache.defaultTimeToLive - 1)

        #expect(await cache.songs(for: "radiohead") == songs)
    }

    @Test("expires the entry at exactly the TTL")
    func entryExpiresAtExactlyTimeToLive() async {
        let cache = makeCache()
        await cache.store(songs, for: "radiohead")

        clock.advance(by: SongSearchCache.defaultTimeToLive)

        #expect(await cache.songs(for: "radiohead") == nil)
    }

    @Test("keeps a separate entry per query")
    func keepsSeparateEntryPerQuery() async {
        let cache = makeCache()
        let otherSongs = [Song.fixture(id: 3, title: "Karma Police")]
        await cache.store(songs, for: "radiohead")
        await cache.store(otherSongs, for: "muse")

        #expect(await cache.songs(for: "radiohead") == songs)
        #expect(await cache.songs(for: "muse") == otherSongs)
        #expect(await cache.songs(for: "coldplay") == nil)
    }

    @Test("treats queries that differ only in case or surrounding whitespace as the same entry")
    func normalizesTheKey() async {
        let cache = makeCache()
        await cache.store(songs, for: "  Radiohead ")

        #expect(await cache.songs(for: "radiohead") == songs)
        #expect(await cache.songs(for: "RADIOHEAD") == songs)
        #expect(await cache.songs(for: "\nradiohead\t") == songs)
    }

    @Test("storing again for the same query refreshes the expiry")
    func storingAgainRefreshesExpiry() async {
        let cache = makeCache()
        await cache.store(songs, for: "radiohead")
        clock.advance(by: 120)
        await cache.store(songs, for: "radiohead")

        clock.advance(by: 120)

        #expect(await cache.songs(for: "radiohead") == songs)
    }

    @Test("the default TTL is between 2 and 5 minutes")
    func defaultTimeToLiveIsWithinAllowedRange() {
        #expect((2 * 60.0)...(5 * 60.0) ~= SongSearchCache.defaultTimeToLive)
    }
}
