import Testing
import Foundation
@testable import iOSBase

struct APIClientTests {
    @Test
    func endpointBuildsURLWithQueryItems() throws {
        let base = try #require(URL(string: "https://example.com"))
        let endpoint = Endpoint(path: "posts", queryItems: [URLQueryItem(name: "userId", value: "1")])

        let url = try #require(endpoint.url(relativeTo: base))

        #expect(url.absoluteString == "https://example.com/posts?userId=1")
    }

    @Test
    func postDTODecodesFromJSON() throws {
        let json = Data(#"{"id": 7, "title": "Hello", "body": "World"}"#.utf8)

        let dto = try JSONDecoder().decode(PostDTO.self, from: json)

        #expect(dto == PostDTO(id: 7, title: "Hello", body: "World"))
    }
}
