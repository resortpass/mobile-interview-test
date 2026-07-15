import Foundation

/// URLProtocol interceptor so ImageLoader tests run through the real
/// URLSession stack without a network. The request count is what shows
/// caching and coalescing are working.
final class ImageURLProtocolStub: URLProtocol {
    // Lock-protected: URLProtocol instances are created by the URL
    // loading system on its own threads.
    final class Registry: @unchecked Sendable {
        private let lock = NSLock()
        private var responses: [URL: Result<Data, Error>] = [:]
        private var _requestCount = 0

        var requestCount: Int {
            lock.withLock { _requestCount }
        }

        func stub(_ url: URL, with result: Result<Data, Error>) {
            lock.withLock { responses[url] = result }
        }

        func reset() {
            lock.withLock {
                responses = [:]
                _requestCount = 0
            }
        }

        fileprivate func recordAndResolve(_ url: URL?) -> Result<Data, Error>? {
            lock.withLock {
                _requestCount += 1
                guard let url else { return nil }
                return responses[url]
            }
        }
    }

    static let registry = Registry()

    static func makeConfiguration() -> URLSessionConfiguration {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [ImageURLProtocolStub.self]
        return configuration
    }

    override class func canInit(with request: URLRequest) -> Bool { true }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        let result = Self.registry.recordAndResolve(request.url)
        switch result {
        case .success(let data):
            let response = HTTPURLResponse(
                url: request.url!, statusCode: 200,
                httpVersion: nil, headerFields: nil
            )!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        case .failure(let error):
            client?.urlProtocol(self, didFailWithError: error)
        case nil:
            let response = HTTPURLResponse(
                url: request.url!, statusCode: 404,
                httpVersion: nil, headerFields: nil
            )!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocolDidFinishLoading(self)
        }
    }

    override func stopLoading() {}
}
