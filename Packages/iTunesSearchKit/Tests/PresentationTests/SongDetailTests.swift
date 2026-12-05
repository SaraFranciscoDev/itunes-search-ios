import Domain
import Foundation
import Testing
@testable import Presentation

struct SongDetailTests {
    @Test("shows every field of a complete song, formatted in Spanish")
    func showsAllFieldsInSpanish() throws {
        let song = Song.fixture(
            title: "Paranoid Android",
            album: "OK Computer",
            genre: "Alternativa",
            releaseDate: try Date("1997-05-21T07:00:00Z", strategy: .iso8601),
            duration: .milliseconds(383_493),
            artworkURL: URL(string: "https://example.com/artwork.jpg")
        )

        let detail = SongDetail(song: song)

        #expect(detail.title == "Paranoid Android")
        #expect(detail.artist == "Artist")
        #expect(detail.artworkURL == song.artworkURL)
        #expect(detail.fields == [
            .init(label: "Álbum", value: "OK Computer"),
            .init(label: "Género", value: "Alternativa"),
            .init(label: "Fecha de salida", value: "21 de mayo de 1997"),
            .init(label: "Duración", value: "6:23")
        ])
    }

    @Test("formats the release day in UTC", arguments: ["2018-11-02T00:30:00Z", "2018-11-02T23:30:00Z"])
    func formatsReleaseDayInUTC(releaseDate: String) throws {
        let song = Song.fixture(releaseDate: try Date(releaseDate, strategy: .iso8601))

        #expect(SongDetail(song: song).fields == [.init(label: "Fecha de salida", value: "2 de noviembre de 2018")])
    }

    @Test("leaves out the fields the song does not have")
    func leavesOutMissingFields() {
        #expect(SongDetail(song: .fixture()).fields.isEmpty)
    }
}
