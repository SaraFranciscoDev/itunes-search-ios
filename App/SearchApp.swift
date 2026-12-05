import Data
import Domain
import Presentation
import SwiftUI

@main
struct SearchApp: App {
    // MARK: - Properties

    @State private var searchViewModel = SearchViewModel(
        searchSongs: DefaultSearchSongsUseCase(repository: DefaultSongRepository(now: Date.init))
    )


    // MARK: - Public Methods

    var body: some Scene {
        WindowGroup {
            SearchView(viewModel: searchViewModel)
        }
    }
}
