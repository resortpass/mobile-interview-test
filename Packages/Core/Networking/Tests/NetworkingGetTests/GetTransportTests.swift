//
//  GetTransportTests.swift
//  NetworkingGetTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import XCTest
import Foundation
import Networking
import NetworkingTestSupport
import ResilientDecoding

@testable import NetworkingGet

private struct Item: Decodable, Equatable, Sendable {

    let id: Int
    let name: String
}

private struct Page: Decodable, Sendable {

    @Resilient var items: [Item]
}

private func stub(
    _ path: String,
    method: Networking.Method = .get,
    query: [String: String] = [:],
    body: Data? = nil,
    json: String
) -> URLResponseBuilder {
    var request = URLRequestBuilder()
        .withURL("https://api.test\(path)")
        .withHTTPMethod(method)
        .withQuery(query)
    if let body {
        request = request.withBody(body)
    }
    return URLResponseBuilder(request: request).withJSONBody(json)
}

final class GetTransportTests: XCTestCase {

    func testFullPath_mapsRequest_andDecodesResiliently() async throws {
        let transport = StubTransport.responding { request in
            XCTAssertEqual(request.httpMethod, "POST")
            XCTAssertEqual(request.url?.path, "/items")
            return try URLResponseBuilder(request: URLRequestBuilder(request))
                .withJSONBody(#"{"items":[{"id":1,"name":"good"},{"id":"BAD","name":"bad"},{"id":3,"name":"good2"}]}"#)
                .cachedResponse()
        }

        let page = try await transport.send(Request<Page>(path: "/items", method: .post))
        XCTAssertEqual(page.items.map(\Item.name), ["good", "good2"])
    }

    func testStrictSurfacesDecodeFailure() async throws {
        let transport = try StubTransport.stubs(
            [stub("/items", json: #"{"items":[{"id":"BAD"}]}"#)],
            decodingStrategy: .strict
        )
        do {
            _ = try await transport.send(Request<Page>(path: "/items"))
            XCTFail("expected a decode error")
        } catch {}
    }

    func testStubsAreMatchedByPath() async throws {
        let transport = try StubTransport.stubs([
            stub("/places", json: #"{"items":[{"id":1,"name":"place"}]}"#),
            stub("/hotels", json: #"{"items":[{"id":2,"name":"hotel"}]}"#),
        ])

        let places = try await transport.send(Request<Page>(path: "/places"))
        let hotels = try await transport.send(Request<Page>(path: "/hotels"))

        XCTAssertEqual(places.items.map(\Item.name), ["place"])
        XCTAssertEqual(hotels.items.map(\Item.name), ["hotel"])
    }

    func testQueryIsPartOfRequestIdentity() async throws {
        let transport = try StubTransport.stubs([
            stub("/items", query: ["offset": "0"], json: #"{"items":[{"id":1,"name":"page1"}]}"#),
            stub("/items", query: ["offset": "30"], json: #"{"items":[{"id":2,"name":"page2"}]}"#),
        ])

        let first = try await transport.send(Request<Page>(path: "/items", query: ["offset": "0"]))
        let second = try await transport.send(Request<Page>(path: "/items", query: ["offset": "30"]))

        XCTAssertEqual(first.items.map(\Item.name), ["page1"])
        XCTAssertEqual(second.items.map(\Item.name), ["page2"])
    }

    func testBodyIsPartOfRequestIdentity() async throws {
        struct Payload: Encodable {

            let offset: Int
        }

        let transport = try StubTransport.stubs([
            stub(
                "/items",
                method: .post,
                body: try JSONEncoder().encode(Payload(offset: 0)),
                json: #"{"items":[{"id":1,"name":"page1"}]}"#
            ),
            stub(
                "/items",
                method: .post,
                body: try JSONEncoder().encode(Payload(offset: 30)),
                json: #"{"items":[{"id":2,"name":"page2"}]}"#
            ),
        ])

        let first = try await transport.send(Request<Page>(path: "/items", method: .post, body: Payload(offset: 0)))
        let second = try await transport.send(Request<Page>(path: "/items", method: .post, body: Payload(offset: 30)))

        XCTAssertEqual(first.items.map(\Item.name), ["page1"])
        XCTAssertEqual(second.items.map(\Item.name), ["page2"])
    }

    func testStubsMatchOnMethod() async throws {
        let transport = try StubTransport.stubs([
            stub("/items", method: .get, json: #"{"items":[{"id":1,"name":"read"}]}"#),
            stub("/items", method: .post, json: #"{"items":[{"id":2,"name":"write"}]}"#),
        ])

        let read = try await transport.send(Request<Page>(path: "/items"))
        let write = try await transport.send(Request<Page>(path: "/items", method: .post))

        XCTAssertEqual(read.items.map(\Item.name), ["read"])
        XCTAssertEqual(write.items.map(\Item.name), ["write"])
    }

    func testUnexpectedRequestReportsCallAndDeclaredStubs() async throws {
        let transport = try StubTransport.stubs([stub("/items", json: #"{"items":[]}"#)])
        do {
            _ = try await transport.send(Request<Page>(path: "/unknown", query: ["terms": "miami"]))
            XCTFail("expected an unmatched request to fail")
        } catch {
            let message = error.localizedDescription
            XCTAssertTrue(message.contains("Unexpected request"), message)
            XCTAssertTrue(message.contains("/unknown"), message)
            XCTAssertTrue(message.contains("terms=miami"), message)
            XCTAssertTrue(message.contains("Declared stubs"), message)
        }
    }

    func testStubsAreIsolatedFromEachOther() async throws {
        let a = try StubTransport.stubs([stub("/items", json: #"{"items":[{"id":1,"name":"A"}]}"#)])
        let b = try StubTransport.stubs([stub("/items", json: #"{"items":[{"id":2,"name":"B"}]}"#)])

        let fromA = try await a.send(Request<Page>(path: "/items"))
        let fromB = try await b.send(Request<Page>(path: "/items"))

        XCTAssertEqual(fromA.items.map(\Item.name), ["A"])
        XCTAssertEqual(fromB.items.map(\Item.name), ["B"])
    }

    func testServesRecordedExchanges() async throws {
        let transport = try StubTransport.recordings([
            """
            curl -v -X GET "https://api.test/items"

            HTTP/2 200
            content-type: application/json

            {"items":[{"id":9,"name":"recorded"}]}
            """,
        ])

        let page = try await transport.send(Request<Page>(path: "/items"))
        XCTAssertEqual(page.items.map(\Item.name), ["recorded"])
    }
}
