//
//  SearchModelTests.swift
//  SearchFeatureTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import XCTest
import os
import Models
import SearchRepository

@testable import SearchFeature

@MainActor
final class SearchModelTests: XCTestCase {

    func testTyping_searchesOnceTheFieldIsQuiet() async throws {
        let spy = SearchSpy(places: Fixtures.places)
        let model = SearchModel(repo: spy.repo, debounce: .milliseconds(100))

        model.type("miami")
        await settle()

        XCTAssertEqual(spy.terms, ["miami"])
        XCTAssertEqual(model.state, .results(Fixtures.places))
    }

    /// The requirement, stated as a test: keystrokes in quick succession produce **one** request,
    /// for the last thing typed. Without the cancel this asserts four.
    func testFastTyping_cancelsEveryRequestButTheLast() async throws {
        let spy = SearchSpy(places: Fixtures.places)
        let model = SearchModel(repo: spy.repo, debounce: .milliseconds(100))

        for terms in ["m", "mi", "mia", "miam"] {
            model.type(terms)
            try await Task.sleep(for: .milliseconds(20))
        }
        model.type("miami")
        await settle()

        XCTAssertEqual(spy.terms, ["miami"], "only the last keystroke reached the repository")
    }

    /// A slow search that is superseded must not overwrite the newer results when it finally lands.
    func testASupersededSearch_doesNotOverwriteNewerResults() async throws {
        let spy = SearchSpy(places: Fixtures.places, delayFirstCallBy: .milliseconds(250))
        let model = SearchModel(repo: spy.repo, debounce: .milliseconds(100))

        model.type("slow")
        try await Task.sleep(for: .milliseconds(150))
        model.type("miami")
        await settle(for: .milliseconds(500))

        XCTAssertEqual(model.state, .results(Fixtures.places))
        XCTAssertEqual(model.matchedTerms, "miami", "the stale response did not win")
    }

    func testClearingTheField_returnsToRecents_andCancelsTheSearch() async throws {
        let spy = SearchSpy(places: Fixtures.places)
        let model = SearchModel(repo: spy.repo, recents: [Fixtures.miami], debounce: .milliseconds(100))
        await settle(for: .milliseconds(50))

        model.type("miami")
        model.type("   ")
        await settle()

        XCTAssertEqual(model.state, .recents([Fixtures.miami]))
        XCTAssertEqual(spy.terms, [], "clearing the field cancelled the pending search")
    }

    func testNoMatches_showsTheEmptyState() async throws {
        let model = SearchModel(repo: SearchSpy(places: []).repo, debounce: .milliseconds(100))

        model.type("zzzz")
        await settle()

        XCTAssertEqual(model.state, .empty)
    }

    func testFailure_isClassifiedForThePresentationLayer() async throws {
        let cases: [(any Error, SearchModel.Failure)] = [
            (URLError(.notConnectedToInternet), .offline),
            (URLError(.timedOut), .timedOut),
            (URLError(.badServerResponse), .server),
            (DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "")), .server),
            (SampleError.boom, .unknown),
        ]

        for (thrown, expected) in cases {
            let model = SearchModel(repo: SearchSpy(failure: thrown).repo, debounce: .milliseconds(100))
            model.type("miami")
            await settle()

            XCTAssertEqual(model.state, .failed(expected), "\(thrown)")
        }
    }

    /// A cancelled request is not a failure the user should see — the next search is already going.
    func testCancellation_isNotReportedAsAFailure() async throws {
        let model = SearchModel(repo: SearchSpy(failure: URLError(.cancelled)).repo, debounce: .milliseconds(100))

        model.type("miami")
        await settle()

        XCTAssertEqual(model.state, .loading, "no error state for a request we cancelled ourselves")
    }

    /// Retry goes out immediately: the user has already waited through the debounce once.
    func testRetry_doesNotWaitOutTheDebounceAgain() async throws {
        let spy = SearchSpy(places: Fixtures.places)
        let model = SearchModel(repo: spy.repo, debounce: .milliseconds(100))
        model.query = "miami"

        model.retry()
        try await Task.sleep(for: .milliseconds(40))

        XCTAssertEqual(spy.terms, ["miami"], "the request went out well inside the debounce window")
    }

    func testSelecting_recordsTheRecentSearch() async throws {
        let spy = SearchSpy(places: Fixtures.places)
        let model = SearchModel(repo: spy.repo, debounce: .milliseconds(100))

        model.select(Fixtures.miami)
        try await Task.sleep(for: .milliseconds(100))

        XCTAssertEqual(spy.selected, [Fixtures.miami.id])
    }

    func testRecentsArrivingFromTheStore_areShownWhileTheFieldIsEmpty() async throws {
        let recents = AsyncStream<[Place]>.makeStream()
        let model = SearchModel(repo: SearchSpy(places: []).repo(recents: recents.stream), debounce: .milliseconds(100))

        recents.continuation.yield([Fixtures.miami])
        await settle(for: .milliseconds(80))

        XCTAssertEqual(model.state, .recents([Fixtures.miami]))
    }

    /// Waits past the debounce plus whatever the stubbed search takes.
    private func settle(for duration: Duration = .milliseconds(200)) async {
        try? await Task.sleep(for: duration)
    }
}

private enum SampleError: Error {

    case boom
}

private extension SearchModel {

    convenience init(repo: SearchRepository, recents: [Place], debounce: Duration) {
        self.init(repo: SearchRepository(
            search: repo.search,
            recordSelection: repo.recordSelection,
            recents: {
                AsyncStream {
                    $0.yield(recents)
                    $0.finish()
                }
            }
        ), debounce: debounce)
    }

    /// Mirrors what `.searchable` does: set the text, then tell the model it changed.
    func type(_ text: String) {
        query = text
        queryChanged()
    }
}

/// Records what the model asked for, so a test can assert on the requests rather than only on the
/// state they produced.
private final class SearchSpy: Sendable {

    private let requested = OSAllocatedUnfairLock(initialState: [String]())
    private let recorded = OSAllocatedUnfairLock(initialState: [Int]())
    private let calls = OSAllocatedUnfairLock(initialState: 0)

    private let places: [Place]
    private let failure: (any Error)?
    private let delayFirstCallBy: Duration?

    var terms: [String] { requested.withLock { $0 } }
    var selected: [Int] { recorded.withLock { $0 } }

    init(places: [Place] = [], failure: (any Error)? = nil, delayFirstCallBy: Duration? = nil) {
        self.places = places
        self.failure = failure
        self.delayFirstCallBy = delayFirstCallBy
    }

    var repo: SearchRepository {
        repo(recents: AsyncStream { $0.finish() })
    }

    func repo(recents: AsyncStream<[Place]>) -> SearchRepository {
        SearchRepository(
            search: { [self] terms in
                let call = calls.withLock { count in
                    count += 1
                    return count
                }
                if call == 1, let delayFirstCallBy {
                    try await Task.sleep(for: delayFirstCallBy)
                }
                try Task.checkCancellation()
                requested.withLock { $0.append(terms) }

                if let failure {
                    throw failure
                }
                return places
            },
            recordSelection: { [self] place in
                recorded.withLock { $0.append(place.id) }
            },
            recents: { recents }
        )
    }
}
