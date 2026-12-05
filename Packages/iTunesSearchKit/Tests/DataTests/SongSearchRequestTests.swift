import Foundation
import Testing
@testable import Data

struct SongSearchRequestTests {
    @Test("builds the iTunes search URL with term, entity and limit")
    func buildsSearchURL() throws {
        let request = SongSearchRequest.make(term: "radiohead")

        let url = try #require(request.url)
        let components = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))
        let items = Dictionary(uniqueKeysWithValues: (components.queryItems ?? []).map { ($0.name, $0.value) })
        #expect(components.scheme == "https")
        #expect(components.host == "itunes.apple.com")
        #expect(components.path == "/search")
        #expect(items == ["term": "radiohead", "entity": "song", "limit": "25"])
    }

    @Test("ignores the URLSession cache so an expired search always reaches the network")
    func ignoresLocalHTTPCache() {
        let request = SongSearchRequest.make(term: "radiohead")

        #expect(request.cachePolicy == .reloadIgnoringLocalCacheData)
    }

    @Test("percent-encodes + and & in the term so the API reads them literally")
    func encodesReservedCharacters() throws {
        let request = SongSearchRequest.make(term: "C++ & co")

        let url = try #require(request.url)
        let components = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))
        let encodedQuery = try #require(components.percentEncodedQuery)
        let term = components.queryItems?.first { $0.name == "term" }?.value
        #expect(encodedQuery.contains("%2B%2B"))
        #expect(encodedQuery.contains("%26"))
        #expect(!encodedQuery.contains("+"))
        #expect(term == "C++ & co")
    }
}
