//
//  StubTransport.swift
//  NetworkingTestSupport
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Get
import Networking
import NetworkingGet
import NetworkingLogging
import ResilientDecoding

public enum StubTransport {

    public enum Error: Swift.Error, Sendable, CustomNSError {

        case noStubRegistered
        case unexpectedRequest(curl: String, identity: String, declared: [String])

        public static var errorDomain: String {
            "NetworkingTestSupport.StubTransport"
        }

        public var errorCode: Int {
            switch self {
            case .noStubRegistered: 0
            case .unexpectedRequest: 1
            }
        }

        public var message: String {
            switch self {
            case .noStubRegistered:
                "No stub is registered for this transport."
            case let .unexpectedRequest(curl, identity, declared):
                """
                Unexpected request — no stub declares it.

                Called:
                \(curl)

                Identity:
                \(identity)

                Declared stubs:
                \(declared.isEmpty ? "(none)" : declared.joined(separator: "\n"))
                """
            }
        }

        public var errorUserInfo: [String: Any] {
            [NSLocalizedDescriptionKey: message]
        }
    }

    /// Answers only the calls these stubs describe; anything else fails the test.
    public static func stubs(
        _ stubs: [URLResponseBuilder],
        decodingStrategy: DecodingStrategy = .dropMalformed,
        decodingLogger: DecodingLogger = .none
    ) throws -> any Transport {
        let table = Dictionary(
            try stubs.map { (try $0.request.identity(), $0) },
            uniquingKeysWith: { _, last in
                last
            }
        )
        let declared = table.keys.sorted()

        return responding(decodingStrategy: decodingStrategy, decodingLogger: decodingLogger) { request in
            guard let stub = table[request.identity] else {
                throw Error.unexpectedRequest(
                    curl: request.cURL,
                    identity: request.identity,
                    declared: declared
                )
            }
            return try stub.cachedResponse()
        }
    }

    public static func recordings(
        _ exchanges: [String],
        decodingStrategy: DecodingStrategy = .dropMalformed,
        decodingLogger: DecodingLogger = .none
    ) throws -> any Transport {
        try stubs(
            try exchanges.map { try URLResponseBuilder(cURLExchange: $0) },
            decodingStrategy: decodingStrategy,
            decodingLogger: decodingLogger
        )
    }

    public static func responding(
        decodingStrategy: DecodingStrategy = .dropMalformed,
        decodingLogger: DecodingLogger = .none,
        _ respond: @escaping @Sendable (URLRequest) throws -> CachedURLResponse
    ) -> any Transport {
        let token = StubURLProtocol.register(respond)

        let sessionConfiguration = URLSessionConfiguration.ephemeral
        sessionConfiguration.protocolClasses = [StubURLProtocol.self]

        return GetTransport.live(
            baseURL: URL(string: "http://\(token)") ?? URL(filePath: "/"),
            decodingStrategy: decodingStrategy,
            decodingLogger: decodingLogger,
            requestLogger: .none,
            sessionConfiguration: sessionConfiguration
        )
    }
}
