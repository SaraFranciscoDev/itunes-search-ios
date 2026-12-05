import Domain

extension Song {
    static func fixture(id: Int = 1, title: String = "Title", artist: String = "Artist") -> Song {
        Song(
            id: id,
            title: title,
            artist: artist,
            album: nil,
            genre: nil,
            releaseDate: nil,
            duration: nil,
            artworkURL: nil
        )
    }
}
