//
//  ImageLoading.swift
//  DesignSystem
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI

/// How `RemoteImage` gets its pixels. The same seam `Transport` gives the network layer: the app
/// injects a caching implementation, tests and previews inject one that never touches the network.
public protocol ImageLoading: Sendable {

    /// - Parameter targetSize: the box the image will be drawn in, in points. Implementations
    ///   decode to roughly that size rather than to the file's full dimensions — a 1111×740 photo
    ///   decodes to 3.3 MB of bitmap whichever way it is displayed, and a listing holds dozens.
    func image(for url: URL, targetSize: CGSize?) async throws -> PlatformImage?
}

public extension ImageLoading {

    func image(for url: URL) async throws -> PlatformImage? {
        try await image(for: url, targetSize: nil)
    }
}

#if canImport(UIKit)
import UIKit

public typealias PlatformImage = UIImage
#else
import AppKit

public typealias PlatformImage = NSImage

#endif

public extension Image {

    /// Bridges a loaded platform image into SwiftUI without each caller repeating the `#if`.
    init(platformImage: PlatformImage) {
        #if canImport(UIKit)
        self.init(uiImage: platformImage)
        #else
        self.init(nsImage: platformImage)
        #endif
    }
}

private struct ImageLoaderKey: EnvironmentKey {

    static let defaultValue: any ImageLoading = URLSessionImageLoader()
}

public extension EnvironmentValues {

    /// Swap this to change how every `RemoteImage` in the tree loads.
    var imageLoader: any ImageLoading {
        get { self[ImageLoaderKey.self] }
        set { self[ImageLoaderKey.self] = newValue }
    }
}
