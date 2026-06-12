import SwiftUI

/// A single autocomplete suggestion row.
struct PlaceRowView: View {
    let place: Place

    var body: some View {
        HStack(spacing: RPSpacing.sm) {
            Image(systemName: iconName)
                .font(.rpBody)
                .foregroundStyle(Color.rpBrand)
                .frame(width: 28, height: 28)
                .background(Color.rpBrand.opacity(0.12), in: RoundedRectangle(cornerRadius: RPRadius.chip))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(place.name)
                    .font(.rpRowTitle)
                    .foregroundStyle(Color.rpTextPrimary)
                Text(subtitle)
                    .font(.rpCaption)
                    .foregroundStyle(Color.rpTextSecondary)
            }
        }
        .padding(.vertical, RPSpacing.xxs)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Shows hotels near \(place.name)")
    }

    private var iconName: String {
        switch place.kind {
        case .city: "building.2"
        case .state, .region: "map"
        case .country: "globe.americas"
        case .hotel: "bed.double"
        case .unknown: "mappin.and.ellipse"
        }
    }

    private var subtitle: String {
        var parts = [place.kind == .unknown ? "Place" : place.kind.rawValue.capitalized]
        if let countryCode = place.countryCode {
            parts.append(countryCode)
        }
        return parts.joined(separator: " \u{00B7} ")
    }
}
