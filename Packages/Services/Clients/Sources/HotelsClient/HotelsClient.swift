//
//  HotelsClient.swift
//  HotelsClient
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Models

/// Screen 2 — the hotels listed at a place. Feature-facing closure client.
public struct HotelsClient: Sendable {

    public enum Error: Swift.Error, Sendable {

        case unimplemented
    }

    public var hotels: @Sendable (_ place: Place, _ offset: Int) async throws -> PlaceHotels

    public init(hotels: @escaping @Sendable (_ place: Place, _ offset: Int) async throws -> PlaceHotels) {
        self.hotels = hotels
    }

    /// Preview/test double — no transport, no network.
    public static func stub(_ listing: PlaceHotels) -> HotelsClient {
        HotelsClient { _, _ in
            listing
        }
    }

    public static let failing = HotelsClient { _, _ in
        throw Error.unimplemented
    }
}
