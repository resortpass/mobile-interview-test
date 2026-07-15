import SwiftUI

enum RPSpacing {
    static let xs: CGFloat = 4
    static let s: CGFloat = 8
    static let m: CGFloat = 12
    static let l: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}

enum RPLayout {
    // Caps card width so landscape doesn't stretch a 3:2 image across
    // the whole screen; portrait iPhone widths all sit below this.
    static let maxCardWidth: CGFloat = 560
}

enum RPRadius {
    static let field: CGFloat = 8
    static let image: CGFloat = 4
}
