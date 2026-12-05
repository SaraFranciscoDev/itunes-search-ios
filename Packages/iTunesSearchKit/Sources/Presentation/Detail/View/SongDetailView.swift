import Domain
import SwiftUI

struct SongDetailView: View {
    // MARK: - Properties

    private let detail: SongDetail


    // MARK: - Init

    init(song: Song) {
        detail = SongDetail(song: song)
    }


    // MARK: - Public Methods

    var body: some View {
        List {
            header
            fieldsSection
        }
        .navigationBarTitleDisplayMode(.inline)
    }


    // MARK: - View Helpers (SwiftUI)

    private var header: some View {
        VStack(spacing: 12) {
            artwork
            VStack(spacing: 4) {
                Text(detail.title)
                    .font(.title2.bold())
                Text(detail.artist)
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .listRowBackground(Color.clear)
    }

    private var artwork: some View {
        ArtworkImage(url: detail.artworkURL, size: 200, cornerRadius: 12)
    }

    private var fieldsSection: some View {
        Section {
            ForEach(detail.fields) { field in
                LabeledContent(field.label, value: field.value)
            }
        }
    }
}
