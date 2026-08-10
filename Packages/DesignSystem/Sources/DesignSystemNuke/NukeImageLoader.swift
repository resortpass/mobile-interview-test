//
//  NukeImageLoader.swift
//  DesignSystemNuke
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import DesignSystem
import Nuke

/// The real image loader: memory and disk caching, request coalescing and decompression off the
/// main thread, from [Nuke](https://github.com/kean/Nuke).
///
/// It is confined to this target, exactly as Get is confined to `NetworkingGet`. `DesignSystem`
/// declares `ImageLoading` and knows nothing about who implements it, so swapping Nuke for
/// Kingfisher — or for nothing at all — is one conformer, not a sweep through every view.
public struct NukeImageLoader: ImageLoading {

    private let pipeline: ImagePipeline
    private let prefetcher: ImagePrefetcher

    public init(pipeline: ImagePipeline = .shared) {
        self.pipeline = pipeline
        prefetcher = ImagePrefetcher(pipeline: pipeline)
    }

    /// A pipeline sized for photo thumbnails, with an on-disk cache that survives launches.
    public static func live() -> NukeImageLoader {
        NukeImageLoader(pipeline: ImagePipeline {
            $0.dataCache = try? DataCache(name: "com.resortpass.images")
            $0.dataCachePolicy = .automatic
            $0.isProgressiveDecodingEnabled = false
        })
    }

    /// Resizes as part of the request, so the pipeline caches the *drawn* size rather than the
    /// downloaded one: a listing of full-size photos costs megabytes of bitmap each, and the same
    /// hotel reappearing under another place is then a memory-cache hit at the size it is needed.
    public func image(for url: URL, targetSize: CGSize?) async throws -> PlatformImage? {
        guard let targetSize else {
            return try await pipeline.image(for: url)
        }
        let request = ImageRequest(
            url: url,
            processors: [ImageProcessors.Resize(size: targetSize, crop: true)],
            priority: .normal
        )
        return try await pipeline.image(for: request)
    }

    /// Warms the cache for images about to scroll into view. Cheap to call repeatedly: the
    /// pipeline coalesces a prefetch with the load that follows it rather than fetching twice.
    public func prefetch(_ urls: [URL], targetSize: CGSize) {
        prefetcher.startPrefetching(with: urls.map {
            ImageRequest(url: $0, processors: [ImageProcessors.Resize(size: targetSize, crop: true)])
        })
    }
}
