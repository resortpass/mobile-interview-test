import DesignSystem
import Testing

#if canImport(UIKit)
import UIKit

struct TypeStyleTests {
    /// Verifies registered brand faces resolve through the UIKit navigation-title path.
    @Test(
        arguments: [
            ("largeTitle", TypeStyle.largeTitle, "Moulin-Light"),
            ("headline", .headline, "Basetica-Medium"),
            ("body", .body, "Basetica-Regular"),
            ("body.bold()", .body.bold(), "Basetica-Bold"),
        ],
    )
    func resolvesRegisteredUIFonts(name: String, style: TypeStyle, expectedFace: String) {
        #expect(style.resolvedUIFont.fontName == expectedFace, "\(name)")
    }

    /// Verifies title tracking reaches UIKit navigation attributes.
    @Test
    func textAttributesCarryTracking() throws {
        let kern = try #require(TypeStyle.title.textAttributes[.kern] as? CGFloat)
        #expect(kern == -0.56)
    }
}
#endif
