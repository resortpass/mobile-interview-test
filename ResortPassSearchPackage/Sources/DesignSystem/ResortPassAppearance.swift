import SwiftUI

#if canImport(UIKit)
import UIKit

/// Brand styling for the UIKit chrome that SwiftUI renders but doesn't let a view style directly.
public enum ResortPassAppearance {
    /// Applies brand typography before SwiftUI creates its iOS 16 navigation bars.
    @MainActor
    public static func applyNavigationBar() {
        let titleColor = UIColor(Color.resortPass.textPrimary)
        let inline = TypeStyle.headline.textAttributes.merging([.foregroundColor: titleColor]) { _, new in new }
        let large = TypeStyle.largeTitle.textAttributes.merging([.foregroundColor: titleColor]) { _, new in new }

        func branded(_ configureBackground: (UINavigationBarAppearance) -> Void) -> UINavigationBarAppearance {
            // Build appearances explicitly because the proxy does not expose UIKit defaults.
            let appearance = UINavigationBarAppearance()
            configureBackground(appearance)
            appearance.titleTextAttributes = inline
            appearance.largeTitleTextAttributes = large
            return appearance
        }

        let standard = branded { $0.configureWithDefaultBackground() }
        let scrollEdge = branded { $0.configureWithTransparentBackground() }

        let proxy = UINavigationBar.appearance()
        proxy.standardAppearance = standard
        proxy.compactAppearance = standard
        proxy.scrollEdgeAppearance = scrollEdge
        proxy.compactScrollEdgeAppearance = scrollEdge
    }
}
#endif
