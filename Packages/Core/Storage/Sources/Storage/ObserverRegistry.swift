//
//  ObserverRegistry.swift
//  Storage
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation

public actor ObserverRegistry {

    public struct Observer {

        let type: ObjectIdentifier
        let recompute: @Sendable () async -> Void

        public init(type: ObjectIdentifier, recompute: @escaping @Sendable () async -> Void) {
            self.type = type
            self.recompute = recompute
        }
    }

    public init() {}

    private var observers: [Int: Observer] = [:]
    private var nextID = 0

    public func add(_ observer: Observer) -> Int {
        nextID += 1
        observers[nextID] = observer
        return nextID
    }

    public func remove(_ id: Int) {
        observers[id] = nil
    }

    public func notify(type: ObjectIdentifier) async {
        for observer in observers.values where observer.type == type {
            await observer.recompute()
        }
    }
}

public func makeObservation<E: Storable>(
    registry: ObserverRegistry,
    type: ObjectIdentifier,
    fetch: @escaping @Sendable () async -> [E]
) -> AsyncStream<[E]> {
    AsyncStream { continuation in
        let task = Task {
            let recompute: @Sendable () async -> Void = { continuation.yield(await fetch()) }
            let id = await registry.add(.init(type: type, recompute: recompute))
            defer { Task { await registry.remove(id) } }

            continuation.yield(await fetch())
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: .max)
            }
        }
        continuation.onTermination = { _ in
            task.cancel()
        }
    }
}
