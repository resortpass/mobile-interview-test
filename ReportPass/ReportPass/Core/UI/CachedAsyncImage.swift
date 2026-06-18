import SwiftUI

struct CachedAsyncImage<Placeholder: View, Failure: View>: View {
    let url: URL?
    let loader: ImageLoader
    let placeholder: () -> Placeholder
    let failure: () -> Failure

    @State private var image: UIImage?
    @State private var didFail = false

    init(
        url: URL?,
        loader: ImageLoader,
        @ViewBuilder placeholder: @escaping () -> Placeholder,
        @ViewBuilder failure: @escaping () -> Failure
    ) {
        self.url = url
        self.loader = loader
        self.placeholder = placeholder
        self.failure = failure
    }

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
            } else if didFail {
                failure()
            } else {
                placeholder()
            }
        }
        .task(id: url) {
            await load()
        }
    }

    private func load() async {
        guard let url else {
            didFail = true
            return
        }
        image = nil
        didFail = false
        do {
            let loaded = try await loader.image(for: url)
            if !Task.isCancelled {
                image = loaded
            }
        } catch {
            if !Task.isCancelled {
                didFail = true
            }
        }
    }
}
