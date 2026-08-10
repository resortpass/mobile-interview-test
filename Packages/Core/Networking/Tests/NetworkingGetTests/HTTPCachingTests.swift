//
//  HTTPCachingTests.swift
//  NetworkingGetTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import XCTest
import Networking

@testable import NetworkingGet

final class HTTPCachingTests: XCTestCase {

    private struct Thing: Decodable, Sendable, Equatable {

        let id: Int
        let name: String
    }

    func testTransportRespectsETagCacheControlAndCookies() async throws {
        let body = Data(#"{"id":1,"name":"cached"}"#.utf8)
        let server = try await LocalHTTPServer.start { request in
            if request.headers["if-none-match"] == "\"v1\"" {
                return .init(status: 304)
            }
            return .init(
                status: 200,
                headers: [
                    "Content-Type": "application/json",
                    "ETag": "\"v1\"",
                    "Cache-Control": "no-cache",
                    "Set-Cookie": "session=abc; Path=/",
                ],
                body: body
            )
        }
        defer { server.stop() }

        let configuration = URLSessionConfiguration.ephemeral
        configuration.urlCache = URLCache(memoryCapacity: 2_000_000, diskCapacity: 0, directory: nil)
        configuration.requestCachePolicy = .useProtocolCachePolicy
        configuration.httpShouldSetCookies = true

        let baseURL = URL(string: "http://127.0.0.1:\(server.port)")!
        let transport = GetTransport.live(
            baseURL: baseURL,
            decodingLogger: .none,
            requestLogger: .none,
            sessionConfiguration: configuration
        )

        let first: Thing = try await transport.send(.init(path: "/thing"))
        let second: Thing = try await transport.send(.init(path: "/thing"))

        XCTAssertEqual(first, Thing(id: 1, name: "cached"))
        XCTAssertEqual(second, Thing(id: 1, name: "cached"), "304 → URLSession serves the cached body")

        let requests = server.receivedRequests
        XCTAssertEqual(requests.count, 2, "no-cache forces revalidation, so both reach the server")
        XCTAssertEqual(requests[1].headers["if-none-match"], "\"v1\"", "ETag respected → conditional GET")
        XCTAssertEqual(requests[1].headers["cookie"], "session=abc", "Set-Cookie respected → cookie re-sent")
    }
}
