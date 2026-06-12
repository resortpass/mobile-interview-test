import SwiftUI

/// The app's primary call-to-action button (e.g. "Try Again" in error states).
struct RPPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.rpSubheadline.weight(.semibold))
            .foregroundStyle(Color.rpOnBrand)
            .padding(.horizontal, RPSpacing.lg)
            .padding(.vertical, RPSpacing.sm)
            .background(Color.rpBrand, in: Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
