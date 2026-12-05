import Foundation

public struct Song: Identifiable, Hashable, Sendable {
    // MARK: - Properties

    public let id: Int
    public let title: String
    public let artist: String
    public let album: String?
    public let genre: String?
    public let releaseDate: Date?
    public let duration: Duration?
    public let artworkURL: URL?


    // MARK: - Init

    public init(
        id: Int,
        title: String,
        artist: String,
        album: String?,
        genre: String?,
        releaseDate: Date?,
        duration: Duration?,
        artworkURL: URL?
    ) {
        self.id = id
        self.title = title
        self.artist = artist
        self.album = album
        self.genre = genre
        self.releaseDate = releaseDate
        self.duration = duration
        self.artworkURL = artworkURL
    }
}
