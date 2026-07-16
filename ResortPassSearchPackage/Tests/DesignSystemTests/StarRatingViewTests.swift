@testable import DesignSystem
import Testing

struct StarRatingViewTests {
    /// Clamps invalid API ratings to a drawable range.
    @Test(
        arguments: [
            (0.0, 0.0),
            (3.5, 0.7),
            (5.0, 1.0),
            (6.0, 1.0),
            (-1.0, 0.0),
            (Double.nan, 0.0),
            (.infinity, 0.0),
        ],
    )
    func fillFractionClampsToDrawableRange(rating: Double, expectedFill: Double) {
        #expect(StarRatingView(rating: rating).fillFraction == expectedFill)
    }
}
