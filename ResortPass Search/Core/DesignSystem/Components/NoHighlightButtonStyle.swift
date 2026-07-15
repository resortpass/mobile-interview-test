import SwiftUI

/// No pressed-state flash or dimming, for rows where the navigation
/// itself is the tap feedback.
struct NoHighlightButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}

extension ButtonStyle where Self == NoHighlightButtonStyle {
    static var noHighlight: NoHighlightButtonStyle { NoHighlightButtonStyle() }
}
