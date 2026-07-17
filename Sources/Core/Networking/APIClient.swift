import Foundation

/// Abstraction over the network layer. ViewModels and services depend on this protocol
/// (not the concrete implementation) so they can be tested with a mock — see `MockAPIClient`.
protocol APIClient {
    func send<Response: Decodable>(_ endpoint: Endpoint, decoding type: Response.Type) async throws -> Response
}

extension APIClient {
    /// Convenience overload that infers the response type from the call site.
    func send<Response: Decodable>(_ endpoint: Endpoint) async throws -> Response {
        try await send(endpoint, decoding: Response.self)
    }
}

/// `URLSession`-backed implementation used by the running app.
final class LiveAPIClient: APIClient {
    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder

    init(baseURL: URL, session: URLSession = .shared, decoder: JSONDecoder = JSONDecoder()) {
        self.baseURL = baseURL
        self.session = session
        self.decoder = decoder
    }

    func send<Response: Decodable>(_ endpoint: Endpoint, decoding type: Response.Type) async throws -> Response {
        guard let url = endpoint.url(relativeTo: baseURL) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.httpBody = endpoint.body
        for (field, value) in endpoint.headers {
            request.setValue(value, forHTTPHeaderField: field)
        }

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.transport(error.localizedDescription)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.transport("The response was not an HTTP response.")
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw APIError.unacceptableStatusCode(httpResponse.statusCode)
        }

        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw APIError.decoding(error.localizedDescription)
        }
    }
}
