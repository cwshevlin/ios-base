import Foundation
import SwiftData

/// Drives `PostListView`. Dependencies are injected through `init` (the `APIClient` and the
/// SwiftData `ModelContext`), which is what makes the ViewModel unit-testable.
@Observable
@MainActor
final class PostListViewModel {
    enum State {
        case idle
        case loading
        case loaded([Post])
        case failed(String)
    }

    private(set) var state: State = .idle

    private let service: PostsService
    private let modelContext: ModelContext

    init(apiClient: APIClient, modelContext: ModelContext) {
        self.service = PostsService(apiClient: apiClient)
        self.modelContext = modelContext
    }

    /// Loads posts: shows cached results immediately, then refreshes from the network.
    func load() async {
        state = .loading

        let cached = fetchCachedPosts()
        if !cached.isEmpty {
            state = .loaded(cached)
        }

        do {
            let dtos = try await service.fetchPosts()
            cache(dtos)
            state = .loaded(fetchCachedPosts())
        } catch {
            // Keep showing the cache if we have one; only surface the error on a cold start.
            if cached.isEmpty {
                let message = (error as? APIError)?.errorDescription ?? error.localizedDescription
                state = .failed(message)
            }
        }
    }

    private func fetchCachedPosts() -> [Post] {
        let descriptor = FetchDescriptor<Post>(sortBy: [SortDescriptor(\.id)])
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    private func cache(_ dtos: [PostDTO]) {
        // `Post.id` is `@Attribute(.unique)`, so re-inserting upserts rather than duplicating.
        for dto in dtos {
            modelContext.insert(dto.makeModel())
        }
        try? modelContext.save()
    }
}
