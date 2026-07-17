import Testing
import SwiftData
@testable import iOSBase

/// A stand-in `APIClient` for tests. Because production code depends on the `APIClient`
/// protocol (injected via `init`), we can feed the ViewModel canned results with no network.
final class MockAPIClient: APIClient {
    private let result: Result<Any, Error>

    init<Value>(result: Result<Value, Error>) {
        switch result {
        case .success(let value):
            self.result = .success(value)
        case .failure(let error):
            self.result = .failure(error)
        }
    }

    func send<Response: Decodable>(_ endpoint: Endpoint, decoding type: Response.Type) async throws -> Response {
        switch result {
        case .success(let value):
            guard let typed = value as? Response else {
                throw APIError.decoding("MockAPIClient: expected \(Response.self)")
            }
            return typed
        case .failure(let error):
            throw error
        }
    }
}

@MainActor
struct PostListViewModelTests {
    @Test
    func loadPopulatesPostsOnSuccess() async {
        let container = ModelContainerFactory.makeInMemoryContainer()
        let dtos = [
            PostDTO(id: 1, title: "First", body: "Body one"),
            PostDTO(id: 2, title: "Second", body: "Body two")
        ]
        let client = MockAPIClient(result: .success(dtos))
        let viewModel = PostListViewModel(apiClient: client, modelContext: container.mainContext)

        await viewModel.load()

        guard case .loaded(let posts) = viewModel.state else {
            Issue.record("Expected .loaded, got \(viewModel.state)")
            return
        }
        #expect(posts.count == 2)
        #expect(posts.first?.title == "First")
    }

    @Test
    func loadSurfacesErrorWhenCacheIsEmpty() async {
        let container = ModelContainerFactory.makeInMemoryContainer()
        let client = MockAPIClient(result: Result<[PostDTO], Error>.failure(APIError.unacceptableStatusCode(500)))
        let viewModel = PostListViewModel(apiClient: client, modelContext: container.mainContext)

        await viewModel.load()

        guard case .failed = viewModel.state else {
            Issue.record("Expected .failed, got \(viewModel.state)")
            return
        }
    }

    @Test
    func loadKeepsCacheWhenNetworkFails() async {
        let container = ModelContainerFactory.makeInMemoryContainer()
        // Seed the store as if a previous successful load had cached a post.
        container.mainContext.insert(Post(id: 1, title: "Cached", body: "From last time"))
        try? container.mainContext.save()

        let client = MockAPIClient(result: Result<[PostDTO], Error>.failure(APIError.transport("offline")))
        let viewModel = PostListViewModel(apiClient: client, modelContext: container.mainContext)

        await viewModel.load()

        guard case .loaded(let posts) = viewModel.state else {
            Issue.record("Expected .loaded from cache, got \(viewModel.state)")
            return
        }
        #expect(posts.first?.title == "Cached")
    }
}
