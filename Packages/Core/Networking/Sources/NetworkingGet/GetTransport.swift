//
//  GetTransport.swift
//  NetworkingGet
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import NetworkingLogging
import ResilientDecoding
import Foundation
import Get
import Networking

public struct GetTransport: Transport {

    package let client: APIClient

    package init(client: APIClient) {
        self.client = client
    }

    public func send<T: Decodable & Sendable>(_ request: Networking.Request<T>) async throws -> T {
        let getRequest = Get.Request<T>(
            path: request.path,
            method: Get.HTTPMethod(rawValue: request.method.rawValue),
            query: request.query.map { ($0.key, $0.value) },
            body: request.body,
            headers: request.headers
        )
        return try await client.send(getRequest).value
    }
}

public extension GetTransport {

    static func live(
        baseURL: URL,
        decodingStrategy: DecodingStrategy = .dropMalformed,
        decodingLogger: DecodingLogger = .none,
        requestLogger: RequestLogger = .none,
        sessionConfiguration: URLSessionConfiguration = .default
    ) -> GetTransport {
        let delegate = ResilientDelegate(
            decodingStrategy: decodingStrategy,
            decodingLogger: decodingLogger,
            requestLogger: requestLogger
        )
        let client = APIClient(baseURL: baseURL) { configuration in
            configuration.sessionConfiguration = sessionConfiguration
            configuration.delegate = delegate
            configuration.sessionDelegate = MetricsSessionDelegate(logger: requestLogger)
        }
        return GetTransport(client: client)
    }
}

package struct ResilientDelegate: APIClientDelegate, Sendable {

    let decodingStrategy: DecodingStrategy
    let decodingLogger: DecodingLogger
    let requestLogger: RequestLogger

    package init(
        decodingStrategy: DecodingStrategy,
        decodingLogger: DecodingLogger,
        requestLogger: RequestLogger
    ) {
        self.decodingStrategy = decodingStrategy
        self.decodingLogger = decodingLogger
        self.requestLogger = requestLogger
    }

    package func client<T>(_ client: APIClient, decoderForRequest request: Get.Request<T>) -> JSONDecoder? {
        JSONDecoder.networking(strategy: decodingStrategy, logger: decodingLogger)
    }

    package func client(_ client: APIClient, willSendRequest request: inout URLRequest) async throws {
        requestLogger.log(.willSend(method: request.httpMethod ?? "", url: request.url?.absoluteString ?? ""))
    }
}

final class MetricsSessionDelegate: NSObject, URLSessionTaskDelegate {

    let logger: RequestLogger

    init(logger: RequestLogger) {
        self.logger = logger
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didFinishCollecting metrics: URLSessionTaskMetrics) {
        guard let request = task.originalRequest,
              let url = request.url?.absoluteString,
              let method = request.httpMethod,
              let status = (task.response as? HTTPURLResponse)?.statusCode
        else {
            return
        }
        logger.log(.didComplete(method: method, url: url, status: status, duration: metrics.taskInterval.duration))
    }
}
