//
//  LocalHTTPServer.swift
//  NetworkingGetTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Network
import os

final class LocalHTTPServer: Sendable {

    struct ReceivedRequest: Sendable {

        let requestLine: String
        let headers: [String: String]
    }

    struct Response: Sendable {

        var status: Int
        var headers: [String: String]
        var body: Data
        init(status: Int, headers: [String: String] = [:], body: Data = Data()) {
            self.status = status
            self.headers = headers
            self.body = body
        }
    }

    private let listener: NWListener
    private let queue = DispatchQueue(label: "LocalHTTPServer")
    private let received = OSAllocatedUnfairLock(initialState: [ReceivedRequest]())

    var receivedRequests: [ReceivedRequest] { received.withLock { $0 } }
    var port: UInt16 { listener.port?.rawValue ?? 0 }

    static func start(_ handler: @escaping @Sendable (ReceivedRequest) -> Response) async throws -> LocalHTTPServer {
        let server = try LocalHTTPServer(handler: handler)
        try await server.waitUntilReady()
        return server
    }

    func stop() { listener.cancel() }

    private init(handler: @escaping @Sendable (ReceivedRequest) -> Response) throws {
        listener = try NWListener(using: .tcp, on: .any)
        let received = self.received
        listener.newConnectionHandler = { connection in
            Self.serve(connection, on: DispatchQueue(label: "LocalHTTPServer.conn"), handler: handler, received: received)
        }
    }

    private func waitUntilReady() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            listener.stateUpdateHandler = { state in
                switch state {
                case .ready: continuation.resume()
                case let .failed(error): continuation.resume(throwing: error)
                default: break
                }
            }
            listener.start(queue: queue)
        }
    }

    private static func serve(
        _ connection: NWConnection,
        on queue: DispatchQueue,
        handler: @escaping @Sendable (ReceivedRequest) -> Response,
        received: OSAllocatedUnfairLock<[ReceivedRequest]>
    ) {
        connection.start(queue: queue)
        readHeaders(connection, buffer: Data(), handler: handler, received: received)
    }

    private static func readHeaders(
        _ connection: NWConnection,
        buffer: Data,
        handler: @escaping @Sendable (ReceivedRequest) -> Response,
        received: OSAllocatedUnfairLock<[ReceivedRequest]>
    ) {
        connection.receive(minimumIncompleteLength: 1, maximumLength: 65_536) { data, _, isComplete, error in
            var buffer = buffer
            if let data { buffer.append(data) }

            if let terminator = buffer.range(of: Data("\r\n\r\n".utf8)) {
                let request = parse(buffer.subdata(in: buffer.startIndex..<terminator.lowerBound))
                received.withLock { $0.append(request) }
                let response = handler(request)
                connection.send(content: encode(response), completion: .contentProcessed { _ in
                    connection.cancel()
                })
            } else if isComplete || error != nil {
                connection.cancel()
            } else {
                readHeaders(connection, buffer: buffer, handler: handler, received: received)
            }
        }
    }

    private static func parse(_ headerBlock: Data) -> ReceivedRequest {
        let lines = (String(decoding: headerBlock, as: UTF8.self)).components(separatedBy: "\r\n")
        var headers: [String: String] = [:]
        for line in lines.dropFirst() {
            guard let colon = line.firstIndex(of: ":") else {
                continue
            }
            let name = line[..<colon].trimmingCharacters(in: .whitespaces).lowercased()
            let value = line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces)
            headers[name] = value
        }
        return ReceivedRequest(requestLine: lines.first ?? "", headers: headers)
    }

    private static func encode(_ response: Response) -> Data {
        let reason = [200: "OK", 304: "Not Modified", 404: "Not Found"][response.status] ?? "Status"
        var head = "HTTP/1.1 \(response.status) \(reason)\r\n"
        var headers = response.headers
        headers["Content-Length"] = "\(response.body.count)"
        headers["Connection"] = "close"
        for (name, value) in headers { head += "\(name): \(value)\r\n" }
        head += "\r\n"
        var data = Data(head.utf8)
        data.append(response.body)
        return data
    }
}
