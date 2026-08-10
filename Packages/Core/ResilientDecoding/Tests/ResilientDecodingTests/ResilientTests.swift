//
//  ResilientTests.swift
//  ResilientDecodingTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import ResilientDecoding
import XCTest
import os

@testable import ResilientDecoding

private struct Item: Decodable, Equatable, Sendable { let id: Int; let name: String }
private struct Page: Decodable, Sendable { @Resilient var items: [Item] }

private struct Product: Decodable, Equatable, Sendable { let price: Double }
private struct Deal: Decodable, Equatable, Sendable { let id: Int; let product: Product }
private struct Deals: Decodable, Sendable { @Resilient var deals: [Deal] }

/// Collects drops/replaces so a test can pinpoint exactly which element (by index +
/// coding path) was malformed.
private final class DropLog: Sendable {

    private let state = OSAllocatedUnfairLock(initialState: (indices: [Int](), paths: [[String]]()))

    var logger: DecodingLogger {
        DecodingLogger { event in
            self.state.withLock { $0.indices.append(event.failure.index); $0.paths.append(event.failure.path) }
        }
    }

    var indices: [Int] { state.withLock { $0.indices } }
    var paths: [[String]] { state.withLock { $0.paths } }
}

final class ResilientTests: XCTestCase {

    private func decode<T: Decodable>(_ type: T.Type, _ json: String,
                                      strategy: DecodingStrategy, logger: DecodingLogger = .none) throws -> T {
        let decoder = JSONDecoder()
        decoder.userInfo[.decodingStrategy] = strategy
        decoder.userInfo[.decodingLogger] = logger
        return try decoder.decode(type, from: Data(json.utf8))
    }

    func testStrictFailsOnAnyMalformedElement() {
        XCTAssertThrowsError(
            try decode(Page.self, #"{"items":[{"id":1,"name":"ok"},{"id":"BAD","name":"x"}]}"#, strategy: .strict)
        )
    }

    /// Malformed at FIRST / MIDDLE / LAST, each named for its fault; the log pinpoints them.
    func testDropMalformed_atDifferentPositions_isIdentifiable() throws {
        let json = #"""
        {"items":[
          {"id":"BAD","name":"bad-first-wrong-type"},
          {"id":1,"name":"good-a"},
          {"name":"bad-middle-missing-id"},
          {"id":2,"name":"good-b"},
          {"id":"BAD","name":"bad-last-wrong-type"}
        ]}
        """#
        let log = DropLog()
        let page = try decode(Page.self, json, strategy: .dropMalformed, logger: log.logger)

        XCTAssertEqual(page.items.map(\.name), ["good-a", "good-b"])   // only the good ones survive
        XCTAssertEqual(log.indices, [0, 2, 4])                          // dropped positions: first, middle, last
        XCTAssertEqual(log.paths, [["id"], [], ["id"]])                 // wrong-type→"id", missing→root
    }

    /// A NESTED fault (`product.price` wrong type) is fixed in realtime and kept.
    func testReplace_fixesNestedField_inRealtime() throws {
        let json = #"{"deals":[{"id":1,"product":{"price":10}},{"id":2,"product":{"price":"oops"}},{"id":3,"product":{"price":5}}]}"#
        let strategy = DecodingStrategy.resilient { failure in
            failure.path.contains("price")
                ? .replace(failure.element.setting(["product", "price"], to: .double(0)))   // fix
                : .drop
        }
        let deals = try decode(Deals.self, json, strategy: strategy)
        XCTAssertEqual(deals.deals.map(\.id), [1, 2, 3])               // deal 2 kept…
        XCTAssertEqual(deals.deals[1].product.price, 0)               // …because it was fixed
    }

    /// Proves snake_case keys map through the Resilient capture path — so models are
    /// camelCase with no `CodingKeys`, decoded via `JSONDecoder.networking`.
    func testConvertFromSnakeCase_survivesResilientCapture() throws {
        struct Snaky: Decodable, Equatable, Sendable { let id: Int; let cityName: String }
        struct SnakyPage: Decodable, Sendable { @Resilient var items: [Snaky] }
        let json = #"{"items":[{"id":1,"city_name":"NYC"},{"id":"BAD"},{"id":3,"city_name":"LA"}]}"#
        let page = try JSONDecoder.networking(strategy: .dropMalformed).decode(SnakyPage.self, from: Data(json.utf8))
        XCTAssertEqual(page.items.map(\.cityName), ["NYC", "LA"])   // city_name → cityName, BAD dropped
    }

    func testTopLevelResilient_actsAsCollection() throws {
        let json = #"[{"id":1,"name":"good"},{"id":"BAD","name":"bad"}]"#
        let list = try decode(Resilient<Item>.self, json, strategy: .dropMalformed)
        XCTAssertEqual(Array(list).map(\.name), ["good"])              // Resilient<Item> IS a collection
        XCTAssertEqual(list.count, 1)
    }
}
