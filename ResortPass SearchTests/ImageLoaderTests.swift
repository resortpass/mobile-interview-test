import Foundation
import Testing
import UIKit
@testable import ResortPass_Search

// Serialized because URLProtocol only exposes class-level hooks, so all
// tests share the stub's registry.
@Suite(.serialized)
struct ImageLoaderTests {
    // 1×1 transparent PNG.
    private static let pngData = Data(base64Encoded:
        "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGBgAAAABQABh6FO1AAAAABJRU5ErkJggg=="
    )!

    private let url = URL(string: "https://assets.example.com/pool.jpg")!
    private let loader: ImageLoader

    init() {
        ImageURLProtocolStub.registry.reset()
        loader = ImageLoader(configuration: ImageURLProtocolStub.makeConfiguration())
    }

    @Test func loadsAndDecodesAnImage() async throws {
        ImageURLProtocolStub.registry.stub(url, with: .success(Self.pngData))

        let image = try await loader.image(from: url)

        #expect(image.size == CGSize(width: 1, height: 1))
        #expect(ImageURLProtocolStub.registry.requestCount == 1)
    }

    @Test func repeatLoadIsServedFromCacheWithoutANetworkRequest() async throws {
        ImageURLProtocolStub.registry.stub(url, with: .success(Self.pngData))

        _ = try await loader.image(from: url)
        _ = try await loader.image(from: url)

        #expect(ImageURLProtocolStub.registry.requestCount == 1)
    }

    @Test func concurrentLoadsForTheSameURLAreCoalesced() async throws {
        ImageURLProtocolStub.registry.stub(url, with: .success(Self.pngData))

        async let first = loader.image(from: url)
        async let second = loader.image(from: url)
        _ = try await (first, second)

        #expect(ImageURLProtocolStub.registry.requestCount == 1)
    }

    @Test func distinctURLsAreFetchedSeparately() async throws {
        let otherURL = URL(string: "https://assets.example.com/beach.jpg")!
        ImageURLProtocolStub.registry.stub(url, with: .success(Self.pngData))
        ImageURLProtocolStub.registry.stub(otherURL, with: .success(Self.pngData))

        _ = try await loader.image(from: url)
        _ = try await loader.image(from: otherURL)

        #expect(ImageURLProtocolStub.registry.requestCount == 2)
    }

    @Test func serverErrorSurfacesAsAPIError() async {
        // No stub registered, so the URLProtocol answers 404.
        await #expect(throws: APIError.server(statusCode: 404)) {
            _ = try await loader.image(from: url)
        }
    }

    @Test func undecodableBytesSurfaceAsDecodingError() async {
        ImageURLProtocolStub.registry.stub(url, with: .success(Data("not an image".utf8)))

        await #expect(throws: APIError.decoding) {
            _ = try await loader.image(from: url)
        }
    }

    @Test func oversizedImagesAreDownsampledToTheDisplayCeiling() async throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let bigImage = UIGraphicsImageRenderer(
            size: CGSize(width: 3000, height: 1500), format: format
        ).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 3000, height: 1500))
        }
        ImageURLProtocolStub.registry.stub(url, with: .success(bigImage.pngData()!))

        let image = try await loader.image(from: url)

        #expect(image.size.width * image.scale == ImageLoader.maxPixelDimension)
        #expect(image.size.height * image.scale == ImageLoader.maxPixelDimension / 2)
    }

    @Test func smallImagesAreNotUpscaled() async throws {
        ImageURLProtocolStub.registry.stub(url, with: .success(Self.pngData))

        let image = try await loader.image(from: url)

        #expect(image.size.width * image.scale == 1)
    }

    @Test func rowRequestJoinsAnInFlightPrefetch() async throws {
        ImageURLProtocolStub.registry.stub(url, with: .success(Self.pngData))

        loader.prefetch([url])
        let image = try await loader.image(from: url)

        #expect(image.size == CGSize(width: 1, height: 1))
        #expect(ImageURLProtocolStub.registry.requestCount == 1)
    }

    @Test func failedLoadIsNotCachedAndCanBeRetried() async throws {
        ImageURLProtocolStub.registry.stub(url, with: .failure(URLError(.timedOut)))
        _ = try? await loader.image(from: url)

        ImageURLProtocolStub.registry.stub(url, with: .success(Self.pngData))
        let image = try await loader.image(from: url)

        #expect(image.size == CGSize(width: 1, height: 1))
        #expect(ImageURLProtocolStub.registry.requestCount == 2)
    }
}
