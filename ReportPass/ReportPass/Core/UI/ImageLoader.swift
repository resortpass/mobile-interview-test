import Foundation
import SwiftUI

/// Loads remote images and caches them in-memory (and on-disk via URLCache).
/// Reusing the same loader across views means a refresh of the search
/// results does not trigger duplicate downloads of the same image URL.
actor ImageLoader {
    private var memoryCache: [URL: UIImage] = [:]
    private var inFlight: [URL: Task<UIImage, Error>] = [:]
    private let session: URLSession

    init() {
        let diskCapacity = 100 * 1024 * 1024
        let memoryCapacity = 25 * 1024 * 1024
        let cache = URLCache(memoryCapacity: memoryCapacity, diskCapacity: diskCapacity)
        let config = URLSessionConfiguration.default
        config.urlCache = cache
        config.requestCachePolicy = .returnCacheDataElseLoad
        self.session = URLSession(configuration: config)
    }

    func image(for url: URL) async throws -> UIImage {
        if let cached = memoryCache[url] { return cached }
        if let task = inFlight[url] { return try await task.value }

        let task = Task<UIImage, Error> {
            let (data, _) = try await session.data(from: url)
            guard let image = UIImage(data: data) else {
                throw APIError.decoding("Image data could not be decoded.")
            }
            return image
        }
        inFlight[url] = task

        do {
            let image = try await task.value
            memoryCache[url] = image
            inFlight[url] = nil
            return image
        } catch {
            inFlight[url] = nil
            throw error
        }
    }
}
