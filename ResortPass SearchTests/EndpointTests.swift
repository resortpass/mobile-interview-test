import Foundation
import Testing
@testable import ResortPass_Search

struct EndpointTests {
    private let baseURL = URL(string: "https://example.com/api")!

    @Test func buildsGETRequestWithEscapedQuery() throws {
        let endpoint = Endpoint(
            path: "search/places/autocomplete",
            queryItems: [
                URLQueryItem(name: "terms", value: "New York"),
                URLQueryItem(name: "limit", value: "10"),
            ]
        )

        let request = try endpoint.urlRequest(baseURL: baseURL)

        #expect(request.httpMethod == "GET")
        #expect(request.url?.absoluteString
            == "https://example.com/api/search/places/autocomplete?terms=New%20York&limit=10")
        #expect(request.httpBody == nil)
        #expect(request.value(forHTTPHeaderField: "Accept") == "application/json")
    }

    @Test func escapesPlusSignsInQueryValues() throws {
        let endpoint = Endpoint(
            path: "search",
            queryItems: [URLQueryItem(name: "terms", value: "A+ Spa")]
        )

        let request = try endpoint.urlRequest(baseURL: baseURL)

        #expect(request.url?.absoluteString
            == "https://example.com/api/search?terms=A%2B%20Spa")
    }

    @Test func buildsPOSTRequestWithJSONBody() throws {
        let body = Data(#"{"limit":30}"#.utf8)
        let endpoint = Endpoint(path: "search/hotels", method: .post, body: body)

        let request = try endpoint.urlRequest(baseURL: baseURL)

        #expect(request.httpMethod == "POST")
        #expect(request.url?.absoluteString == "https://example.com/api/search/hotels")
        #expect(request.httpBody == body)
        #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
    }
}
