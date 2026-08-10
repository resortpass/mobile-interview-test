//
//  Reconcile.swift
//  Repositories
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Models

/// Folds a freshly fetched page into the stored listing.
///
/// - offset 0 (refresh): if the fetched head matches what is stored, keep the stored
///   listing so a loaded second page survives; otherwise the ranking moved and the fresh
///   page replaces it, because the stale tail can no longer be trusted.
/// - offset N (load more): append.
func reconcile(existing: PlaceHotels?, fresh: PlaceHotels, offset: Int) -> PlaceHotels {
    guard offset > 0 else {
        if let existing, Array(existing.hotels.prefix(fresh.hotels.count)) == fresh.hotels {
            return PlaceHotels(
                place: fresh.place,
                hotels: existing.hotels,
                total: fresh.total,
                currency: fresh.currency
            )
        }
        return fresh
    }

    var hotels = existing?.hotels ?? []
    hotels.append(contentsOf: fresh.hotels)
    return PlaceHotels(place: fresh.place, hotels: hotels, total: fresh.total, currency: fresh.currency)
}
