//
//  HotelsClientLive.swift
//  HotelsClientLive
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import HotelsClient
import Models
import Networking

private enum HotelsResource {

    /// How many hotels one page of the listing holds.
    static let pageSize = 30

    static func search(place: Place, limit: Int = pageSize, offset: Int = 0) -> Request<HotelsPage> {
        Request(
            path: "/api/search/algolia_hotels_v7",
            method: .post,
            body: Body(
                location: .init(latitude: place.latitude, longitude: place.longitude),
                limit: limit,
                offset: offset
            )
        )
    }

    private struct Body: Encodable, Sendable {

        let location: Location
        let limit: Int
        let offset: Int

        struct Location: Encodable, Sendable {

            let latitude: Double
            let longitude: Double
        }
    }
}

public extension HotelsClient {

    static func live(_ transport: any Transport) -> HotelsClient {
        HotelsClient { place, offset in
            let page = try await transport.send(HotelsResource.search(place: place, offset: offset))
            return page.listing(for: place)
        }
    }
}
