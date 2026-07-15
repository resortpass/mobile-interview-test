import UIKit

/// Loads and caches remote images. NSCache holds decoded UIImages so row
/// reuse doesn't re-decode; URLCache (memory + disk) keeps bytes across
/// refreshes and relaunches. Concurrent requests for a URL share one
/// download.
actor ImageLoader {
    // Widest current iPhone screen is 1320px; larger sources are
    // downsampled to this on the long edge at decode time.
    static let maxPixelDimension: CGFloat = 1320

    private let session: URLSession
    private let memoryCache = NSCache<NSURL, UIImage>()
    private var inFlight: [URL: Task<UIImage, Error>] = [:]

    init(configuration: URLSessionConfiguration = .imageLoading) {
        session = URLSession(configuration: configuration)
        memoryCache.totalCostLimit = 64 * 1024 * 1024
    }

    nonisolated func prefetch(_ urls: [URL]) {
        for url in urls {
            Task { _ = try? await self.image(from: url) }
        }
    }

    /// Opens a throwaway connection so the first real image request skips
    /// DNS + TCP + TLS setup.
    nonisolated func prewarmConnection(to url: URL) {
        Task {
            var request = URLRequest(url: url)
            request.httpMethod = "HEAD"
            _ = try? await self.session.data(for: request)
        }
    }

    func image(from url: URL) async throws -> UIImage {
        if let cached = memoryCache.object(forKey: url as NSURL) {
            return cached
        }
        if let inFlightTask = inFlight[url] {
            return try await inFlightTask.value
        }

        // Unstructured on purpose: if the view scrolls away, the download
        // still finishes and caches.
        let task = Task<UIImage, Error> { [session] in
            let (data, response) = try await session.data(from: url)
            if let http = response as? HTTPURLResponse,
               !(200..<300).contains(http.statusCode) {
                throw APIError.server(statusCode: http.statusCode)
            }
            guard let image = Self.decodedImage(from: data) else {
                throw APIError.decoding
            }
            return image
        }

        inFlight[url] = task
        defer { inFlight[url] = nil }

        let image = try await task.value
        memoryCache.setObject(image, forKey: url as NSURL, cost: Self.memoryCost(of: image))
        return image
    }

    // ImageIO's thumbnail API downsamples in one step; the full-size
    // bitmap is never materialized.
    private static func decodedImage(from data: Data) -> UIImage? {
        let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, sourceOptions) else {
            return nil
        }
        let thumbnailOptions = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelDimension,
        ] as CFDictionary
        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnailOptions) else {
            return nil
        }
        return UIImage(cgImage: cgImage)
    }

    private static func memoryCost(of image: UIImage) -> Int {
        guard let cgImage = image.cgImage else { return 0 }
        return cgImage.bytesPerRow * cgImage.height
    }
}

extension URLSessionConfiguration {
    // .returnCacheDataElseLoad skips revalidation; hotel photo URLs are
    // immutable assets, so staleness isn't a concern.
    nonisolated(unsafe) static let imageLoading: URLSessionConfiguration = {
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = URLCache(
            memoryCapacity: 32 * 1024 * 1024,
            diskCapacity: 256 * 1024 * 1024
        )
        configuration.requestCachePolicy = .returnCacheDataElseLoad
        // The photo host is HTTP/1.1-only, so parallelism equals
        // connection count; the default of 6 loads a list in slow waves.
        configuration.httpMaximumConnectionsPerHost = 12
        return configuration
    }()
}
