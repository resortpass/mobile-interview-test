//
//  URLResponseBuilderTests.swift
//  NetworkingTestSupportTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import XCTest
import Foundation
import Networking

@testable import NetworkingTestSupport

final class URLResponseBuilderTests: XCTestCase {

    private let url = URL(string: "https://api.example.com/items") ?? URL(filePath: "/")

    private var request: URLRequestBuilder {
        URLRequestBuilder().withURL(url)
    }

    func testBuildsFromParts() throws {
        let builder = URLResponseBuilder(request: request)
            .withStatus(201)
            .withHeader("ETag", #""v1""#)
            .withJSONBody(#"{"total":7}"#)

        XCTAssertEqual(builder.status, 201)
        XCTAssertEqual(builder.headers["ETag"], #""v1""#)
        XCTAssertEqual(builder.headers["Content-Type"], "application/json")
        XCTAssertEqual(String(decoding: builder.body, as: UTF8.self), #"{"total":7}"#)
        XCTAssertEqual(builder.request.url, url)
    }

    func testWritesCURLText() throws {
        let text = try URLResponseBuilder(request: request).withStatus(304).cURL()
        XCTAssertTrue(text.hasPrefix("HTTP/1.1 304"), text)
    }

    func testConvertsToACachedResponse() throws {
        let cached = try URLResponseBuilder(request: request)
            .withStatus(200)
            .withJSONBody(#"{"a":1}"#)
            .cachedResponse()

        let response = try XCTUnwrap(cached.response as? HTTPURLResponse)
        XCTAssertEqual(response.statusCode, 200)
        XCTAssertEqual(response.url, url, "the response answers the request's URL")
        XCTAssertEqual(response.value(forHTTPHeaderField: "Content-Type"), "application/json")
        XCTAssertEqual(String(decoding: cached.data, as: UTF8.self), #"{"a":1}"#)
    }

    func testThrowsWhenTheRequestHasNoURL() {
        XCTAssertThrowsError(try URLResponseBuilder(request: URLRequestBuilder()).cachedResponse())
    }

    func testReadsStatusHeadersAndBody() throws {
        let builder = try URLResponseBuilder(
            cURLRequest: #"curl -X GET "https://api.example.com/items""#,
            cURLResponse: """
            HTTP/1.1 200 OK
            Content-Type: application/json
            ETag: "v1"

            {"items":[1,2]}
            """
        )

        XCTAssertEqual(builder.status, 200)
        XCTAssertEqual(builder.headers["ETag"], #""v1""#)
        XCTAssertEqual(String(decoding: builder.body, as: UTF8.self), #"{"items":[1,2]}"#)
        XCTAssertEqual(builder.request.url, url)
    }

    func testReadsAResponseWithoutABody() throws {
        let builder = try URLResponseBuilder(
            cURLRequest: #"curl "https://api.example.com/items""#,
            cURLResponse: "HTTP/1.1 304 Not Modified\nETag: \"v1\""
        )

        XCTAssertEqual(builder.status, 304)
        XCTAssertTrue(builder.body.isEmpty)
    }

    func testAcceptsCRLFAndKeepsBlankLinesInTheBody() throws {
        let crlf = try URLResponseBuilder(
            cURLRequest: #"curl "https://x/y""#,
            cURLResponse: "HTTP/1.1 201 Created\r\nLocation: /items/1\r\n\r\nbody"
        )
        XCTAssertEqual(crlf.headers["Location"], "/items/1")
        XCTAssertEqual(String(decoding: crlf.body, as: UTF8.self), "body")

        let blanks = try URLResponseBuilder(
            cURLRequest: #"curl "https://x/y""#,
            cURLResponse: "HTTP/1.1 200 OK\n\nfirst\n\nsecond"
        )
        XCTAssertEqual(String(decoding: blanks.body, as: UTF8.self), "first\n\nsecond")
    }

    func testReadsARealCapture() throws {
        let builder = try URLResponseBuilder(cURLExchange: """
        curl -v -X GET "https://staging-app.resortpass.com/api/search/places/autocomplete?terms=miami"

        HTTP/2 200
        content-type: application/json; charset=utf-8
        x-frame-options: SAMEORIGIN
        x-frame-options: SAMEORIGIN
        cache-control: max-age=0, private, must-revalidate

        [{"id":14,"name":"Miami, Florida"}]
        """)

        XCTAssertEqual(builder.status, 200)
        XCTAssertEqual(builder.headers["content-type"], "application/json; charset=utf-8")
        XCTAssertEqual(builder.request.url?.path, "/api/search/places/autocomplete")
        XCTAssertTrue(String(decoding: builder.body, as: UTF8.self).contains("Miami, Florida"))
    }

    func testRejectsMalformedText() {
        let command = #"curl "https://x/y""#
        XCTAssertThrowsError(try URLResponseBuilder(cURLRequest: command, cURLResponse: ""))
        XCTAssertThrowsError(try URLResponseBuilder(cURLRequest: command, cURLResponse: "NOT-HTTP\n\nbody"))
        XCTAssertThrowsError(
            try URLResponseBuilder(cURLRequest: command, cURLResponse: "HTTP/1.1 200 OK\nnot-a-header\n\nbody")
        )
    }

    func testReadsFoundationObjects() throws {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        let response = try XCTUnwrap(
            HTTPURLResponse(url: url, statusCode: 201, httpVersion: "HTTP/1.1", headerFields: ["A": "b"])
        )

        let builder = URLResponseBuilder(request: request, response: response, body: Data("x".utf8))

        XCTAssertEqual(builder.status, 201)
        XCTAssertEqual(builder.request.method, .post)
        XCTAssertEqual(String(decoding: builder.body, as: UTF8.self), "x")
    }

    func testReadsACachedResponse() throws {
        let response = try XCTUnwrap(
            HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: [:])
        )
        let cached = CachedURLResponse(response: response, data: Data("y".utf8))

        let builder = try URLResponseBuilder(cached)

        XCTAssertEqual(builder.request.url, url)
        XCTAssertEqual(String(decoding: builder.body, as: UTF8.self), "y")
    }

    func testWritesAnExchangeThatReadsBack() throws {
        let original = try URLResponseBuilder(
            request: request.withHTTPMethod(.post).withBody(Data(#"{"offset":30}"#.utf8))
        )
        .withStatus(200)
        .withJSONBody(#"{"total":7}"#)

        let reparsed = try URLResponseBuilder(cURLExchange: original.exchange())

        XCTAssertEqual(try reparsed.request.identity(), try original.request.identity())
        XCTAssertEqual(reparsed.status, original.status)
        XCTAssertEqual(reparsed.body, original.body)
    }

    func testHTTPURLResponseConvenience() throws {
        let response = try XCTUnwrap(
            HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: ["ETag": #""v1""#])
        )

        let text = response.cURL(body: Data(#"{"a":1}"#.utf8))

        XCTAssertTrue(text.hasPrefix("HTTP/1.1 200"), text)
        XCTAssertTrue(text.contains(#"{"a":1}"#), text)
    }
}
