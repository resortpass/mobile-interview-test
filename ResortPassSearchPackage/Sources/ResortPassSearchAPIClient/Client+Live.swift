import Foundation
import OpenAPIRuntime
import OpenAPIURLSession

public extension Client {
    /// A live API client backed by `URLSession`.
    ///
    /// `Client` is generated (committed) code under `Generated/`. After editing
    /// `openapi.yaml`, run `make generate-openapi` to regenerate and commit it.
    static func live(serverURL: URL) -> Client {
        Client(serverURL: serverURL, transport: URLSessionTransport())
    }
}
