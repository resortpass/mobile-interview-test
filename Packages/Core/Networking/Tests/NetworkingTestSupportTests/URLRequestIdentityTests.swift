//
//  URLRequestIdentityTests.swift
//  NetworkingTestSupportTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import XCTest
import Foundation
import Networking

@testable import NetworkingTestSupport

final class URLRequestIdentityTests: XCTestCase {

    private let url = URL(string: "https://api.example.com/items") ?? URL(filePath: "/")

    func testIdentityExcludesHostAndHeaders() throws {
        let builder = URLRequestBuilder()
            .withURL("https://stub-1234.example.com/api/items")
            .withHeader("Auth", "secret")

        XCTAssertEqual(try builder.identity(), #"curl -X GET "/api/items""#)
    }

    func testIdentityIgnoresQueryAndJSONKeyOrder() throws {
        let first = URLRequestBuilder().withURL("https://x/items?b=2&a=1")
        let second = URLRequestBuilder().withURL("https://x/items?a=1&b=2")
        XCTAssertEqual(try first.identity(), try second.identity())

        let post = URLRequestBuilder().withURL("https://x/i").withHTTPMethod(.post)
        XCTAssertEqual(
            try post.withBody(Data(#"{"b":2,"a":1}"#.utf8)).identity(),
            try post.withBody(Data(#"{"a":1,"b":2}"#.utf8)).identity()
        )
    }

    func testIdentityDistinguishesBodiesMethodsAndPaths() throws {
        let post = URLRequestBuilder().withURL("https://x/i").withHTTPMethod(.post)

        XCTAssertNotEqual(
            try post.withBody(Data(#"{"offset":0}"#.utf8)).identity(),
            try post.withBody(Data(#"{"offset":30}"#.utf8)).identity()
        )
        XCTAssertNotEqual(try post.identity(), try URLRequestBuilder().withURL("https://x/i").identity())
        XCTAssertNotEqual(
            try URLRequestBuilder().withURL("https://x/i").identity(),
            try URLRequestBuilder().withURL("https://x/other").identity()
        )
    }

    func testIdentitySurvivesTheRoundTrip() throws {
        let original = try URLRequestBuilder()
            .withURL("https://x/items?b=2&a=1")
            .withHTTPMethod(.post)
            .withBody(Data(#"{"o":0}"#.utf8))

        XCTAssertEqual(try URLRequestBuilder(cURL: original.cURL()).identity(), try original.identity())
    }

    func testAppendsQueryItems() throws {
        let builder = URLRequestBuilder().withURL(url).withQuery(["terms": "miami", "limit": "10"])
        XCTAssertEqual(try builder.identity(), #"curl -X GET "/items?limit=10&terms=miami""#)
    }

    func testURLRequestConvenience() {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        XCTAssertTrue(request.cURL.contains("-X POST"), request.cURL)
        XCTAssertEqual(request.identity, #"curl -X POST "/items""#)
    }
}
