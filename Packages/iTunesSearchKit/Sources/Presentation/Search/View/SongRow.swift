import Domain
import SwiftUI

struct SongRow: View {
    // MARK: - Properties

    let song: Song


    // MARK: - Public Methods

    var body: some View {
        HStack(spacing: 12) {
            artwork
            VStack(alignment: .leading, spacing: 2) {
                Text(song.title)
                    .font(.body)
                    .lineLimit(1)
                Text(song.artist)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }


    // MARK: - View Helpers (SwiftUI)

    private var artwork: some View {
        ArtworkImage(url: song.artworkURL, size: 48, cornerRadius: 6)
    }
}
