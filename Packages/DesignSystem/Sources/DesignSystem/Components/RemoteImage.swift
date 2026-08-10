//
//  RemoteImage.swift
//  DesignSystem
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI

/// A photo from the network, with a placeholder while it loads and if it fails. Loading goes
/// through `\.imageLoader`, so what happens behind it — caching, prefetching, nothing at all —
/// is the environment's business, not the call site's.
public struct RemoteImage: View {

    private let url: URL?
    private let aspectRatio: CGFloat?

    @Environment(\.imageLoader) private var loader

    @State private var image: Image?
    @State private var box: CGSize = .zero

    public init(url: URL?, aspectRatio: CGFloat? = nil) {
        self.url = url
        self.aspectRatio = aspectRatio
    }

    public var body: some View {
        /// The box is derived from the width — `Color.clear` at a fixed ratio — and the photo fills
        /// it inside. Putting `.aspectRatio(_, contentMode: .fill)` on the image itself instead lets
        /// it grow to whatever height it is offered, which swallows everything below it in a card.
        Color.clear
            .aspectRatio(aspectRatio, contentMode: .fit)
            .overlay {
                content
            }
            .clipped()
            .background {
                /// Measures the box so the photo is decoded at the size it will be drawn, not at
                /// whatever the file happens to be.
                GeometryReader { proxy in
                    Color.clear.onAppear {
                        box = proxy.size
                    }
                }
            }
            .task(id: LoadKey(url: url, box: box)) {
                await load()
            }
    }

    /// Re-loads when the URL changes, and once when the box is first measured — not on every
    /// sub-point layout change.
    private struct LoadKey: Equatable {

        let url: URL?
        let box: CGSize

        static func == (lhs: LoadKey, rhs: LoadKey) -> Bool {
            lhs.url == rhs.url && Int(lhs.box.width) == Int(rhs.box.width)
        }
    }

    @ViewBuilder private var content: some View {
        if let image {
            image
                .resizable()
                .scaledToFill()
                .transition(.opacity)
        } else {
            Palette.placeholder
                .overlay {
                    Image(systemName: "photo")
                        .foregroundStyle(Palette.textSecondary)
                }
        }
    }

    private func load() async {
        guard let url, box.width > 0 else {
            return
        }
        guard let loaded = try? await loader.image(for: url, targetSize: box) else {
            return
        }
        image = Image(platformImage: loaded)
    }
}

#if DEBUG
struct RemoteImage_Previews: PreviewProvider {

    static var previews: some View {
        framed(URL(string: "https://example.com/a.jpg"))
            .environment(\.imageLoader, PreviewImageLoader())
            .previewDisplayName("Loaded")

        framed(URL(string: "https://example.com/b.jpg"))
            .environment(\.imageLoader, PreviewImageLoader(delay: .seconds(600)))
            .previewDisplayName("Still loading")

        framed(nil)
            .previewDisplayName("No URL at all")
    }

    private static func framed(_ url: URL?) -> some View {
        RemoteImage(url: url, aspectRatio: Size.cardImageAspect)
            .clipShape(RoundedRectangle(cornerRadius: Radius.image, style: .continuous))
            .padding(Spacing.large)
            .frame(width: 320)
            .previewLayout(.sizeThatFits)
    }
}

#endif
