import Domain
import SwiftUI

public struct SearchView: View {
    // MARK: - Properties

    @State private var query = ""
    private let viewModel: SearchViewModel


    // MARK: - Init

    public init(viewModel: SearchViewModel) {
        self.viewModel = viewModel
    }


    // MARK: - Public Methods

    public var body: some View {
        NavigationStack {
            content
                .navigationTitle("Buscar")
                .searchable(
                    text: $query,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: "Canciones, artistas o álbumes"
                )
                .onChange(of: query) { _, newQuery in
                    viewModel.queryChanged(to: newQuery)
                }
                .navigationDestination(for: Song.self) { song in
                    SongDetailView(song: song)
                }
        }
    }


    // MARK: - View Helpers (SwiftUI)

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            ContentUnavailableView(
                "Busca canciones",
                systemImage: "music.note",
                description: Text("Escribe una canción, un artista o un álbum.")
            )
        case .loading:
            ProgressView()
        case .loaded(let songs):
            songList(songs)
        case .noResults:
            ContentUnavailableView(
                "Sin resultados",
                systemImage: "magnifyingglass",
                description: Text("Prueba con otra canción, artista o álbum.")
            )
        case .failed(let error):
            ContentUnavailableView(
                "No se ha podido buscar",
                systemImage: "exclamationmark.triangle",
                description: Text(error.message)
            )
        }
    }

    private func songList(_ songs: [Song]) -> some View {
        List(songs) { song in
            NavigationLink(value: song) {
                SongRow(song: song)
            }
        }
        .listStyle(.plain)
    }
}
