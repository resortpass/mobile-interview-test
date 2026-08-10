//
//  Decoder.swift
//  ResilientDecoding
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation

public extension JSONDecoder {

    /// The decoder the transport uses everywhere: snake_case key conversion (so
    /// models are camelCase with no `CodingKeys`) plus the resilient strategy + logger
    /// threaded through `userInfo`.
    static func networking(
        strategy: DecodingStrategy = .strict,
        logger: DecodingLogger = .none
    ) -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.userInfo[.decodingStrategy] = strategy
        decoder.userInfo[.decodingLogger] = logger
        return decoder
    }
}
