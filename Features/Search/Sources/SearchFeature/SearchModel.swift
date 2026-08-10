//
//  SearchModel.swift
//  SearchFeature
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Models
import SearchRepository

/// Screen 1's view model. Unidirectional: `query` in, `state` out. Debounces, cancels the search
/// in flight before starting another, and falls back to recent searches whenever the field is empty.
@MainActor
final class SearchModel: ObservableObject {

    /// What the screen is showing. Every case is `Equatable` so a test can assert on it directly.
    enum State: Equatable {

        case recents([Place])
        case loading
        case results([Place])
        case empty
        case failed(Failure)
    }

    /// Why a search did not produce results. Deliberately not a message: the model classifies,
    /// the view words it, so wording stays localisable and the state stays comparable.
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

    /// How long the field has to be quiet before a search goes out. From the brief; injectable so
    /// tests can prove the behaviour without waiting half a second per keystroke.
    static let defaultDebounce = Duration.milliseconds(500)

    @Published private(set) var state: State = .recents([])
    @Published var query: String = ""

    /// The terms the current results were fetched for, which is what the rows emphasise — not
    /// `query`, which has usually moved on by the time the results land.
    @Published private(set) var matchedTerms: String = ""

    private let repo: SearchRepository
    private let debounce: Duration
    private var latestRecents: [Place] = []
    private var searchTask: Task<Void, Never>?
    private var recentsTask: Task<Void, Never>?

    init(repo: SearchRepository, debounce: Duration = SearchModel.defaultDebounce) {
        self.repo = repo
        self.debounce = debounce
        recentsTask = Task { [weak self] in
            for await places in repo.recents() {
                guard let self else {
                    return
                }
                self.latestRecents = places
                if self.terms.isEmpty {
                    self.state = .recents(places)
                }
            }
        }
    }

    deinit {
        searchTask?.cancel()
        recentsTask?.cancel()
    }

    /// Called on every keystroke. Cancels whatever was in flight, then waits out the debounce —
    /// so a fast typist produces one request, for the last thing they typed.
    func queryChanged() {
        searchTask?.cancel()

        guard !terms.isEmpty else {
            state = .recents(latestRecents)
            return
        }
        searchTask = Task { [weak self, terms, debounce] in
            try? await Task.sleep(for: debounce)

            guard let self, !Task.isCancelled else {
                return
            }
            await self.search(terms)
        }
    }

    /// Retry after a failure. Goes straight out — the user has already waited.
    func retry() {
        searchTask?.cancel()

        guard !terms.isEmpty else {
            state = .recents(latestRecents)
            return
        }
        searchTask = Task { [weak self, terms] in
            await self?.search(terms)
        }
    }

    /// The user picked a place: record it as a recent search before the app navigates away.
    func select(_ place: Place) {
        Task { [repo] in
            try? await repo.recordSelection(place)
        }
    }

    private func search(_ terms: String) async {
        state = .loading
        do {
            let places = try await repo.search(terms)

            guard !Task.isCancelled else {
                return
            }
            matchedTerms = terms
            state = places.isEmpty ? .empty : .results(places)
        } catch {
            // A superseded search is not a failure to report — the next one is already running.
            guard !Task.isCancelled, !error.isCancellation else {
                return
            }
            state = .failed(Failure(error))
        }
    }

    private var terms: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

private extension Swift.Error {

    /// Cancellation arrives as `CancellationError` from a task and as `URLError.cancelled` from
    /// the session that was carrying the request; both mean the same thing here.
    var isCancellation: Bool {
        self is CancellationError || (self as? URLError)?.code == .cancelled
    }
}
