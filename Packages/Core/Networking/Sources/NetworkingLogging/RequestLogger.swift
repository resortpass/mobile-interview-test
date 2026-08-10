//
//  RequestLogger.swift
//  NetworkingLogging
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import os

public struct RequestLogger: Sendable {

    public var log: @Sendable (RequestEvent) -> Void
    public init(_ log: @escaping @Sendable (RequestEvent) -> Void) {
        self.log = log
    }

    public static let none = RequestLogger { _ in }
    public static let osLog = RequestLogger { event in
        Logger(subsystem: "Networking", category: "requests").info("\(String(describing: event), privacy: .public)")
    }
}

public enum RequestEvent: Sendable {

    case willSend(method: String, url: String)
    case didComplete(method: String, url: String, status: Int, duration: TimeInterval)
    case didFail(method: String, url: String, error: String, duration: TimeInterval)
}
