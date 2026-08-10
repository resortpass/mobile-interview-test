//
//  HotelsModel.swift
//  DetailsFeature
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Models
import HotelsRepository

/// Screen 2 view model. Observes the store-backed listing for the selected place (cached
/// first, then live), triggers the initial fetch, and loads more on scroll. Unidirectional:
/// the observation drives `state`; user intents call `refresh` / `loadMore`.
@MainActor
final class HotelsModel: ObservableObject {

    enum State: Equatable {

        case loading
        case loaded(PlaceHotels)
        case empty
        case failed(Failure)
    }

    /// Why the listing could not be loaded. The model classifies; the view words it.
    enum Failure: Equatable {

        case offline
        case timedOut
        case server
        case unknown

        init(_ error: any Swift.Error) {
            switch (error as? URLError)?.code {
            case .notConnectedToInternet, .dataNotAllowed, .networkConnectionLost:
                self = .offline
            case .timedOut:
                self = .timedOut
            case .badServerResponse, .cannotParseResponse, .resourceUnavailable:
                self = .server
            case .some, .none:
                self = error is DecodingError ? .server : .unknown
            }
        }
    }

    @Published private(set) var state: State = .loading
    @Published private(set) var isLoadingMore = false

    private let place: Place
    private let repo: HotelsRepository
    private var observeTask: Task<Void, Never>?
    private var latest: PlaceHotels?
    private var didFetch = false

    init(place: Place, repo: HotelsRepository) {
        self.place = place
        self.repo = repo
    }

    func onAppear() {
        guard observeTask == nil else {
            return
        }
        observeTask = Task { [weak self] in
            guard let self else {
                return
            }
            for await listing in repo.observe(place) {
                self.latest = listing
                self.resolve()
            }
        }
        Task { await initialLoad() }
    }

    func retry() {
        state = .loading
        didFetch = false
        Task { await initialLoad() }
    }

    func loadMore() {
        guard case let .loaded(listing) = state, listing.hasMore, !isLoadingMore else {
            return
        }
        isLoadingMore = true
        let repo = self.repo
        let place = self.place
        Task { [weak self] in
            defer { self?.isLoadingMore = false }
            try? await repo.loadNextPage(place)
        }
    }

    private func initialLoad() async {
        do {
            try await repo.refresh(place)
            didFetch = true
            resolve()
        } catch {
            state = .failed(Failure(error))
        }
    }

    /// Re-derive state from the latest listing + whether the initial fetch has finished —
    /// order-independent, so the observe emission and the fetch completion can't race.
    private func resolve() {
        if let latest, !latest.hotels.isEmpty {
            state = .loaded(latest)
        } else if didFetch {
            state = .empty
        }
    }
}
