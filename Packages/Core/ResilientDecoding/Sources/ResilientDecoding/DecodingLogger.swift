//
//  DecodingLogger.swift
//  ResilientDecoding
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import os

public struct DecodingLogger: Sendable {

    public var log: @Sendable (DecodingEvent) -> Void

    public init(_ log: @escaping @Sendable (DecodingEvent) -> Void) {
        self.log = log
    }

    public static let none = DecodingLogger { _ in }
    public static let osLog = DecodingLogger { event in
        let message = "\(event.outcome) [\(event.failure.index)] \(event.failure.path.joined(separator: ".")): \(event.failure.error)"
        Logger(subsystem: "Networking", category: "decoding").warning("\(message, privacy: .public)")
    }
}

public struct DecodingEvent: Sendable {

    public enum Outcome: Sendable { case dropped, replaced }
    public let outcome: Outcome
    public let failure: DecodingFailure
    public init(outcome: Outcome, failure: DecodingFailure) {
        self.outcome = outcome
        self.failure = failure
    }
}

