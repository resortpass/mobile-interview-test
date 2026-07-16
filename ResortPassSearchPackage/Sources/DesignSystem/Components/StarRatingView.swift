import SwiftUI

/// Five stars whose leading fill represents a rating between zero and five.
public struct StarRatingView: View {
    private static let maximumRating = 5.0

    private let rating: Double

    public init(rating: Double) {
        self.rating = rating
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(0 ..< Int(Self.maximumRating), id: \.self) { _ in
                Image(systemName: "star")
            }
        }
        .overlay {
            GeometryReader { geometry in
                HStack(spacing: 0) {
                    ForEach(0 ..< Int(Self.maximumRating), id: \.self) { _ in
                        Image(systemName: "star.fill")
                    }
                }
                .mask(alignment: .leading) {
                    Rectangle()
                        .frame(width: geometry.size.width * fillFraction)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(formattedRating) out of 5 stars")
    }

    /// Internal rather than private so tests can pin the clamping behavior.
    static func clampedRating(_ rating: Double) -> Double {
        guard rating.isFinite else { return 0 }
        return min(max(rating, 0), maximumRating)
    }

    var fillFraction: Double {
        Self.clampedRating(rating) / Self.maximumRating
    }

    private var formattedRating: String {
        Self.clampedRating(rating).formatted(
            .number.precision(.fractionLength(0 ... 2)),
        )
    }
}

#Preview("Ratings") {
    VStack(alignment: .leading, spacing: Spacing.md) {
        StarRatingView(rating: 0)
        StarRatingView(rating: 3.5)
        StarRatingView(rating: 5)
    }
    .font(.title2)
    .foregroundStyle(.resortPass.rating)
    .padding(Padding.md)
}
