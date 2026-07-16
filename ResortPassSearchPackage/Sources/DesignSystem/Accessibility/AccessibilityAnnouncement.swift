import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

public extension View {
    /// Announces changed, non-nil results through UIKit because SwiftUI's API requires iOS 17.
    func accessibilityAnnouncement(_ message: String?) -> some View {
        modifier(AccessibilityAnnouncementModifier(message: message))
    }
}

private struct AccessibilityAnnouncementModifier: ViewModifier {
    let message: String?

    func body(content: Content) -> some View {
        content.onChange(of: message) { message in
            announce(message)
        }
    }

    private func announce(_ message: String?) {
        guard let message else { return }
        #if canImport(UIKit)
        guard UIAccessibility.isVoiceOverRunning else { return }
        UIAccessibility.post(notification: .announcement, argument: message)
        #endif
    }
}
