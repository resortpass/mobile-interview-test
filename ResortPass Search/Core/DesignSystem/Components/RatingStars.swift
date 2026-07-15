import SwiftUI
import UIKit

/// Decorative only — parents supply the accessible description.
struct RatingStars: View {
    let rating: Double

    var body: some View {
        starRow(color: Color(uiColor: .systemGray4))
            .overlay(alignment: .leading) {
                starRow(color: RPColor.rating)
                    .mask(alignment: .leading) {
                        GeometryReader { geometry in
                            Rectangle()
                                .frame(width: geometry.size.width * fillFraction)
                        }
                    }
            }
            .accessibilityHidden(true)
    }

    private var fillFraction: CGFloat {
        CGFloat(min(max(rating, 0), 5) / 5)
    }

    private func starRow(color: Color) -> some View {
        HStack(spacing: 1) {
            ForEach(0..<5, id: \.self) { _ in
                Image(systemName: "star.fill")
                    .font(.caption)
            }
        }
        .foregroundStyle(color)
    }
}

#Preview {
    VStack(spacing: 8) {
        RatingStars(rating: 4.7)
        RatingStars(rating: 2.5)
        RatingStars(rating: 0)
    }
}
