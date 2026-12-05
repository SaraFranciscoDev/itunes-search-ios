import Domain
import Foundation
import Testing
@testable import Data

struct SongMapperTests {
    @Test("maps every field of a real result")
    func mapsEveryField() throws {
        let response = try JSONDecoder().decode(SearchResponseDTO.self, from: SearchSongsFixture.data())

        let songs = SongMapper.songs(from: response)

        let first = try #require(songs.first)
        let releaseDate = Date(timeIntervalSince1970: 864_198_000)
        #expect(songs.count == 2)
        #expect(first.id == 1_097_861_834)
        #expect(first.title == "Let Down")
        #expect(first.artist == "Radiohead")
        #expect(first.album == "OK Computer")
        #expect(first.genre == "Alternative")
        #expect(first.releaseDate == releaseDate)
        #expect(first.duration == .milliseconds(299_560))
        #expect(first.artworkURL?.absoluteString.hasSuffix("/100x100bb.jpg") == true)
        #expect(first.artworkURL?.host == "is1-ssl.mzstatic.com")
    }

    @Test("keeps optional fields nil when they are missing")
    func keepsMissingOptionalsNil() throws {
        let json = #"{"results": [{"trackId": 7, "trackName": "Creep", "artistName": "Radiohead"}]}"#
        let response = try JSONDecoder().decode(SearchResponseDTO.self, from: Data(json.utf8))

        let song = try #require(SongMapper.songs(from: response).first)

        #expect(song.id == 7)
        #expect(song.album == nil)
        #expect(song.genre == nil)
        #expect(song.releaseDate == nil)
        #expect(song.duration == nil)
        #expect(song.artworkURL == nil)
    }

    @Test(
        "drops results with no id, title or artist",
        arguments: [
            #"{"trackName": "Creep", "artistName": "Radiohead"}"#,
            #"{"trackId": 7, "artistName": "Radiohead"}"#,
            #"{"trackId": 7, "trackName": "Creep"}"#
        ]
    )
    func dropsIncompleteResults(result: String) throws {
        let json = #"{"results": [\#(result)]}"#
        let response = try JSONDecoder().decode(SearchResponseDTO.self, from: Data(json.utf8))

        #expect(SongMapper.songs(from: response).isEmpty)
    }

    @Test("leaves releaseDate nil when the date can't be parsed")
    func unparsableDateIsNil() throws {
        let json = #"{"results": [{"trackId": 7, "trackName": "Creep", "artistName": "Radiohead","#
            + #" "releaseDate": "21/05/1997"}]}"#
        let response = try JSONDecoder().decode(SearchResponseDTO.self, from: Data(json.utf8))

        let song = try #require(SongMapper.songs(from: response).first)

        #expect(song.releaseDate == nil)
    }
}
