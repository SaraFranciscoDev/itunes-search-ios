import SwiftUI

struct ArtworkImage: View {
    // MARK: - Properties

    let url: URL?
    let size: CGFloat
    let cornerRadius: CGFloat


    // MARK: - Public Methods

    var body: some View {
        AsyncImage(url: url) { image in
            image.resizable().scaledToFill()
        } placeholder: {
            Color.secondary.opacity(0.2)
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .accessibilityHidden(true)
    }
}
