//
//  Store.swift
//  Storage
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation

/// Persistence of domain value types; a backend maps them to its own models internally.
public protocol Store: Sendable {

    func save<E: Storable>(_ elements: [E]) async throws

    func fetch<E: Storable>(_ type: E.Type) async throws -> [E]

    func element<E: Storable>(_ type: E.Type, id: E.ID) async throws -> E? where E.ID: Sendable

    func observe<E: Storable>(_ type: E.Type) -> AsyncStream<[E]>

    func delete<E: Storable>(_ type: E.Type, id: E.ID) async throws where E.ID: Sendable

    func delete<E: Storable>(_ type: E.Type) async throws

    func removeAll() async throws
}

public extension Store {

    func observe<E: Storable>(_ type: E.Type, id: E.ID) -> AsyncStream<E?> where E.ID: Sendable {
        observe(type).mapped { elements in
            elements.first { $0.id == id }
        }
    }
}
