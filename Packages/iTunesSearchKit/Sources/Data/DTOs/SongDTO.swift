// Field names match the iTunes Search API. Everything is optional so that one incomplete
// result does not make the whole response fail to decode.
struct SongDTO: Decodable, Sendable {
    let trackId: Int?
    let trackName: String?
    let artistName: String?
    let collectionName: String?
    let primaryGenreName: String?
    let releaseDate: String?
    let trackTimeMillis: Int?
    let artworkUrl100: String?
}
