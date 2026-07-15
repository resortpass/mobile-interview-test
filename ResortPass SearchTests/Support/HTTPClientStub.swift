import Foundation
@testable import ResortPass_Search

final class HTTPClientStub: HTTPClient, @unchecked Sendable {
    private let lock = NSLock()
    private var _result: Result<Data, Error> = .success(Data())
    private var _sentEndpoints: [Endpoint] = []

    var result: Result<Data, Error> {
        get { lock.withLock { _result } }
        set { lock.withLock { _result = newValue } }
    }

    var sentEndpoints: [Endpoint] {
        lock.withLock { _sentEndpoints }
    }

    func send(_ endpoint: Endpoint) async throws -> Data {
        try lock.withLock {
            _sentEndpoints.append(endpoint)
            return try _result.get()
        }
    }
}
