//
//  URLRequestBuilderTests.swift
//  NetworkingTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import XCTest
import Foundation

@testable import Networking

final class URLRequestBuilderTests: XCTestCase {

    private let url = URL(string: "https://api.example.com/items") ?? URL(filePath: "/")

    func testBuildsFromParts() throws {
        let builder = try URLRequestBuilder()
            .withURL(url)
            .withHTTPMethod(.post)
            .withHeader("Authorization", "Bearer abc")
            .withJSONBody(["offset": 30])

        XCTAssertEqual(builder.url, url)
        XCTAssertEqual(builder.method, .post)
        XCTAssertEqual(builder.headers["Authorization"], "Bearer abc")
        XCTAssertEqual(builder.headers["Content-Type"], "application/json")
        XCTAssertEqual(builder.body, try JSONEncoder().encode(["offset": 30]))
    }

    func testMergesHeaders() {
        let builder = URLRequestBuilder()
            .withURL(url)
            .withHeaders(["A": "1", "B": "2"])
            .withHeader("B", "3")

        XCTAssertEqual(builder.headers, ["A": "1", "B": "3"])
    }

    func testDefaultsToGET() {
        XCTAssertEqual(URLRequestBuilder().withURL(url).method, .get)
    }

    func testThrowsWithoutAURL() {
        XCTAssertThrowsError(try URLRequestBuilder().withHTTPMethod(.post).cURL())
        XCTAssertThrowsError(try URLRequestBuilder().urlRequest())
    }

    func testWritesACommand() throws {
        let command = try URLRequestBuilder()
            .withURL("https://example.com/items?a=1")
            .withHTTPMethod(.post)
            .withHeaders(["Accept": "application/json", "X-Token": "abc"])
            .withBody(Data(#"{"id":1}"#.utf8))
            .cURL()

        XCTAssertTrue(command.hasPrefix("curl -v"), command)
        XCTAssertTrue(command.contains("-X POST"), command)
        XCTAssertTrue(command.contains(#"-H "Accept: application/json""#), command)
        XCTAssertTrue(command.contains(#""https://example.com/items?a=1""#), command)
    }

    func testSortsHeadersForStableOutput() throws {
        let command = try URLRequestBuilder().withURL(url).withHeaders(["Zeta": "1", "Alpha": "2"]).cURL()

        guard let alpha = command.range(of: "Alpha"), let zeta = command.range(of: "Zeta") else {
            return XCTFail("expected both headers: \(command)")
        }
        XCTAssertTrue(alpha.lowerBound < zeta.lowerBound, command)
    }

    func testEscapesQuotes() throws {
        let command = try URLRequestBuilder()
            .withURL(url)
            .withHeader("X-Quoted", #"say "hi""#)
            .withBody(Data(#"{"name":"a \"quoted\" value"}"#.utf8))
            .cURL()

        XCTAssertTrue(command.contains(#"say \"hi\""#), command)
        XCTAssertTrue(command.contains(#"\\\""#), command)
    }

    func testSummarisesABinaryBody() throws {
        let command = try URLRequestBuilder().withURL(url).withBody(Data([0xFF, 0xD8, 0x00])).cURL()
        XCTAssertTrue(command.contains(#"--data-binary "<3 bytes>""#), command)
    }

    func testReadsBackACommandItWrote() throws {
        let original = try URLRequestBuilder()
            .withURL("https://api.example.com/hotels?limit=30&a=1")
            .withHTTPMethod(.post)
            .withHeaders(["Content-Type": "application/json", "Authorization": "Bearer abc"])
            .withBody(Data(#"{"offset":30,"terms":"a \"quoted\" value"}"#.utf8))

        let parsed = try URLRequestBuilder(cURL: original.cURL())

        XCTAssertEqual(parsed, original)
    }

    func testReadsASingleLineCommand() throws {
        let parsed = try URLRequestBuilder(cURL: #"curl -X GET "https://api.example.com/items?a=1""#)

        XCTAssertEqual(parsed.url?.absoluteString, "https://api.example.com/items?a=1")
        XCTAssertEqual(parsed.method, .get)
    }

    func testThrowsReadingACommandWithoutAURL() {
        XCTAssertThrowsError(try URLRequestBuilder(cURL: "curl -X GET"))
    }

    func testConvertsToAndFromURLRequest() throws {
        let original = try URLRequestBuilder()
            .withURL(url)
            .withHTTPMethod(.post)
            .withHeader("Content-Type", "application/json")
            .withBody(Data(#"{"a":1}"#.utf8))

        XCTAssertEqual(URLRequestBuilder(try original.urlRequest()), original)
    }

    func testReadsAStreamedBody() {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBodyStream = InputStream(data: Data(#"{"streamed":true}"#.utf8))

        XCTAssertEqual(URLRequestBuilder(request).body, Data(#"{"streamed":true}"#.utf8))
    }

}
