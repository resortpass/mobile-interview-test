//
//  Composition.swift
//  AppFeature
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import DesignSystem
import DesignSystemNuke
import Storage
import StorageFactory
import NetworkingGet
import Models
import SearchClient
import SearchClientLive
import HotelsClient
import HotelsClientLive
import HotelsRepository
import HotelsRepositoryLive
import SearchRepository
import SearchRepositoryLive

/// The composition root — builds the dependency graph once and hands each screen the
/// repository it needs (constructor injection). The single place that knows about Get,
/// SwiftData, and the base URL; swap any of them here and nothing downstream changes.
public struct Composition: Sendable {

    public let search: SearchRepository
    public let hotels: HotelsRepository

    public init() {
        let store = Composition.makeStore()

        guard let baseURL = URL(string: "https://staging-app.resortpass.com") else {
            // Unreachable for a valid literal, but no force-unwraps in production.
            search = .stub([])
            hotels = .stub()
            return
        }

        let transport = GetTransport.live(baseURL: baseURL)
        search = SearchRepository.live(client: .live(transport), store: store)
        hotels = HotelsRepository.live(client: .live(transport), store: store)
    }

    /// For previews/tests — inject stubbed repositories.
    public init(search: SearchRepository, hotels: HotelsRepository) {
        self.search = search
        self.hotels = hotels
    }

    /// Photos go through Nuke: memory and disk caching, coalesced requests, decoding off the main
    /// thread. Named here with the rest of the graph rather than reached for inside a view.
    public static func imageLoader() -> any ImageLoading {
        NukeImageLoader.live()
    }

    /// The factory picks the backend for the running OS — SwiftData where available,
    /// in-memory otherwise — so no caller can select one that isn't supported.
    static func makeStore() -> any Store {
        PersistentStore.live()
    }
}
