import Domain
import Foundation

struct SongDetail: Equatable {
    // MARK: - Types

    struct Field: Equatable, Identifiable {
        let label: String
        let value: String

        var id: String { label }
    }


    // MARK: - Properties

    // Spanish like the rest of the interface, whatever the device language.
    private static let locale = Locale(identifier: "es_ES")
    // The API sends the release day as a UTC time (07:00 to 12:00). In the device time zone, the westernmost zones
    // (Hawaii, Alaska) would show the day before.
    private static let releaseDateStyle = Date.FormatStyle(
        date: .long,
        time: .omitted,
        locale: locale,
        calendar: Calendar(identifier: .gregorian),
        timeZone: .gmt
    )
    private static let durationStyle = Duration.TimeFormatStyle(pattern: .minuteSecond).locale(locale)

    let title: String
    let artist: String
    let artworkURL: URL?
    let fields: [Field]


    // MARK: - Init

    init(song: Song) {
        title = song.title
        artist = song.artist
        artworkURL = song.artworkURL
        fields = [
            song.album.map { Field(label: "Álbum", value: $0) },
            song.genre.map { Field(label: "Género", value: $0) },
            song.releaseDate.map { Field(label: "Fecha de salida", value: $0.formatted(Self.releaseDateStyle)) },
            song.duration.map { Field(label: "Duración", value: $0.formatted(Self.durationStyle)) }
        ].compactMap { $0 }
    }
}
