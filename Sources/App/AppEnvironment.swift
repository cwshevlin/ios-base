import Foundation

/// Compile-time-known configuration for the app.
enum APIConfiguration {
    // A constant, guaranteed-valid URL literal.
    static let baseURL = URL(string: "https://jsonplaceholder.typicode.com")!
}

/// App-wide services, injected into the SwiftUI environment at the root and read by views via
/// `@Environment(AppEnvironment.self)`. Views then hand these to ViewModels through `init`.
@Observable
final class AppEnvironment {
    let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    /// The configuration used by the running app.
    static func live() -> AppEnvironment {
        AppEnvironment(apiClient: LiveAPIClient(baseURL: APIConfiguration.baseURL))
    }
}
