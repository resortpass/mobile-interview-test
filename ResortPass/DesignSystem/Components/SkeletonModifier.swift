import SwiftUI

/// Turns placeholder content into a loading skeleton: redacts it, pulses it
/// gently, and collapses it into a single inert accessibility element.
///
/// One animation drives the whole container (rather than per-row effects) so
/// every row breathes in sync and nothing restarts when rows are reused.
private struct SkeletonModifier: ViewModifier {
    /// VoiceOver announcement for the loading region, e.g. "Loading hotels".
    let label: String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isDimmed = false

    func body(content: Content) -> some View {
        content
            .redacted(reason: .placeholder)
            .opacity(isDimmed ? 0.5 : 1)
            .disabled(true)
            .scrollDisabled(true)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                    isDimmed = true
                }
            }
    }
}

extension View {
    /// Renders this placeholder content as a pulsing, non-interactive skeleton.
    func skeleton(label: String) -> some View {
        modifier(SkeletonModifier(label: label))
    }
}
