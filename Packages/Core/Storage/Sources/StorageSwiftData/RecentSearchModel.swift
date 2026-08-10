//
//  RecentSearchModel.swift
//  StorageSwiftData
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Models
#if canImport(SwiftData)
import SwiftData

/// One entry in the recent searches list. The place is shared with listings, so removing
/// a recent search nullifies the link rather than deleting the place.
@available(iOS 17, macOS 14, *)
@Model
final class RecentSearchModel {

    /// Artificial: SwiftData does not preserve the order of a to-many relationship, and
    /// here the order *is* the recency, so it is kept explicitly and restored on read.
    var position: Int

    @Relationship(deleteRule: .nullify) var place: PlaceModel?

    init(position: Int, place: PlaceModel?) {
        self.position = position
        self.place = place
    }
}

#endif
