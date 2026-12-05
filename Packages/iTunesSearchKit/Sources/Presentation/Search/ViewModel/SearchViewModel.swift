import Domain
import Foundation
import Observation

@MainActor
@Observable
public final class SearchViewModel {
    // MARK: - Properties

    private(set) var state: SearchViewState = .idle

    // Internal so tests can await the search in progress.
    private(set) var searchTask: Task<Void, Never>?

    private let searchSongs: any SearchSongsUseCase
    private let debounce: Duration


    // MARK: - Init

    public init(searchSongs: any SearchSongsUseCase, debounce: Duration = .milliseconds(300)) {
        self.searchSongs = searchSongs
        self.debounce = debounce
    }


    // MARK: - Private Methods

    private func search(_ query: String) async {
        do {
            // Waiting inside the task means a new keystroke cancels it before it reaches the network.
            try await Task.sleep(for: debounce)
            // The sleep may have finished just before the search was cancelled: don't start a request for it.
            try Task.checkCancellation()

            let songs = try await searchSongs.execute(query: query)
            // A newer search may have started while this one was waiting: its results must not be shown.
            try Task.checkCancellation()
            state = songs.isEmpty ? .noResults : .loaded(songs)
        } catch {
            // Cancelled by a newer query or by clearing it, which owns the state now.
            guard !Task.isCancelled else { return }
            // Still the current search: even a CancellationError means the request failed, so the spinner must go.
            state = .failed(error as? SearchError ?? .serviceUnavailable)
        }
    }


    // MARK: - View Actions (SwiftUI)

    func queryChanged(to query: String) {
        searchTask?.cancel()

        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else {
            searchTask = nil
            state = .idle
            return
        }

        // The previous results belong to another query, so they go away straight away.
        state = .loading
        searchTask = Task {
            await search(trimmedQuery)
        }
    }
}
