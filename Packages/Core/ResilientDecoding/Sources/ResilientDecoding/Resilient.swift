//
//  Resilient.swift
//  ResilientDecoding
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation

/// A collection that survives malformed elements per the ``DecodingStrategy`` in
/// `decoder.userInfo`. Works two ways from one type:
/// - nested: `@Resilient var hotels: [Hotel]`
/// - top-level: `Request<Resilient<Place>>` — a `Resilient<Place>` *is* a collection of `Place`.
@propertyWrapper
public struct Resilient<Element: Decodable & Sendable>: Decodable, Sendable, RandomAccessCollection {

    public var wrappedValue: [Element]

    public init(wrappedValue: [Element]) {
        self.wrappedValue = wrappedValue
    }

    public init(from decoder: Decoder) throws {
        wrappedValue = try decodeResiliently(from: decoder)
    }

    /// Collection over the wrapped array, so a top-level `Resilient<T>` acts like `[T]`.
    public var startIndex: Int { wrappedValue.startIndex }
    public var endIndex: Int { wrappedValue.endIndex }
    public subscript(position: Int) -> Element { wrappedValue[position] }
    public func index(after i: Int) -> Int { wrappedValue.index(after: i) }
}

extension Resilient: Equatable where Element: Equatable {}

/// Encoding is plain — the wrapped array as-is. Round-trips through a `Store` (which
/// uses a strategy-free decoder, so read-back is strict over already-valid data).
extension Resilient: Encodable where Element: Encodable {

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(wrappedValue)
    }
}

/// Decode `[Element]` applying the strategy from `decoder.userInfo`: `.strict` (or none)
/// decodes normally; otherwise each element is tried in isolation and failures are routed
/// to the resolver (drop / replace) and reported to the logger.
func decodeResiliently<Element: Decodable>(from decoder: Decoder) throws -> [Element] {
    guard let strategy = decoder.userInfo[.decodingStrategy] as? DecodingStrategy,
          let resolve = strategy.resolve else {
        return try [Element](from: decoder)   // strict
    }
    let logger = (decoder.userInfo[.decodingLogger] as? DecodingLogger) ?? .none

    let raws = try [Value](from: decoder)                 // capture each element raw
    let encoder = JSONEncoder()
    let elementDecoder = JSONDecoder.networking(strategy: strategy, logger: logger)

    func decode(_ value: Value) throws -> Element {
        try elementDecoder.decode(Element.self, from: try encoder.encode(value))
    }

    var result: [Element] = []
    for (index, raw) in raws.enumerated() {
        do {
            result.append(try decode(raw))
        } catch {
            let failure = DecodingFailure(
                element: raw,
                index: index,
                path: (error as? DecodingError)?.pathComponents ?? [],
                error: String(describing: error)
            )
            switch resolve(failure) {
            case .drop:
                logger.log(DecodingEvent(outcome: .dropped, failure: failure))
            case let .replace(edited):
                if let value = try? decode(edited) {
                    logger.log(DecodingEvent(outcome: .replaced, failure: failure))
                    result.append(value)
                } else {
                    logger.log(DecodingEvent(outcome: .dropped, failure: failure))
                }
            }
        }
    }
    return result
}
