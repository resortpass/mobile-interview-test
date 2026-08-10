//
//  Distance.swift
//  Models
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation

/// How far a hotel is from the place searched from. A property of the pairing, not of the
/// hotel: the same hotel is a different distance from a different search.
public struct Distance: Codable, Sendable, Equatable {

    public let miles: Double
    /// The API's own wording, when it sends one.
    public let text: String?

    public init(miles: Double, text: String? = nil) {
        self.miles = miles
        self.text = text
    }
}
