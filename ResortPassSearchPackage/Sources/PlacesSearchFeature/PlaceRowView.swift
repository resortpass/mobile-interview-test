import DesignSystem
import Models
import SwiftUI

struct PlaceRowView: View {
    let place: Place

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack {
            Image(systemName: place.type.systemImageName)
                .foregroundStyle(.resortPass.brandPrimary)
                // The row exposes the icon's meaning through accessibilityValue.
                .accessibilityHidden(true)
            Text(place.name)
                // Allow full labels at accessibility sizes instead of truncating similar place names.
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                .typeStyle(.body)
                .foregroundStyle(.resortPass.textPrimary)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.resortPass.textTertiary)
                .accessibilityHidden(true)
        }
        .contentShape(Rectangle())
        .accessibilityValue(place.type.accessibilityDescription ?? "")
    }
}

extension Place.PlaceType {
    var systemImageName: String {
        switch self {
        case .alias, .unknown:
            "mappin.and.ellipse"
        case .city:
            "building.2"
        case .country:
            "globe.americas"
        case .hotel:
            "building"
        case .state:
            "map"
        }
    }

    /// Spoken meaning for non-generic place icons.
    var accessibilityDescription: String? {
        switch self {
        case .alias, .unknown:
            nil
        case .city:
            "City"
        case .country:
            "Country"
        case .hotel:
            "Hotel"
        case .state:
            "State"
        }
    }
}

#Preview {
    PlaceRowView(
        place: Place(
            id: 1,
            name: "Miami Beach",
            type: .city,
            latitude: 25.790654,
            longitude: -80.130045,
        ),
    )
}
