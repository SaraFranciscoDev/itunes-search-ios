import Domain
import Testing
@testable import Presentation

@MainActor
@Suite(.timeLimit(.minutes(1)))
struct SearchViewModelTests {
    private func makeViewModel(_ searchSongs: any SearchSongsUseCase) -> SearchViewModel {
        SearchViewModel(searchSongs: searchSongs, debounce: .zero)
    }

    @Test("shows the songs for a query and searches with the trimmed text")
    func showsSongsForTrimmedQuery() async {
        let songs = [Song.fixture(id: 1), Song.fixture(id: 2)]
        let useCase = SearchSongsUseCaseMock(result: .success(songs))
        let viewModel = makeViewModel(useCase)

        viewModel.queryChanged(to: "  radiohead \n")
        await viewModel.searchTask?.value

        #expect(viewModel.state == .loaded(songs))
        #expect(useCase.receivedQueries == ["radiohead"])
    }

    @Test("shows no results when the search finds no songs")
    func showsNoResultsForEmptyResult() async {
        let viewModel = makeViewModel(SearchSongsUseCaseMock(result: .success([])))

        viewModel.queryChanged(to: "radiohead")
        await viewModel.searchTask?.value

        #expect(viewModel.state == .noResults)
    }

    @Test("shows the search error when the search fails with one")
    func showsSearchError() async {
        let viewModel = makeViewModel(SearchSongsUseCaseMock(result: .failure(SearchError.noConnection)))

        viewModel.queryChanged(to: "radiohead")
        await viewModel.searchTask?.value

        #expect(viewModel.state == .failed(.noConnection))
    }

    @Test("shows service unavailable when the search fails with an unknown error")
    func showsServiceUnavailableForUnknownError() async {
        struct UnknownError: Error {}
        let viewModel = makeViewModel(SearchSongsUseCaseMock(result: .failure(UnknownError())))

        viewModel.queryChanged(to: "radiohead")
        await viewModel.searchTask?.value

        #expect(viewModel.state == .failed(.serviceUnavailable))
    }

    @Test("shows service unavailable when the request is cancelled but the search is still the current one")
    func showsServiceUnavailableForCancellationOfCurrentSearch() async {
        let viewModel = makeViewModel(SearchSongsUseCaseMock(result: .failure(CancellationError())))

        viewModel.queryChanged(to: "radiohead")
        await viewModel.searchTask?.value

        #expect(viewModel.searchTask?.isCancelled == false)
        #expect(viewModel.state == .failed(.serviceUnavailable))
    }

    @Test("goes back to idle without searching for a blank query", arguments: ["", "   ", "\n", " \n\t "])
    func blankQueryStaysIdleWithoutSearching(query: String) async {
        let useCase = SearchSongsUseCaseMock(result: .success([.fixture()]))
        let viewModel = makeViewModel(useCase)

        viewModel.queryChanged(to: query)
        await viewModel.searchTask?.value

        #expect(viewModel.state == .idle)
        #expect(viewModel.searchTask == nil)
        #expect(useCase.receivedQueries.isEmpty)
    }

    @Test("goes back to idle when the query is cleared after showing results")
    func clearingQueryAfterResultsReturnsToIdle() async {
        let viewModel = makeViewModel(SearchSongsUseCaseMock(result: .success([.fixture()])))
        viewModel.queryChanged(to: "radiohead")
        await viewModel.searchTask?.value

        viewModel.queryChanged(to: "")

        #expect(viewModel.state == .idle)
    }

    @Test("replaces the previous results with loading as soon as the query changes")
    func queryChangeHidesPreviousResultsStraightAway() async {
        let viewModel = makeViewModel(SearchSongsUseCaseMock(result: .success([Song.fixture(id: 1)])))
        viewModel.queryChanged(to: "radio")
        await viewModel.searchTask?.value

        viewModel.queryChanged(to: "radioh")

        #expect(viewModel.state == .loading)
        await viewModel.searchTask?.value
    }

    @Test("is loading while the search has not answered")
    func isLoadingWhileSearching() async {
        let useCase = SuspendedSearchSongsUseCaseMock()
        let viewModel = makeViewModel(useCase)
        let songs = [Song.fixture()]

        viewModel.queryChanged(to: "radiohead")
        await useCase.waitForCall("radiohead")

        #expect(viewModel.state == .loading)

        useCase.respond(to: "radiohead", with: .success(songs))
        await viewModel.searchTask?.value

        #expect(viewModel.state == .loaded(songs))
    }

    @Test("never shows the late result of a search replaced by a newer one")
    func lateResultOfReplacedSearchIsNotShown() async {
        let useCase = SuspendedSearchSongsUseCaseMock()
        let viewModel = makeViewModel(useCase)
        let oldSongs = [Song.fixture(id: 1, title: "A")]
        let newSongs = [Song.fixture(id: 2, title: "B")]

        viewModel.queryChanged(to: "radio")
        await useCase.waitForCall("radio")
        let first = viewModel.searchTask

        viewModel.queryChanged(to: "radiohead")
        await useCase.waitForCall("radiohead")
        useCase.respond(to: "radiohead", with: .success(newSongs))
        await viewModel.searchTask?.value
        #expect(viewModel.state == .loaded(newSongs))

        useCase.respond(to: "radio", with: .success(oldSongs))
        await first?.value

        #expect(first?.isCancelled == true)
        #expect(viewModel.state == .loaded(newSongs))
    }

    @Test("does not show an error when a replaced search fails late")
    func lateFailureOfReplacedSearchIsNotShown() async {
        let useCase = SuspendedSearchSongsUseCaseMock()
        let viewModel = makeViewModel(useCase)
        let newSongs = [Song.fixture(id: 2, title: "B")]

        viewModel.queryChanged(to: "radio")
        await useCase.waitForCall("radio")
        let first = viewModel.searchTask

        viewModel.queryChanged(to: "radiohead")
        await useCase.waitForCall("radiohead")
        useCase.respond(to: "radiohead", with: .success(newSongs))
        await viewModel.searchTask?.value

        useCase.respond(to: "radio", with: .failure(SearchError.noConnection))
        await first?.value

        #expect(viewModel.state == .loaded(newSongs))
    }

    @Test("cancels the search in flight when the query is cleared")
    func clearingQueryCancelsSearchInFlight() async {
        let useCase = SuspendedSearchSongsUseCaseMock()
        let viewModel = makeViewModel(useCase)

        viewModel.queryChanged(to: "radio")
        await useCase.waitForCall("radio")
        let first = viewModel.searchTask

        viewModel.queryChanged(to: "")
        useCase.respond(to: "radio", with: .success([.fixture()]))
        await first?.value

        #expect(first?.isCancelled == true)
        #expect(viewModel.state == .idle)
    }

    @Test("only searches the last query when typing quickly")
    func typingQuicklySearchesOnlyLastQuery() async {
        let useCase = SearchSongsUseCaseMock(result: .success([.fixture()]))
        let viewModel = makeViewModel(useCase)

        viewModel.queryChanged(to: "r")
        viewModel.queryChanged(to: "ra")
        viewModel.queryChanged(to: "rad")
        await viewModel.searchTask?.value

        #expect(useCase.receivedQueries == ["rad"])
    }
}
