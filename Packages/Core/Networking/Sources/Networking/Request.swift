//
//  Request.swift
//  Networking
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation

public enum Method: String, Sendable {

    case get = "GET"
    case head = "HEAD"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}

public struct Request<Response: Decodable & Sendable>: Sendable {

    public var path: String
    public var method: Method
    public var query: [String: String]
    public var body: (any Encodable & Sendable)?
    public var headers: [String: String]

    public init(
        path: String,
        method: Method = .get,
        query: [String: String] = [:],
        body: (any Encodable & Sendable)? = nil,
        headers: [String: String] = [:]
    ) {
        self.path = path
        self.method = method
        self.query = query
        self.body = body
        self.headers = headers
    }
}
