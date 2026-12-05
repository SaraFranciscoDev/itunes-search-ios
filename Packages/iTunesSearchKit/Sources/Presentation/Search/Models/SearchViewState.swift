import Domain

enum SearchViewState: Equatable, Sendable {
    case idle
    case loading
    case loaded([Song])
    case noResults
    case failed(SearchError)
}
