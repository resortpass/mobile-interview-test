//
//  FavoriteButton.swift
//  DetailsFeature
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI
import DesignSystem

/// The heart on a hotel photo. Lives here rather than in `DesignSystem`: one screen uses it, and
/// "favourite a hotel" is this product's vocabulary, not a drawing primitive.
///
/// A photo can be any colour, so a single-colour glyph disappears against roughly half of them —
/// a dark heart vanished against a dark building. It is drawn as two layers instead: a translucent
/// dark fill that reads on pale photos, and a white outline that reads on dark ones. Whichever the
/// photo is, one of the two stands out.
struct FavoriteButton: View {

    @Binding private var isFavorite: Bool

    /// Scales with the reader's text size, like every other glyph on the card.
    @ScaledMetric(relativeTo: .body) private var glyph: CGFloat = 22

    init(isFavorite: Binding<Bool>) {
        _isFavorite = isFavorite
    }

    var body: some View {
        Button {
            isFavorite.toggle()
        } label: {
            heart
                .frame(width: Size.tapTarget, height: Size.tapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(isFavorite ? "favorite.remove" : "favorite.add", bundle: .module))
        .accessibilityAddTraits(isFavorite ? [.isButton, .isSelected] : .isButton)
    }

    private var heart: some View {
        Image(systemName: "heart.fill")
            .font(.system(size: glyph, weight: .regular))
            .foregroundStyle(isFavorite ? Palette.favorite : Palette.overlayFill)
            .overlay {
                Image(systemName: "heart")
                    .font(.system(size: glyph, weight: .medium))
                    .foregroundStyle(Palette.overlayBezel)
            }
            .shadow(color: .black.opacity(0.28), radius: 3, y: 1)
    }
}

#if DEBUG
struct FavoriteButton_Previews: PreviewProvider {

    static var previews: some View {
        VStack(spacing: Spacing.large) {
            backdrop(Color(white: 0.9))
            backdrop(Color(white: 0.2))
            backdrop(Color(red: 0.2, green: 0.45, blue: 0.2))
        }
        .padding(Spacing.large)
        .previewLayout(.sizeThatFits)
        .previewDisplayName("On every kind of photo")

        HStack(spacing: Spacing.xLarge) {
            Toggled(isFavorite: false)
            Toggled(isFavorite: true)
        }
        .padding(Spacing.large)
        .previewLayout(.sizeThatFits)
        .previewDisplayName("Saved and not")
    }

    /// The control has to stay legible on a photo of any brightness, which is the whole reason it
    /// is drawn as a translucent fill under a white outline.
    private static func backdrop(_ shade: Color) -> some View {
        shade
            .frame(height: 80)
            .clipShape(RoundedRectangle(cornerRadius: Radius.image, style: .continuous))
            .overlay(alignment: .topTrailing) {
                Toggled(isFavorite: false)
            }
    }

    private struct Toggled: View {

        @State var isFavorite: Bool

        var body: some View {
            FavoriteButton(isFavorite: $isFavorite)
        }
    }
}

#endif
