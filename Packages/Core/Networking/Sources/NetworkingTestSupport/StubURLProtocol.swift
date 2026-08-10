//
//  StubURLProtocol.swift
//  NetworkingTestSupport
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import os
import Networking

public final class StubURLProtocol: URLProtocol {

    public typealias Handler = @Sendable (URLRequest) throws -> CachedURLResponse

    private static let handlers = OSAllocatedUnfairLock<[String: Handler]>(initialState: [:])

    /// Handlers are keyed by a token used as the stub's host, so stubs stay isolated.
    static func register(_ handler: @escaping Handler) -> String {
        let token = "stub-\(UUID().uuidString.lowercased())"
        handlers.withLock { $0[token] = handler }
        return token
    }

    public static func reset() {
        handlers.withLock { $0.removeAll() }
    }

    private static func handler(for request: URLRequest) -> Handler? {
        guard let host = request.url?.host else {
            return nil
        }
        return handlers.withLock { $0[host.lowercased()] }
    }

    public override class func canInit(with request: URLRequest) -> Bool {
        handler(for: request) != nil
    }

    public override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    public override func startLoading() {
        guard let handler = Self.handler(for: request) else {
            client?.urlProtocol(self, didFailWithError: StubTransport.Error.noStubRegistered)
            return
        }
        do {
            let reply = try handler(request)
            client?.urlProtocol(self, didReceive: reply.response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: reply.data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    public override func stopLoading() {}
}
