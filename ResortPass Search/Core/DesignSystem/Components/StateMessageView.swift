import SwiftUI

struct StateMessageView: View {
    let systemImage: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: RPSpacing.m) {
            Image(systemName: systemImage)
                .font(.largeTitle)
                .foregroundStyle(RPColor.textSecondary)
                .accessibilityHidden(true)
            Text(title)
                .font(RPTypography.stateTitle)
                .foregroundStyle(RPColor.textPrimary)
            Text(message)
                .font(RPTypography.stateBody)
                .foregroundStyle(RPColor.textSecondary)
                .multilineTextAlignment(.center)
        }
        .accessibilityElement(children: .combine)
    }
}
