import SwiftUI

/// Preview-only gallery of every `ResortPassPalette` token plus a composite sample. Rendering each
/// token by name makes a colorset/property mismatch immediately visible — a missing asset draws as
/// clear. Keep this in sync when adding tokens.
private struct PaletteSwatchGrid: View {
    private let tokens: [(name: String, color: Color)] = [
        ("backgroundPrimary", .resortPass.backgroundPrimary),
        ("backgroundSecondary", .resortPass.backgroundSecondary),
        ("surface", .resortPass.surface),
        ("textPrimary", .resortPass.textPrimary),
        ("textSecondary", .resortPass.textSecondary),
        ("textTertiary", .resortPass.textTertiary),
        ("textOnBrand", .resortPass.textOnBrand),
        ("brandPrimary", .resortPass.brandPrimary),
        ("accent", .resortPass.accent),
        ("accentSoft", .resortPass.accentSoft),
        ("premiumText", .resortPass.premiumText),
        ("premiumBackground", .resortPass.premiumBackground),
        ("rating", .resortPass.rating),
        ("border", .resortPass.border),
        ("separator", .resortPass.separator),
        ("fillSubtle", .resortPass.fillSubtle),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 96), spacing: Spacing.md)],
                    spacing: Spacing.md,
                ) {
                    ForEach(tokens, id: \.name) { token in
                        VStack(spacing: Spacing.xs) {
                            RoundedRectangle(cornerRadius: CornerRadius.sm)
                                .fill(token.color)
                                .frame(height: 48)
                                .overlay {
                                    RoundedRectangle(cornerRadius: CornerRadius.sm)
                                        .stroke(.resortPass.border, lineWidth: 1)
                                }

                            Text(token.name)
                                .font(.caption2)
                                .foregroundStyle(.resortPass.textSecondary)
                        }
                    }
                }

                compositeSample
            }
            .padding(Padding.md)
        }
        .background(.resortPass.backgroundPrimary)
    }

    private var compositeSample: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                Text("The Fontainebleau")
                    .font(.headline)
                    .foregroundStyle(.resortPass.textPrimary)

                Spacer()

                Text("Spa Exclusive")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.resortPass.premiumText)
                    .padding(.horizontal, Padding.sm)
                    .padding(.vertical, Padding.xs)
                    .background(.resortPass.premiumBackground, in: Capsule())
            }

            HStack(spacing: Spacing.sm) {
                StarRatingView(rating: 4.5)
                    .foregroundStyle(.resortPass.rating)

                Text("4.5 (1,200)")
                    .foregroundStyle(.resortPass.textSecondary)

                Spacer()

                Text("20% Off")
                    .fontWeight(.semibold)
                    .foregroundStyle(.resortPass.accent)
            }
            .font(.footnote)

            Text("Miami Beach, FL — pool, spa, and daybeds from $40.")
                .font(.subheadline)
                .foregroundStyle(.resortPass.textSecondary)

            Text("Book Day Pass")
                .font(.callout.weight(.semibold))
                .foregroundStyle(.resortPass.textOnBrand)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Padding.sm)
                .background(
                    .resortPass.brandPrimary,
                    in: RoundedRectangle(cornerRadius: CornerRadius.sm),
                )
        }
        .padding(Padding.md)
        .background(.resortPass.surface)
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.sm))
        .overlay {
            RoundedRectangle(cornerRadius: CornerRadius.sm)
                .stroke(.resortPass.border, lineWidth: 1)
        }
    }
}

#Preview("Palette — Light") {
    PaletteSwatchGrid()
}

#Preview("Palette — Dark") {
    PaletteSwatchGrid()
        .preferredColorScheme(.dark)
}
