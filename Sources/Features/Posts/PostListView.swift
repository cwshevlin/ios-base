import SwiftUI
import SwiftData

struct PostListView: View {
    @Environment(AppEnvironment.self) private var appEnvironment
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: PostListViewModel?

    var body: some View {
        content
            .navigationTitle("Posts")
            .navigationDestination(for: Post.self) { post in
                PostDetailView(post: post)
            }
            .task {
                if viewModel == nil {
                    viewModel = PostListViewModel(
                        apiClient: appEnvironment.apiClient,
                        modelContext: modelContext
                    )
                }
                await viewModel?.load()
            }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel?.state ?? .idle {
        case .idle, .loading:
            ProgressView("Loading posts…")

        case .loaded(let posts):
            List(posts) { post in
                NavigationLink(value: post) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(post.title)
                            .font(.headline)
                            .lineLimit(1)
                        Text(post.body)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
            }
            .listStyle(.plain)

        case .failed(let message):
            ContentUnavailableView {
                Label("Couldn't load posts", systemImage: "wifi.slash")
            } description: {
                Text(message)
            } actions: {
                Button("Retry") {
                    Task { await viewModel?.load() }
                }
            }
        }
    }
}
