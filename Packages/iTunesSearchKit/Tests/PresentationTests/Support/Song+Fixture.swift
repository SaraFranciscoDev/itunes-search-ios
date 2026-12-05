import Domain
import Foundation

extension Song {
    static func fixture(
        id: Int = 1,
        title: String = "Title",
        album: String? = nil,
        genre: String? = nil,
        releaseDate: Date? = nil,
        duration: Duration? = nil,
        artworkURL: URL? = nil
    ) -> Song {
        Song(
            id: id,
            title: title,
            artist: "Artist",
            album: album,
            genre: genre,
            releaseDate: releaseDate,
            duration: duration,
            artworkURL: artworkURL
        )
    }
}
