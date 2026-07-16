@testable import DesignSystem
import SwiftUI
import Testing

struct BrandFontTests {
    /// Verifies SwiftUI weights map to the nearest bundled font face.
    @Test(
        arguments: [
            (BrandFont.moulin, Font.Weight?.none, "Moulin-Light"),
            // Moulin only ships a Light face — weight adjustments must not invent one.
            (.moulin, .bold, "Moulin-Light"),
            (.basetica, nil, "Basetica-Regular"),
            (.basetica, .light, "Basetica-Light"),
            (.basetica, .regular, "Basetica-Regular"),
            (.basetica, .medium, "Basetica-Medium"),
            // In-between weights resolve to the nearest available face.
            (.basetica, .semibold, "Basetica-Medium"),
            (.basetica, .bold, "Basetica-Bold"),
            (.basetica, .black, "Basetica-Bold"),
        ],
    )
    func mapsWeightsToPostScriptNames(family: BrandFont, weight: Font.Weight?, expectedName: String) {
        #expect(family.postScriptName(for: weight) == expectedName)
    }
}
