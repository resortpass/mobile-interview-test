import SwiftUI

/// Cached remote image with placeholder and failure treatments.
///
/// Used instead of `AsyncImage` to get memory + disk caching, request
/// de-duplication, and off-main decoding (see `ImageLoader`). Images are
/// decorative in this app, so the view is hidden from assistive technologies;
/// surrounding content carries the semantics.
struct RemoteImage: View {
    let url: URL?

    @Environment(\.imageLoader) private var loader
    @State private var loadedImage: UIImage?
    @State private var didFail = false

    var body: some View {
        ZStack {
            if let image = displayedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Rectangle()
                    .fill(Color.rpImagePlaceholder)
                Image(systemName: didFail ? "photo.badge.exclamationmark" : "photo")
                    .font(.title2)
                    .foregroundStyle(Color.rpTextTertiary)
            }
        }
        .accessibilityHidden(true)
        // Network loads fade in over the placeholder; synchronous cache hits
        // never change `loadedImage`, so reused cells still render instantly.
        .animation(.easeIn(duration: 0.25), value: loadedImage)
        .task(id: url) {
            await load()
        }
    }

    /// Prefer the freshly loaded image, falling back to a synchronous memory
    /// cache hit so reused cells render instantly without a placeholder frame.
    private var displayedImage: UIImage? {
        loadedImage ?? url.flatMap { loader.cachedImage(for: $0) }
    }

    private func load() async {
        didFail = false
        guard displayedImage == nil, let url else { return }
        do {
            loadedImage = try await loader.image(for: url)
        } catch is CancellationError {
            // Cell went off screen; nothing to show.
        } catch {
            didFail = true
        }
    }
}
