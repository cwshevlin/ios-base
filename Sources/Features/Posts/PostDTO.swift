import Foundation

/// The network-facing shape of a post, as returned by the API. Decoupled from the
/// SwiftData `@Model` (`Post`) via `makeModel()`.
struct PostDTO: Decodable, Equatable {
    let id: Int
    let title: String
    let body: String
}

extension PostDTO {
    func makeModel() -> Post {
        Post(id: id, title: title, body: body)
    }
}
