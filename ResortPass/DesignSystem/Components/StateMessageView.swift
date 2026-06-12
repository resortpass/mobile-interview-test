import SwiftUI

/// Full-screen message used for idle, empty, and error states.
///
/// Centralizing these states guarantees consistent layout/copy treatment across
/// screens and gives every error state the same retry affordance.
struct StateMessageView: View {
    let systemImage: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: RPSpacing.md) {
            Image(systemName: systemImage)
                .font(.largeTitle)
                .imageScale(.large)
                .foregroundStyle(Color.rpBrand)
                .accessibilityHidden(true)

            VStack(spacing: RPSpacing.xxs) {
                Text(title)
                    .font(.rpCardTitle)
                    .foregroundStyle(Color.rpTextPrimary)
                Text(message)
                    .font(.rpSubheadline)
                    .foregroundStyle(Color.rpTextSecondary)
            }
            .multilineTextAlignment(.center)

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(RPPrimaryButtonStyle())
            }
        }
        .padding(RPSpacing.xl)
        // Constrain text width so copy stays readable in landscape.
        .frame(maxWidth: 480)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }
}

#Preview("Error") {
    StateMessageView(
        systemImage: "wifi.exclamationmark",
        title: "Search failed",
        message: "We couldn't reach ResortPass. Please try again.",
        actionTitle: "Try Again",
        action: {}
    )
}
