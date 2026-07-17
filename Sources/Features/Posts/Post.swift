import Foundation
import SwiftData

/// The persisted representation of a post. Kept separate from the network `PostDTO`
/// so the storage schema and the API shape can evolve independently.
@Model
final class Post {
    @Attribute(.unique) var id: Int
    var title: String
    var body: String

    init(id: Int, title: String, body: String) {
        self.id = id
        self.title = title
        self.body = body
    }
}
