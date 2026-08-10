//
//  URLRequestBuilder+Identity.swift
//  NetworkingTestSupport
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Networking

public extension URLRequestBuilder {

    /// The request without host or headers, query sorted and JSON body canonicalised.
    func identity() throws -> String {
        let url = try requiredURL()

        var components = ["curl", "-X \(method.rawValue)"]
        let query = Self.canonicalQuery(of: url)
        components.append("\"\(query.isEmpty ? url.path : "\(url.path)?\(query)")\"")

        if let body, let canonical = Self.canonicalBody(body) {
            components.append("-d \"\(URLRequestBuilder.escaped(canonical))\"")
        }
        return components.joined(separator: " ")
    }

    private static func canonicalQuery(of url: URL) -> String {
        guard let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else {
            return ""
        }
        return items
            .map { ($0.name, $0.value ?? "") }
            .sorted { $0.0 < $1.0 }
            .map { "\($0)=\($1)" }
            .joined(separator: "&")
    }

    private static func canonicalBody(_ body: Data) -> String? {
        guard !body.isEmpty else {
            return nil
        }
        if let object = try? JSONSerialization.jsonObject(with: body),
           let canonical = try? JSONSerialization.data(withJSONObject: object, options: [.sortedKeys]) {
            return String(decoding: canonical, as: UTF8.self)
        }
        return body.base64EncodedString()
    }

    private func requiredURL() throws -> URL {
        guard let url else {
            throw URLRequestBuilder.Error.missingURL("the request builder has no URL")
        }
        return url
    }
}

public extension URLRequest {

    var identity: String {
        (try? URLRequestBuilder(self).identity()) ?? ""
    }
}
