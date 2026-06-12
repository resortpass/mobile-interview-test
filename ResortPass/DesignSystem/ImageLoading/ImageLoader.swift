import SwiftUI
import UIKit

/// Async image loader with two cache tiers:
///
/// - an `NSCache` of *decoded* `UIImage`s — the fast path that also avoids
///   re-decoding JPEG bytes every time a cell is reused, and
/// - a disk-backed `URLCache` on a dedicated `URLSession` with
///   `.returnCacheDataElseLoad`, so content refreshes and app relaunches reuse
///   bytes that were already downloaded instead of hitting the network again.
///
/// In-flight de-duplication guarantees that N visible rows sharing one URL
/// trigger a single download.
///
/// Hand-rolled rather than pulling in Nuke/Kingfisher: the requirements here
/// (cache + dedupe + decode off-main) are small enough that a dependency isn't
/// carrying its weight; trade-offs are documented in the README.
actor ImageLoader {
    /// `NSCache` is documented thread-safe, so exposing it from a `nonisolated`
    /// fast path below is sound.
    private nonisolated(unsafe) let memoryCache = NSCache<NSURL, UIImage>()
    private let session: URLSession
    private var inFlight: [URL: Task<UIImage, Error>] = [:]

    init() {
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = URLCache(
            memoryCapacity: 16 * 1024 * 1024,
            diskCapacity: 256 * 1024 * 1024
        )
        configuration.requestCachePolicy = .returnCacheDataElseLoad
        session = URLSession(configuration: configuration)
        // Bound decoded-image memory to roughly 48 MB worth of pixel buffers.
        memoryCache.totalCostLimit = 48 * 1024 * 1024
    }

    /// Synchronous memory-cache lookup so views can show a cached image on the
    /// very first frame, with no async hop (and therefore no placeholder flash).
    nonisolated func cachedImage(for url: URL) -> UIImage? {
        memoryCache.object(forKey: url as NSURL)
    }

    func image(for url: URL) async throws -> UIImage {
        if let cached = cachedImage(for: url) {
            return cached
        }

        // Join an existing download for the same URL instead of starting a new one.
        if let existing = inFlight[url] {
            return try await existing.value
        }

        let download = Task<UIImage, Error> { [session] in
            let (data, _) = try await session.data(from: url)
            guard let image = UIImage(data: data) else {
                throw URLError(.cannotDecodeContentData)
            }
            // Force-decode the bitmap off the main thread so scrolling stays smooth.
            return await image.byPreparingForDisplay() ?? image
        }
        inFlight[url] = download
        defer { inFlight[url] = nil }

        let image = try await download.value
        memoryCache.setObject(image, forKey: url as NSURL, cost: image.estimatedByteCost)
        return image
    }
}

nonisolated private extension UIImage {
    /// Approximate decoded size (RGBA), used as the `NSCache` cost.
    var estimatedByteCost: Int {
        Int(size.width * scale * size.height * scale * 4)
    }
}

extension EnvironmentValues {
    /// App-wide image loader. The composition root injects a single shared
    /// instance; previews and tests can override it.
    @Entry var imageLoader = ImageLoader()
}
