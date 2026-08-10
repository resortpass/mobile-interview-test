//
//  EmptyState.swift
//  DesignSystem
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI

/// The shared "nothing here" panel: used for a first run, for no results, and for a failure with
/// something to do about it. `ContentUnavailableView` on iOS 17+, the same layout by hand below.
public struct EmptyState: View {

    private let title: String
    private let systemImage: String
    private let description: String?
    private let retry: (() -> Void)?

    public init(
        title: String,
        systemImage: String,
        description: String? = nil,
        retry: (() -> Void)? = nil
    ) {
        self.title = title
        self.systemImage = systemImage
        self.description = description
        self.retry = retry
    }

    public var body: some View {
        VStack(spacing: Spacing.large) {
            panel

            if let retry {
                Button(action: retry) {
                    Text("empty.retry", bundle: .module)
                        .font(Typography.detail.weight(.semibold))
                        .padding(.horizontal, Spacing.large)
                        .padding(.vertical, Spacing.small)
                }
                .buttonStyle(.borderedProminent)
                .tint(Palette.accent)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.background)
    }

    @ViewBuilder private var panel: some View {
        if #available(iOS 17, macOS 14, *) {
            ContentUnavailableView(title, systemImage: systemImage, description: description.map(Text.init))
                .frame(maxHeight: retry == nil ? .infinity : 260)
        } else {
            VStack(spacing: Spacing.small) {
                Image(systemName: systemImage)
                    .font(.largeTitle)
                    .foregroundStyle(Palette.textSecondary)
                Text(title)
                    .font(Typography.emptyStateTitle)
                    .foregroundStyle(Palette.textPrimary)
                if let description {
                    Text(description)
                        .font(Typography.detail)
                        .foregroundStyle(Palette.textSecondary)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(Spacing.large)
        }
    }
}

#if DEBUG

/// Each state as its own canvas entry: return several views from `previews` and Xcode lists them
/// separately, switchable from the canvas picker. Every preview in the project follows this shape.
struct EmptyState_Previews: PreviewProvider {

    static var previews: some View {
        EmptyState(title: "No places found", systemImage: "mappin.slash")
            .previewDisplayName("Title only")

        EmptyState(
            title: "Find day passes",
            systemImage: "magnifyingglass",
            description: "Search for a city or hotel to see day passes nearby."
        )
        .previewDisplayName("With a description")

        EmptyState(
            title: "Something went wrong",
            systemImage: "wifi.slash",
            description: "You appear to be offline. Check your connection and try again.",
            retry: {}
        )
        .previewDisplayName("With something to do about it")

        EmptyState(title: "No hotels here", systemImage: "bed.double", retry: {})
            .preferredColorScheme(.dark)
            .previewDisplayName("Dark")

        EmptyState(
            title: "Something went wrong",
            systemImage: "wifi.slash",
            description: "You appear to be offline. Check your connection and try again.",
            retry: {}
        )
        .environment(\.sizeCategory, .accessibilityExtraLarge)
        .previewDisplayName("Largest text size")
    }
}

#endif
