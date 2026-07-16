import SwiftUI

/// iOS 16 substitute for ContentUnavailableView with optional actions.
public struct UnavailableView<Actions: View>: View {
    private let title: String
    private let systemImage: String
    private let description: String?
    private let actions: Actions

    public init(
        title: String,
        systemImage: String,
        description: String? = nil,
        @ViewBuilder actions: () -> Actions,
    ) {
        self.title = title
        self.systemImage = systemImage
        self.description = description
        self.actions = actions()
    }

    public var body: some View {
        VStack(spacing: Spacing.sm) {
            VStack(spacing: Spacing.sm) {
                // Decorative; the adjacent text carries the accessible meaning.
                Image(systemName: systemImage)
                    .font(.system(size: 52))
                    .foregroundStyle(.resortPass.textSecondary)
                    .accessibilityHidden(true)
                Text(title)
                    .typeStyle(.title2.bold())
                    .foregroundStyle(.resortPass.textPrimary)
                if let description {
                    Text(description)
                        .typeStyle(.callout)
                        .foregroundStyle(.resortPass.textSecondary)
                        .multilineTextAlignment(.center)
                }
            }
            // Title and description read as one VoiceOver stop; `actions` stays separately focusable.
            .accessibilityElement(children: .combine)

            actions
        }
        .padding(.horizontal, Padding.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

public extension UnavailableView where Actions == EmptyView {
    /// Initializer for placeholders without actions.
    init(
        title: String,
        systemImage: String,
        description: String? = nil,
    ) {
        self.init(title: title, systemImage: systemImage, description: description) {
            EmptyView()
        }
    }
}

#Preview("No actions") {
    UnavailableView(
        title: "No Places Found",
        systemImage: "mappin.slash",
        description: "Try a different city, region, or landmark.",
    )
}

#Preview("With actions") {
    UnavailableView(
        title: "Search Failed",
        systemImage: "exclamationmark.triangle",
        description: "We couldn't complete your search. Please check your connection and try again.",
    ) {
        Button("Try Again") {}
            .buttonStyle(.borderedProminent)
            .padding(.top, Padding.sm)
    }
}

#Preview("Title only") {
    UnavailableView(
        title: "Nothing Here",
        systemImage: "tray",
    )
}
