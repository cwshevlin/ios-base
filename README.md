# iOSBase

An opinionated starter template for new iOS apps. Clone it (or use it as a GitHub
"template repository"), generate the project, and start building — the boilerplate,
architecture, and one working feature are already in place.

## Stack

| Area | Choice |
|---|---|
| Project generation | [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`project.yml`) |
| UI | SwiftUI |
| Architecture | MVVM |
| Min iOS | 17.0 |
| Persistence | SwiftData |
| Networking | `URLSession` + async/await (no dependencies) |
| Testing | [Swift Testing](https://developer.apple.com/documentation/testing) |
| Linting | [SwiftLint](https://github.com/realm/SwiftLint) |
| Dependency injection | init injection into ViewModels + `@Environment` for services |

The `.xcodeproj` is **generated** and git-ignored; `project.yml` is the source of truth.
This keeps history clean and avoids merge conflicts.

## Prerequisites

```sh
brew install xcodegen swiftlint
```

## Quick start

```sh
xcodegen generate
open iOSBase.xcodeproj
```

Build & run (⌘R). The sample **Posts** feature fetches from
[JSONPlaceholder](https://jsonplaceholder.typicode.com), caches into SwiftData, and
shows loading / error / loaded states. Run the tests with ⌘U.

## Project structure

```
project.yml                 # XcodeGen spec (targets, configs, settings)
.swiftlint.yml              # Lint rules
Sources/
  App/
    iOSBaseApp.swift        # @main — builds ModelContainer + AppEnvironment, injects both
    AppEnvironment.swift    # App-wide services container (holds the APIClient)
    RootView.swift          # NavigationStack host
  Core/
    Networking/
      APIClient.swift       # protocol + LiveAPIClient (URLSession, async/await)
      Endpoint.swift        # value type -> URLRequest
      APIError.swift        # typed errors
    Persistence/
      ModelContainerFactory.swift   # shared + in-memory SwiftData containers
  Features/
    Posts/                  # the one end-to-end example feature
      Post.swift            # SwiftData @Model
      PostDTO.swift         # Codable network model + mapping to Post
      PostsService.swift    # feature service over APIClient
      PostListViewModel.swift
      PostListView.swift
      PostDetailView.swift
Tests/
  PostListViewModelTests.swift  # Swift Testing + MockAPIClient + in-memory store
  APIClientTests.swift
```

## Adding a feature

1. Create `Sources/Features/<Name>/` with a `View`, an `@Observable @MainActor ViewModel`,
   and any DTO/`@Model` types.
2. Inject dependencies into the ViewModel through its `init` (see `PostListViewModel`),
   reading services from `@Environment(AppEnvironment.self)` and `@Environment(\.modelContext)`
   in the view.
3. Register any new `@Model` types in `ModelContainerFactory.schema`.
4. Add a unit test using a mock conforming to the service protocol (see `MockAPIClient`).

No changes to `project.yml` are needed for new files — sources are globbed from `Sources/`.
Just re-run `xcodegen generate` if you add files while Xcode is closed.

## Renaming for a new project

1. In `project.yml`, change `name`, the two `PRODUCT_BUNDLE_IDENTIFIER` values, and
   `PRODUCT_NAME`.
2. Rename the `@main` struct in `iOSBaseApp.swift` (and update the `type_name.excluded`
   entry in `.swiftlint.yml`).
3. Update the `iOSBase.xcodeproj/` entry in `.gitignore` and `@testable import iOSBase`
   in the test files.
4. Run `xcodegen generate`.
