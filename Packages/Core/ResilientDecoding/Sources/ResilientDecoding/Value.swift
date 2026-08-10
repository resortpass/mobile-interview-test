//
//  Value.swift
//  ResilientDecoding
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation

/// A structured JSON value — the currency the resilient decoder hands to a resolver
/// so it can inspect a malformed element and, if it wants, edit it and retry.
public indirect enum Value: Codable, Sendable, Equatable {

    case null
    case bool(Bool)
    case int(Int)
    case double(Double)
    case string(String)
    case array([Value])
    case object([String: Value])

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() { self = .null }
        else if let value = try? container.decode(Bool.self) { self = .bool(value) }
        else if let value = try? container.decode(Int.self) { self = .int(value) }
        else if let value = try? container.decode(Double.self) { self = .double(value) }
        else if let value = try? container.decode(String.self) { self = .string(value) }
        else if let value = try? container.decode([Value].self) { self = .array(value) }
        else { self = .object(try container.decode([String: Value].self)) }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .null: try container.encodeNil()
        case let .bool(value): try container.encode(value)
        case let .int(value): try container.encode(value)
        case let .double(value): try container.encode(value)
        case let .string(value): try container.encode(value)
        case let .array(value): try container.encode(value)
        case let .object(value): try container.encode(value)
        }
    }

    /// A copy with a nested key path replaced — for realtime decode fixes:
    /// `setting(["product", "price"], to: .double(0))`.
    public func setting(_ path: [String], to value: Value) -> Value {
        guard case var .object(object) = self, let key = path.first else {
            return self
        }
        if path.count == 1 {
            object[key] = value
        } else {
            object[key] = (object[key] ?? .null).setting(Array(path.dropFirst()), to: value)
        }
        return .object(object)
    }
}
