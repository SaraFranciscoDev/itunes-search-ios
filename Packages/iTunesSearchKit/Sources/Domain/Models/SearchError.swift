public enum SearchError: Error, Equatable, Sendable {
    case noConnection
    case serviceUnavailable
    case invalidResponse
}
