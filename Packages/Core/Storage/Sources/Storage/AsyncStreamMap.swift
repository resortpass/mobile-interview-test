//
//  AsyncStreamMap.swift
//  Storage
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation

public extension AsyncStream where Element: Sendable {

    /// Transforms each element, keeping the concrete `AsyncStream` type that observation APIs
    /// publish. Cancelling the consumer tears the upstream down through `onTermination`.
    func mapped<Mapped: Sendable>(_ transform: @escaping @Sendable (Element) -> Mapped) -> AsyncStream<Mapped> {
        AsyncStream<Mapped> { continuation in
            let task = Task {
                for await element in self {
                    continuation.yield(transform(element))
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in
                task.cancel()
            }
        }
    }
}
