import Foundation
import Testing

enum SearchSongsFixture {
    static func data() throws -> Data {
        let url = try #require(
            Bundle.module.url(forResource: "search-songs", withExtension: "json", subdirectory: "Fixtures")
        )
        return try Data(contentsOf: url)
    }
}
