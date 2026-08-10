//
//  InMemoryStore.swift
//  Storage
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation

public actor InMemoryStore: Store {

    private var buckets: [ObjectIdentifier: [String: Data]] = [:]
    private let observers = ObserverRegistry()
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init() {}

    public func save<E: Storable>(_ elements: [E]) async throws {
        var bucket = buckets[ObjectIdentifier(E.self)] ?? [:]
        for element in elements {
            bucket[String(describing: element.id)] = try encoder.encode(element)
        }
        buckets[ObjectIdentifier(E.self)] = bucket
        await observers.notify(type: ObjectIdentifier(E.self))
    }

    public func fetch<E: Storable>(_ type: E.Type) async throws -> [E] {
        guard let bucket = buckets[ObjectIdentifier(E.self)] else {
            return []
        }
        return try bucket.values.map { try decoder.decode(E.self, from: $0) }
    }

    public func element<E: Storable>(_ type: E.Type, id: E.ID) async throws -> E? where E.ID: Sendable {
        guard let data = buckets[ObjectIdentifier(E.self)]?[String(describing: id)] else {
            return nil
        }
        return try decoder.decode(E.self, from: data)
    }

    public nonisolated func observe<E: Storable>(_ type: E.Type) -> AsyncStream<[E]> {
        makeObservation(registry: observers, type: ObjectIdentifier(E.self)) { [weak self] in
            guard let self else {
                return []
            }
            return (try? await self.fetch(type)) ?? []
        }
    }

    public func delete<E: Storable>(_ type: E.Type, id: E.ID) async throws where E.ID: Sendable {
        buckets[ObjectIdentifier(E.self)]?[String(describing: id)] = nil
        await observers.notify(type: ObjectIdentifier(E.self))
    }

    public func delete<E: Storable>(_ type: E.Type) async throws {
        buckets[ObjectIdentifier(E.self)] = nil
        await observers.notify(type: ObjectIdentifier(E.self))
    }

    public func removeAll() async throws {
        let types = Array(buckets.keys)
        buckets.removeAll()
        for type in types {
            await observers.notify(type: type)
        }
    }
}
