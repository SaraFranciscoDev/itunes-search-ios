import Domain

extension Song {
    static func fixture(id: Int = 1, title: String = "Title") -> Song {
        Song(
            id: id,
            title: title,
            artist: "Artist",
            album: nil,
            genre: nil,
            releaseDate: nil,
            duration: nil,
            artworkURL: nil
        )
    }
}
