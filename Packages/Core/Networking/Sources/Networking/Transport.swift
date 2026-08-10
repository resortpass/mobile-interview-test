//
//  Transport.swift
//  Networking
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

public protocol Transport: Sendable {

    func send<T: Decodable & Sendable>(_ request: Request<T>) async throws -> T
}
