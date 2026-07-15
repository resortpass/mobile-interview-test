import SwiftUI

/// `AsyncImage` replacement backed by the app's `ImageLoader`. Mirrors
/// the `AsyncImagePhase` API so call sites read the same.
struct CachedAsyncImage<Content: View>: View {
    let url: URL?
    @ViewBuilder let content: (AsyncImagePhase) -> Content

    @Environment(\.imageLoader) private var imageLoader
    @State private var phase: AsyncImagePhase = .empty

    var body: some View {
        content(phase)
            .task(id: url) { await load() }
    }

    private func load() async {
        guard let url else {
            phase = .empty
            return
        }
        do {
            let image = try await imageLoader.image(from: url)
            phase = .success(Image(uiImage: image))
        } catch is CancellationError {
            // Scrolled away mid-load. The loader still finishes and caches.
        } catch {
            phase = .failure(error)
        }
    }
}

extension EnvironmentValues {
    @Entry var imageLoader = ImageLoader()
}
