//
//  DecodingStrategy.swift
//  ResilientDecoding
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation

/// How to treat a malformed element while decoding a collection.
/// - `.strict`: the failure propagates — the whole response fails.
/// - `.resilient(resolver)`: each malformed element is handed to the resolver, which
///   decides to **drop** it or **replace** it (a realtime fix).
public struct DecodingStrategy: Sendable {

    public let resolve: (@Sendable (DecodingFailure) -> Resolution)?

    public init(resolve: (@Sendable (DecodingFailure) -> Resolution)?) {
        self.resolve = resolve
    }

    public static let strict = DecodingStrategy(resolve: nil)

    public static func resilient(_ resolve: @escaping @Sendable (DecodingFailure) -> Resolution) -> DecodingStrategy {
        DecodingStrategy(resolve: resolve)
    }

    /// Drop every malformed element. Observation is the ``DecodingLogger``'s job.
    public static let dropMalformed = DecodingStrategy { _ in
        .drop
    }
}

public enum Resolution: Sendable {

    case drop
    case replace(Value)
}

/// Everything the resolver needs to identify a malformed element: the raw element,
/// its **index** in the array, the coding path down to the nested culprit, and the error.
public struct DecodingFailure: Sendable {

    public let element: Value
    public let index: Int
    public let path: [String]
    public let error: String

    public init(element: Value, index: Int, path: [String], error: String) {
        self.element = element
        self.index = index
        self.path = path
        self.error = error
    }
}

public extension CodingUserInfoKey {

    static let decodingStrategy = CodingUserInfoKey(rawValue: "networking.decoding.strategy")!
    static let decodingLogger = CodingUserInfoKey(rawValue: "networking.decoding.logger")!
}

extension DecodingError {

    var pathComponents: [String] {
        switch self {
        case let .typeMismatch(_, context),
             let .valueNotFound(_, context),
             let .keyNotFound(_, context),
             let .dataCorrupted(context):
            return context.codingPath.map(\.stringValue)
        @unknown default:
            return []
        }
    }
}
