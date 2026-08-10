//
//  Currency.swift
//  Models
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation

/// The currency a listing is priced in. `symbol` drives price formatting.
public struct Currency: Codable, Sendable, Equatable {

    public let symbol: String
    public let isoCode: String?

    public init(symbol: String, isoCode: String? = nil) {
        self.symbol = symbol
        self.isoCode = isoCode
    }
}
