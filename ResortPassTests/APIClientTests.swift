import Foundation
import Testing
@testable import ResortPass

/// Transport-layer tests using a `URLProtocol` stub — no network involved.
///
/// `.serialized` because the stub's handler is process-global state.
@Suite(.serialized)
struct APIClientTests {
    private nonisolated static func makeClient() -> URLSessionAPIClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return URLSessionAPIClient(
            environment: APIEnvironment(baseURL: URL(string: "https://example.com/api")!),
            session: URLSession(configuration: configuration)
        )
    }

    private struct Payload: Codable, Equatable {
        let id: Int
        let fullName: String
    }

    @Test func decodesSuccessfulResponseWithSnakeCaseKeys() async throws {
        StubURLProtocol.handler = { request in
            (200, Data(#"{"id": 1, "full_name": "Newport Beach"}"#.utf8))
        }

        let payload: Payload = try await Self.makeClient().send(Endpoint(path: "test"))
        #expect(payload == Payload(id: 1, fullName: "Newport Beach"))
    }

    @Test func buildsURLFromPathAndQueryItems() async throws {
        StubURLProtocol.handler = { request in
            #expect(request.url?.absoluteString == "https://example.com/api/search/places/autocomplete?terms=new%20york&limit=10&offset=0")
            #expect(request.httpMethod == "GET")
            return (200, Data("[]".utf8))
        }

        let _: LossyArray<PlaceDTO> = try await Self.makeClient().send(
            Endpoint(
                path: "search/places/autocomplete",
                queryItems: [
                    URLQueryItem(name: "terms", value: "new york"),
                    URLQueryItem(name: "limit", value: "10"),
                    URLQueryItem(name: "offset", value: "0"),
                ]
            )
        )
    }

    @Test func serverErrorsMapToAPIErrorServer() async throws {
        StubURLProtocol.handler = { _ in (503, Data()) }

        await #expect(throws: APIError.self) {
            let _: Payload = try await Self.makeClient().send(Endpoint(path: "test"))
        }
    }

    @Test func malformedJSONMapsToAPIErrorDecoding() async throws {
        StubURLProtocol.handler = { _ in (200, Data("not json".utf8)) }

        do {
            let _: Payload = try await Self.makeClient().send(Endpoint(path: "test"))
            Issue.record("Expected a decoding error")
        } catch let error as APIError {
            guard case .decoding = error else {
                Issue.record("Expected .decoding, got \(error)")
                return
            }
        }
    }

    @Test func postEndpointEncodesJSONBodyWithSnakeCaseKeys() throws {
        let endpoint = try Endpoint.post("search", json: Payload(id: 7, fullName: "TWA"))

        let body = try #require(endpoint.body)
        let decoded = try JSONSerialization.jsonObject(with: body) as? [String: Any]
        #expect(decoded?["full_name"] as? String == "TWA")
        #expect(decoded?["id"] as? Int == 7)
        #expect(endpoint.method == .post)
    }
}

/// Minimal `URLProtocol` stub: each test sets `handler` to script the response.
final class StubURLProtocol: URLProtocol {
    nonisolated(unsafe) static var handler: (@Sendable (URLRequest) throws -> (Int, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let handler = Self.handler else {
            client?.urlProtocol(self, didFailWithError: URLError(.unsupportedURL))
            return
        }
        do {
            let (statusCode, data) = try handler(request)
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: statusCode,
                httpVersion: nil,
                headerFields: nil
            )!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}
