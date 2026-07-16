import SwiftUI

public extension View {
    /// Applies brand typography; set weight on `TypeStyle` because Basetica weights are separate faces.
    func typeStyle(_ style: TypeStyle) -> some View {
        modifier(TypeStyleModifier(style: style))
    }
}

/// Applies a ``TypeStyle``'s resolved font and (when set) its tracking and line spacing.
struct TypeStyleModifier: ViewModifier {
    let style: TypeStyle

    func body(content: Content) -> some View {
        content
            .font(style.resolvedFont)
            .modifier(OptionalTrackingModifier(tracking: style.tracking))
            .modifier(OptionalLineSpacingModifier(lineSpacing: style.lineSpacing))
    }
}

private struct OptionalTrackingModifier: ViewModifier {
    let tracking: CGFloat?

    func body(content: Content) -> some View {
        if let tracking {
            content.tracking(tracking)
        } else {
            content
        }
    }
}

private struct OptionalLineSpacingModifier: ViewModifier {
    let lineSpacing: CGFloat?

    func body(content: Content) -> some View {
        if let lineSpacing {
            content.lineSpacing(lineSpacing)
        } else {
            content
        }
    }
}
