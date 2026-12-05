import Foundation

enum SongSearchRequest {
    // MARK: - Properties

    private static let resultLimit = 25


    // MARK: - Public Methods

    static func make(term: String) -> URLRequest {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "itunes.apple.com"
        components.path = "/search"
        components.queryItems = [
            URLQueryItem(name: "term", value: term),
            URLQueryItem(name: "entity", value: "song"),
            URLQueryItem(name: "limit", value: String(resultLimit))
        ]
        // "+" is valid in a query string, but the API reads it as a space.
        components.percentEncodedQuery = components.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")

        // Fixed scheme, host and absolute path: URLComponents always builds a URL from them.
        // swiftlint:disable:next force_unwrapping
        var request = URLRequest(url: components.url!)
        // iTunes sends max-age of a day: without this, URLSession could answer an expired search from its own cache.
        request.cachePolicy = .reloadIgnoringLocalCacheData
        return request
    }
}
