import Domain
import Foundation

enum SongMapper {
    // MARK: - Public Methods

    static func songs(from response: SearchResponseDTO) -> [Song] {
        response.results.compactMap(song(from:))
    }


    // MARK: - Private Methods

    // Results without an id, title or artist can't be listed, so they are dropped.
    private static func song(from dto: SongDTO) -> Song? {
        guard let id = dto.trackId, let title = dto.trackName, let artist = dto.artistName else { return nil }

        return Song(
            id: id,
            title: title,
            artist: artist,
            album: dto.collectionName,
            genre: dto.primaryGenreName,
            releaseDate: dto.releaseDate.flatMap { try? Date($0, strategy: .iso8601) },
            duration: dto.trackTimeMillis.map { .milliseconds($0) },
            artworkURL: dto.artworkUrl100.flatMap { URL(string: $0) }
        )
    }
}
