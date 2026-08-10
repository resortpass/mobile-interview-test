//
//  URLResponseBuilder.swift
//  NetworkingTestSupport
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Networking

public struct URLResponseBuilder: Sendable {

    public enum Error: Swift.Error, Sendable {

        case missingURL(String)
        case missingStatusLine
        case unreadableStatusLine(String)
        case unreadableHeader(String)
    }

    public private(set) var request: URLRequestBuilder
    public private(set) var status: Int
    public private(set) var headers: [String: String]
    public private(set) var body: Data

    public init(
        request: URLRequestBuilder,
        status: Int = 200,
        headers: [String: String] = [:],
        body: Data = Data()
    ) {
        self.request = request
        self.status = status
        self.headers = headers
        self.body = body
    }

    public init(request: URLRequest, response: HTTPURLResponse, body: Data) {
        self.init(
            request: URLRequestBuilder(request),
            status: response.statusCode,
            headers: (response.allHeaderFields as? [String: String]) ?? [:],
            body: body
        )
    }

    public init(_ cached: CachedURLResponse) throws {
        guard let response = cached.response as? HTTPURLResponse, let url = response.url else {
            throw Error.missingURL("the cached response has no HTTP response")
        }
        self.init(
            request: URLRequestBuilder(url: url),
            status: response.statusCode,
            headers: (response.allHeaderFields as? [String: String]) ?? [:],
            body: cached.data
        )
    }

    public init(cURLRequest: String, cURLResponse: String) throws {
        let request = try URLRequestBuilder(cURL: cURLRequest)
        let (status, headers, body) = try Self.parse(cURLResponse)
        self.init(request: request, status: status, headers: headers, body: body)
    }

    public init(cURLExchange: String) throws {
        let (command, message) = Self.splitOnBlankLine(cURLExchange)
        try self.init(cURLRequest: command, cURLResponse: message)
    }

    public func withStatus(_ status: Int) -> Self {
        var copy = self
        copy.status = status
        return copy
    }

    public func withHeader(_ name: String, _ value: String) -> Self {
        var copy = self
        copy.headers[name] = value
        return copy
    }

    public func withHeaders(_ headers: [String: String]) -> Self {
        var copy = self
        copy.headers.merge(headers) { _, new in
            new
        }
        return copy
    }

    public func withBody(_ body: Data) -> Self {
        var copy = self
        copy.body = body
        return copy
    }

    public func withJSONBody(_ body: String) -> Self {
        withBody(Data(body.utf8)).withHeader("Content-Type", "application/json")
    }

    public func withJSONBody(_ payload: some Encodable) throws -> Self {
        withBody(try JSONEncoder().encode(payload)).withHeader("Content-Type", "application/json")
    }

    public func cURL() throws -> String {
        var lines = ["HTTP/1.1 \(status) \(HTTPURLResponse.localizedString(forStatusCode: status))"]
        lines += headers
            .sorted { $0.key < $1.key }
            .map { "\($0.key): \($0.value)" }
        lines.append("")
        lines.append(String(decoding: body, as: UTF8.self))
        return lines.joined(separator: "\n")
    }

    public func cachedResponse() throws -> CachedURLResponse {
        guard let url = request.url else {
            throw Error.missingURL("the response's request has no URL")
        }
        guard let response = HTTPURLResponse(
            url: url,
            statusCode: status,
            httpVersion: "HTTP/1.1",
            headerFields: headers
        ) else {
            throw Error.unreadableStatusLine("status \(status)")
        }
        return CachedURLResponse(response: response, data: body)
    }

    public func exchange() throws -> String {
        "\(try request.cURL())\n\n\(try cURL())"
    }

    private static func splitOnBlankLine(_ message: String) -> (head: String, body: String) {
        let normalised = message.replacingOccurrences(of: "\r\n", with: "\n")
        guard let separator = normalised.range(of: "\n\n") else {
            return (normalised, "")
        }
        return (String(normalised[..<separator.lowerBound]), String(normalised[separator.upperBound...]))
    }

    /// Tolerates real captures: any HTTP version, no reason phrase, repeated headers, CRLF.
    private static func parse(_ message: String) throws -> (Int, [String: String], Data) {
        let (head, body) = Self.splitOnBlankLine(message)

        var lines = head
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespaces) }

        guard let statusLine = lines.first, !statusLine.isEmpty else {
            throw Error.missingStatusLine
        }
        lines.removeFirst()

        let fields = statusLine.split(separator: " ", maxSplits: 2).map(String.init)
        guard fields.count >= 2, fields[0].uppercased().hasPrefix("HTTP/"), let status = Int(fields[1]) else {
            throw Error.unreadableStatusLine(statusLine)
        }

        var headers: [String: String] = [:]
        for line in lines where !line.isEmpty {
            guard let (name, value) = URLRequestBuilder.header(inLine: line) else {
                throw Error.unreadableHeader(line)
            }
            headers[name] = value
        }

        return (status, headers, Data(body.utf8))
    }
}

public extension HTTPURLResponse {

    func cURL(body: Data) -> String {
        guard let url else {
            return "HTTP/1.1 \(statusCode)"
        }
        let builder = URLResponseBuilder(
            request: URLRequestBuilder(url: url),
            status: statusCode,
            headers: (allHeaderFields as? [String: String]) ?? [:],
            body: body
        )
        return (try? builder.cURL()) ?? "HTTP/1.1 \(statusCode)"
    }
}
