import Foundation

extension HTTPURLResponse {
    static func make(statusCode: Int) -> HTTPURLResponse {
        let url = URL(filePath: "/search")
        let response = HTTPURLResponse(url: url, statusCode: statusCode, httpVersion: nil, headerFields: nil)
        guard let response else {
            preconditionFailure("invalid status code \(statusCode)")
        }
        return response
    }
}
