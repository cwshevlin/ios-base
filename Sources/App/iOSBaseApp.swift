import SwiftUI
import SwiftData

@main
struct iOSBaseApp: App {
    private let appEnvironment = AppEnvironment.live()
    private let modelContainer = ModelContainerFactory.makeSharedContainer()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appEnvironment)
        }
        .modelContainer(modelContainer)
    }
}
