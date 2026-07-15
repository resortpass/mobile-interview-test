import SwiftUI

// Template-rendered vector PDFs; unlike SF Symbols they don't follow
// font size, so call sites need an explicit frame.
enum RPIcon {
    static let clear = Image("Icons/Clear")
    static let hotel = Image("Icons/Hotel")
    static let location = Image("Icons/Location")
}
