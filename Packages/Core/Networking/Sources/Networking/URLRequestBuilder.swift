//
//  URLRequestBuilder.swift
//  Networking
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation

public struct URLRequestBuilder: Hashable, Sendable {

    public enum Error: Swift.Error, Sendable {

        case missingURL(String)
    }

    public private(set) var url: URL?
    public private(set) var method: Method
    public private(set) var headers: [String: String]
    public private(set) var body: Data?

    public init(
        url: URL? = nil,
        method: Method = .get,
        headers: [String: String] = [:],
        body: Data? = nil
    ) {
        self.url = url
        self.method = method
        self.headers = headers
        self.body = body
    }

    public init(_ request: URLRequest) {
        self.init(
            url: request.url,
            method: Method(rawValue: request.httpMethod?.uppercased() ?? "GET") ?? .get,
            headers: request.allHTTPHeaderFields ?? [:],
            body: request.httpBodyData
        )
    }

    public init(cURL: String) throws {
        let tokens = Self.tokenize(cURL)

        var builder = URLRequestBuilder()
        var index = 0
        while index < tokens.count {
            switch tokens[index] {
            case "-X", "--request":
                index += 1
                if index < tokens.count, let method = Method(rawValue: tokens[index].uppercased()) {
                    builder = builder.withHTTPMethod(method)
                }

            case "-H", "--header":
                index += 1
                if index < tokens.count, let (name, value) = Self.header(inLine: tokens[index]) {
                    builder = builder.withHeader(name, value)
                }

            case "-d", "--data", "--data-binary", "--data-raw":
                index += 1
                if index < tokens.count {
                    builder = builder.withBody(Data(tokens[index].utf8))
                }

            case let token where token.contains("://"):
                builder = builder.withURL(token)

            default:
                break
            }
            index += 1
        }

        guard builder.url != nil else {
            throw Error.missingURL(cURL)
        }
        self = builder
    }

    public func withURL(_ url: URL) -> Self {
        var copy = self
        copy.url = url
        return copy
    }

    public func withURL(_ url: String) -> Self {
        URL(string: url).map { withURL($0) } ?? self
    }

    public func withHTTPMethod(_ method: Method) -> Self {
        var copy = self
        copy.method = method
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

    public func withQuery(_ query: [String: String]) -> Self {
        guard let url, var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return self
        }
        components.queryItems = (components.queryItems ?? []) + query.map { URLQueryItem(name: $0.key, value: $0.value) }
        return components.url.map { withURL($0) } ?? self
    }

    public func withBody(_ body: Data) -> Self {
        var copy = self
        copy.body = body
        return copy
    }

    public func withJSONBody(_ payload: some Encodable) throws -> Self {
        withBody(try JSONEncoder().encode(payload)).withHeader("Content-Type", "application/json")
    }

    public func cURL() throws -> String {
        let url = try requiredURL()

        var components = ["curl -v", "-X \(method.rawValue)"]
        components += headers
            .sorted { $0.key < $1.key }
            .map { "-H \"\($0.key): \(Self.escaped($0.value))\"" }

        if let body {
            if let readable = String(data: body, encoding: .utf8) {
                components.append("-d \"\(Self.escaped(readable))\"")
            } else {
                components.append("--data-binary \"<\(body.count) bytes>\"")
            }
        }
        components.append("\"\(url.absoluteString)\"")

        return components.joined(separator: " \\\n\t")
    }

    public func urlRequest() throws -> URLRequest {
        var request = URLRequest(url: try requiredURL())
        request.httpMethod = method.rawValue
        request.httpBody = body
        for (name, value) in headers {
            request.setValue(value, forHTTPHeaderField: name)
        }
        return request
    }

    /// Escapes already-escaped quotes first, so the two passes do not compound.
    public static func escaped(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\\\"", with: "\\\\\"")
            .replacingOccurrences(of: "\"", with: "\\\"")
    }

    public static func header(inLine line: String) -> (name: String, value: String)? {
        guard let colon = line.firstIndex(of: ":") else {
            return nil
        }
        return (
            String(line[..<colon]).trimmingCharacters(in: .whitespaces),
            String(line[line.index(after: colon)...]).trimmingCharacters(in: .whitespaces)
        )
    }

    private static func tokenize(_ command: String) -> [String] {
        var tokens: [String] = []
        var current = ""
        var inQuotes = false
        var iterator = command.makeIterator()

        while let character = iterator.next() {
            switch character {
            case "\\":
                if let escaped = iterator.next(), escaped != "\n" {
                    current.append(escaped)
                }

            case "\"":
                inQuotes.toggle()

            case " ", "\n", "\t":
                if inQuotes {
                    current.append(character)
                } else if !current.isEmpty {
                    tokens.append(current)
                    current = ""
                }

            default:
                current.append(character)
            }
        }
        if !current.isEmpty {
            tokens.append(current)
        }
        return tokens
    }

    private func requiredURL() throws -> URL {
        guard let url else {
            throw Error.missingURL("the request builder has no URL")
        }
        return url
    }
}

public extension URLRequest {

    var cURL: String {
        (try? URLRequestBuilder(self).cURL()) ?? "curl -X \(httpMethod ?? "GET")"
    }

}

private extension URLRequest {

    /// Reading `httpBodyStream` consumes it, so only do this for a request already sent.
    var httpBodyData: Data? {
        if let httpBody {
            return httpBody
        }
        guard let stream = httpBodyStream else {
            return nil
        }
        stream.open()
        defer { stream.close() }

        var data = Data()
        let bufferSize = 4096
        var buffer = [UInt8](repeating: 0, count: bufferSize)
        while stream.hasBytesAvailable {
            let read = stream.read(&buffer, maxLength: bufferSize)
            guard read > 0 else {
                break
            }
            data.append(buffer, count: read)
        }
        return data.isEmpty ? nil : data
    }
}
