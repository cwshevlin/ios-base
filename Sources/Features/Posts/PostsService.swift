import Foundation

/// Feature-level service that knows which endpoints the Posts feature uses.
/// Depends on the `APIClient` protocol so it stays testable.
struct PostsService {
    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func fetchPosts() async throws -> [PostDTO] {
        try await apiClient.send(Endpoint(path: "posts"), decoding: [PostDTO].self)
    }
}
