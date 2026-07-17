import SwiftData

/// Central place to build the app's SwiftData stack. Register every `@Model` type in `schema`.
enum ModelContainerFactory {
    static let schema = Schema([
        Post.self
    ])

    /// The on-disk container used by the running app.
    static func makeSharedContainer() -> ModelContainer {
        makeContainer(inMemory: false)
    }

    /// An ephemeral container for previews and tests — nothing is persisted between runs.
    static func makeInMemoryContainer() -> ModelContainer {
        makeContainer(inMemory: true)
    }

    private static func makeContainer(inMemory: Bool) -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        do {
            return try ModelContainer(for: schema, configurations: configuration)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
}
