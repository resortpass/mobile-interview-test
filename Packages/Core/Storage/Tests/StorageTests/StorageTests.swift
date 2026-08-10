//
//  StorageTests.swift
//  StorageTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import XCTest

@testable import Storage

private struct Widget: Storable, Hashable {

    let id: Int
    var name: String
}

private struct Gadget: Storable, Hashable {

    let id: Int
    var label: String
}

final class StorageContractTests: XCTestCase {

    private func inMemory() -> any Store { InMemoryStore() }

    func testSaveThenFetchList_inMemory() async throws { try await assertList(inMemory()) }

    func testElementByID_inMemory() async throws { try await assertElementByID(inMemory()) }

    func testUpsertAndDelete_inMemory() async throws { try await assertUpsertAndDelete(inMemory()) }

    func testDeleteByID_inMemory() async throws { try await assertDeleteByID(inMemory()) }

    func testTypesAreIsolated_inMemory() async throws { try await assertTypesIsolated(inMemory()) }

    func testObserve_emitsCurrentThenReemitsOnSave_inMemory() async throws { try await assertObserve(inMemory()) }

    func testRemoveAll_inMemory() async throws { try await assertRemoveAll(inMemory()) }

    private func assertRemoveAll(_ store: any Store) async throws {
        try await store.save([Widget(id: 1, name: "a")])
        try await store.save([Gadget(id: 1, label: "b")])

        try await store.removeAll()

        let widgets = try await store.fetch(Widget.self)
        let gadgets = try await store.fetch(Gadget.self)
        XCTAssertEqual(widgets, [], "every type is emptied, not just the last one written")
        XCTAssertEqual(gadgets, [])
    }

    private func assertList(_ store: any Store) async throws {
        let widgets = [Widget(id: 1, name: "a"), Widget(id: 2, name: "b"), Widget(id: 3, name: "c")]
        try await store.save(widgets)
        let fetched = try await store.fetch(Widget.self)
        XCTAssertEqual(Set(fetched), Set(widgets))
    }

    private func assertElementByID(_ store: any Store) async throws {
        try await store.save([Widget(id: 7, name: "seven"), Widget(id: 8, name: "eight")])
        let hit = try await store.element(Widget.self, id: 8)
        XCTAssertEqual(hit, Widget(id: 8, name: "eight"))
        let miss = try await store.element(Widget.self, id: 99)
        XCTAssertNil(miss)
    }

    private func assertUpsertAndDelete(_ store: any Store) async throws {
        try await store.save([Widget(id: 1, name: "old")])
        try await store.save([Widget(id: 1, name: "new")])
        let afterUpsert = try await store.fetch(Widget.self)
        XCTAssertEqual(afterUpsert, [Widget(id: 1, name: "new")])

        try await store.delete(Widget.self)
        let afterDelete = try await store.fetch(Widget.self)
        XCTAssertTrue(afterDelete.isEmpty)
    }

    private func assertDeleteByID(_ store: any Store) async throws {
        try await store.save([Widget(id: 1, name: "keep"), Widget(id: 2, name: "drop")])
        try await store.delete(Widget.self, id: 2)
        let remaining = try await store.fetch(Widget.self)
        XCTAssertEqual(remaining, [Widget(id: 1, name: "keep")])
    }

    func testObserveByID_inMemory() async throws { try await assertObserveByID(inMemory()) }

    private func assertObserveByID(_ store: any Store) async throws {
        try await store.save([Widget(id: 1, name: "a"), Widget(id: 2, name: "b")])
        var iterator = store.observe(Widget.self, id: 2).makeAsyncIterator()

        let first = await iterator.next()
        XCTAssertEqual(first ?? nil, Widget(id: 2, name: "b"))

        try await store.save([Widget(id: 2, name: "b2")])
        let updated = await iterator.next()
        XCTAssertEqual(updated ?? nil, Widget(id: 2, name: "b2"))
    }

    private func assertTypesIsolated(_ store: any Store) async throws {
        try await store.save([Widget(id: 1, name: "w")])
        try await store.save([Gadget(id: 1, label: "g")])
        let widgets = try await store.fetch(Widget.self)
        let gadgets = try await store.fetch(Gadget.self)
        XCTAssertEqual(widgets, [Widget(id: 1, name: "w")])
        XCTAssertEqual(gadgets, [Gadget(id: 1, label: "g")])
    }

    private func assertObserve(_ store: any Store) async throws {
        try await store.save([Widget(id: 1, name: "first")])

        var iterator = store.observe(Widget.self).makeAsyncIterator()

        let initial = await iterator.next()
        XCTAssertEqual(initial, [Widget(id: 1, name: "first")])

        try await store.save([Widget(id: 2, name: "second")])
        let afterSave = await iterator.next()
        XCTAssertEqual(Set(afterSave ?? []), [Widget(id: 1, name: "first"), Widget(id: 2, name: "second")])
    }

}
