import SwiftUI
import UIKit

enum RPShadow {
    // Spec #6A72871F; cleared in dark mode, where a dark shadow on a
    // dark background does nothing.
    static let image = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? .clear
            : UIColor(red: 0x6A / 255, green: 0x72 / 255, blue: 0x87 / 255, alpha: 0x1F / 255)
    })
}

extension View {
    // Spec box-shadow 0px 5px 12px; a CSS blur of 12 is a SwiftUI radius
    // of 6.
    func rpImageShadow() -> some View {
        shadow(color: RPShadow.image, radius: 6, x: 0, y: 5)
    }
}
