import SwiftUI

struct PlaceRow: View {
    let place: Place

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            Image(systemName: iconName)
                .frame(width: 36, height: 36)
                .background(AppColors.surface, in: Circle())
                .foregroundStyle(AppColors.accent)

            VStack(alignment: .leading, spacing: 2) {
                Text(place.name)
                    .font(AppTypography.headline)
                    .foregroundStyle(AppColors.primaryText)
                if let subtitle {
                    Text(subtitle)
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.secondaryText)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(AppColors.secondaryText)
                .font(.system(size: 13, weight: .semibold))
        }
        .padding(.vertical, AppSpacing.xs)
        .contentShape(Rectangle())
    }

    private var iconName: String {
        switch place.type {
        case "city": return "building.2"
        case "hotel": return "bed.double"
        default: return "mappin.and.ellipse"
        }
    }

    private var subtitle: String? {
        switch place.type {
        case "city":
            if let state = place.stateCode { return "City • \(state)" }
            return "City"
        case "hotel":
            return [place.cityName, place.stateCode].compactMap { $0 }.joined(separator: ", ")
        default:
            return place.type?.capitalized
        }
    }
}
