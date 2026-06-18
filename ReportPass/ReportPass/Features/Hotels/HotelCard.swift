import SwiftUI

struct HotelCard: View {
    let hotel: Hotel
    let imageLoader: ImageLoader

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CachedAsyncImage(
                url: hotel.imageURL,
                loader: imageLoader,
                placeholder: {
                    AppColors.surface
                        .overlay(ProgressView())
                },
                failure: {
                    AppColors.surface
                        .overlay(
                            Image(systemName: "photo")
                                .foregroundStyle(AppColors.secondaryText)
                        )
                }
            )
            .aspectRatio(16.0/10.0, contentMode: .fill)
            .frame(maxWidth: .infinity)
            .clipped()

            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                header
                if let location = locationLine {
                    Text(location)
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.secondaryText)
                }
                if let desc = hotel.shortDescription, !desc.isEmpty {
                    Text(desc)
                        .font(AppTypography.body)
                        .foregroundStyle(AppColors.secondaryText)
                        .lineLimit(2)
                }
                footer
            }
            .padding(AppSpacing.md)
        }
        .background(AppColors.background)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .stroke(AppColors.separator, lineWidth: 1.0)
        )
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(hotel.name)
                .font(AppTypography.title)
                .foregroundStyle(AppColors.primaryText)
                .lineLimit(1)
            Spacer()
            if let rating = hotel.rating, rating > 0 {
                HStack(spacing: 2) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(AppColors.star)
                    Text(String(format: "%.1f", rating))
                        .font(AppTypography.callout)
                        .foregroundStyle(AppColors.primaryText)
                    if let reviews = hotel.reviews, reviews > 0 {
                        Text("(\(reviews))")
                            .font(AppTypography.caption)
                            .foregroundStyle(AppColors.secondaryText)
                    }
                }
            }
        }
    }

    private var locationLine: String? {
        let pieces = [hotel.cityName, hotel.state].compactMap { $0 }
        guard !pieces.isEmpty else { return nil }
        var line = pieces.joined(separator: ", ")
        if let miles = hotel.distanceMiles, miles > 0 {
            line += " • \(String(format: "%.1f mi", miles))"
        }
        return line
    }

    private var footer: some View {
        HStack {
            if let price = hotel.lowestPrice {
                VStack(alignment: .leading, spacing: 0) {
                    Text("From")
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.secondaryText)
                    Text(String(format: "$%.0f", price))
                        .font(AppTypography.headline)
                        .foregroundStyle(AppColors.primaryText)
                }
            }
            Spacer()
            if let stars = hotel.hotelStar, stars > 0 {
                HStack(spacing: 1) {
                    ForEach(0..<stars, id: \.self) { _ in
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(AppColors.star)
                    }
                }
            }
        }
    }
}
