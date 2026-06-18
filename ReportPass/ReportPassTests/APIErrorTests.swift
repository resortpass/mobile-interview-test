import Foundation
import Testing
@testable import ReportPass

struct APIErrorTests {

    @Test
    func preservesExistingAPIError() {
        let mapped = APIError.from(APIError.statusCode(500))
        #expect(mapped == .statusCode(500))
    }

    @Test
    func mapsCancellationErrorToCancelled() {
        let mapped = APIError.from(CancellationError())
        #expect(mapped == .cancelled)
    }

    @Test
    func mapsURLCancelledNSErrorToCancelled() {
        let nsError = NSError(domain: NSURLErrorDomain, code: NSURLErrorCancelled)
        let mapped = APIError.from(nsError)
        #expect(mapped == .cancelled)
    }

    @Test
    func mapsArbitraryErrorToTransport() {
        let nsError = NSError(
            domain: "TestDomain",
            code: 42,
            userInfo: [NSLocalizedDescriptionKey: "no signal"]
        )
        let mapped = APIError.from(nsError)
        #expect(mapped == .transport("no signal"))
    }

    @Test
    func errorDescriptionsAreUserReadable() {
        #expect(APIError.invalidURL.errorDescription != nil)
        #expect(APIError.statusCode(404).errorDescription?.contains("404") == true)
        #expect(APIError.transport("offline").errorDescription?.contains("offline") == true)
    }
}
