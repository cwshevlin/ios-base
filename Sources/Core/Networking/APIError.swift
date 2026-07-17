import Foundation

/// Typed errors surfaced by the networking layer.
enum APIError: Error, Equatable, LocalizedError {
    case invalidURL
    case transport(String)
    case unacceptableStatusCode(Int)
    case decoding(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL was invalid."
        case .transport(let message):
            return "Network error: \(message)"
        case .unacceptableStatusCode(let code):
            return "The server responded with status code \(code)."
        case .decoding(let message):
            return "Failed to decode the response: \(message)"
        }
    }
}
