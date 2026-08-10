//
//  StoreFactories.swift
//  StorageFactory
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Storage
import StorageSwiftData
#if canImport(SwiftData)
import SwiftData

#endif

public extension PersistentStore {

    /// The store that keeps data between launches: SwiftData where the OS provides it,
    /// and in-memory below that, or if the container fails to open.
    static func live() -> any Store {
        #if canImport(SwiftData)
        if #available(iOS 17, macOS 14, *), let swiftData = try? SwiftDataStore.persistent() {
            return swiftData
        }
        #endif
        return InMemoryStore()
    }
}

public extension InMemoryStore {

    /// An ephemeral store for tests and previews. Uses SwiftData's in-memory container
    /// where available, so tests exercise the same backend the app runs on.
    static func live() -> any Store {
        #if canImport(SwiftData)
        if #available(iOS 17, macOS 14, *), let swiftData = try? SwiftDataStore.inMemory() {
            return swiftData
        }
        #endif
        return InMemoryStore()
    }
}
