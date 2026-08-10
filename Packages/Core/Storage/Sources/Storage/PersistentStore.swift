//
//  PersistentStore.swift
//  Storage
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation

/// Names the store that survives launches, the way `InMemoryStore` names the one that does not.
/// Callers ask it for `live()`, which picks the backend: SwiftData where the OS provides it, and
/// in-memory below that — so on iOS 16 the cache is correct but cold on every launch.
///
/// This type is meant to hold a **Core Data** backend, the one thing that would make the name true
/// on iOS 16 as well. It is deliberately left **unimplemented and out of scope** here (see
/// `README.md`): the seam is what makes it a contained change, and writing it is not what this
/// exercise is about.
///
/// Caseless, so it cannot be instantiated. The conformance says what this type is *for*, and every
/// member traps until it is written.
public enum PersistentStore: Store {

    public func save<E: Storable>(_ elements: [E]) async throws {
        unavailable()
    }

    public func fetch<E: Storable>(_ type: E.Type) async throws -> [E] {
        unavailable()
    }

    public func element<E: Storable>(_ type: E.Type, id: E.ID) async throws -> E? where E.ID: Sendable {
        unavailable()
    }

    public func observe<E: Storable>(_ type: E.Type) -> AsyncStream<[E]> {
        unavailable()
    }

    public func delete<E: Storable>(_ type: E.Type, id: E.ID) async throws where E.ID: Sendable {
        unavailable()
    }

    public func delete<E: Storable>(_ type: E.Type) async throws {
        unavailable()
    }

    public func removeAll() async throws {
        unavailable()
    }

    private func unavailable() -> Never {
        fatalError("PersistentStore is unimplemented — its Core Data backend is out of scope. Use PersistentStore.live().")
    }
}
