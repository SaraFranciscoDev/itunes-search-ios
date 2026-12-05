struct SearchResponseDTO: Decodable, Sendable {
    let results: [SongDTO]
}
