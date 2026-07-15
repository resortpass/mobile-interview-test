import SwiftUI

struct PlaceRow: View {
    let place: Place
    let highlightedTerm: String

    var body: some View {
        HStack(spacing: RPSpacing.m) {
            icon
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
                .foregroundStyle(RPColor.textPrimary)
                .accessibilityHidden(true)
            Text(highlightedName)
                .font(RPTypography.suggestion)
                .foregroundStyle(RPColor.textPrimary)
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(.vertical, RPSpacing.xs)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityDescription)
    }

    private var icon: Image {
        switch place.kind {
        case .hotel:
            return RPIcon.hotel
        case .city, .alias, .other:
            return RPIcon.location
        }
    }

    private var highlightedName: AttributedString {
        var attributed = AttributedString(place.name)
        let term = highlightedTerm.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty,
              let range = attributed.range(
                of: term,
                options: [.caseInsensitive, .diacriticInsensitive]
              )
        else { return attributed }

        attributed[range].font = RPTypography.suggestionMatch
        return attributed
    }

    private var accessibilityDescription: String {
        switch place.kind {
        case .hotel:
            return "\(place.name), hotel"
        case .city, .alias, .other:
            return "\(place.name), destination"
        }
    }
}

#Preview {
    List {
        PlaceRow(
            place: Place(numericID: 1, name: "Miami, Florida", kind: .city,
                         coordinate: Coordinate(latitude: 0, longitude: 0)),
            highlightedTerm: "Miami"
        )
        PlaceRow(
            place: Place(numericID: 2, name: "Miami Airport Marriott", kind: .hotel,
                         coordinate: Coordinate(latitude: 0, longitude: 0)),
            highlightedTerm: "Miami"
        )
    }
    .listStyle(.plain)
}
