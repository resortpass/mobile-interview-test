import SwiftUI

struct PlaceRow: View {
    let place: Place

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.9))
                    .frame(width: 52, height: 52)

                Image(systemName: "mappin.and.ellipse")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Color(red: 0.07, green: 0.46, blue: 0.65))
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(place.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)

                Text(place.typeLabel)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color(red: 0.07, green: 0.46, blue: 0.65))

                Text(place.locationSummary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
            }

            Spacer(minLength: 12)

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.bold))
                .foregroundStyle(.tertiary)
                .padding(.top, 4)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.84), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.black.opacity(0.05), lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(0.04), radius: 14, y: 8)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(place.name), \(place.typeLabel), \(place.locationSummary)")
    }
}

#Preview {
    PlaceRow(
        place: Place(
            id: 236,
            name: "Newport Beach, California",
            type: "city",
            detailedType: "city",
            url: nil,
            parentID: nil,
            parentType: nil,
            stateCode: "CA",
            countryCode: "US",
            cityName: "Newport Beach",
            latitude: 33.6189,
            longitude: -117.9298,
            distanceSearchOnly: false,
            indexName: nil,
            objectID: nil,
            queryID: nil
        )
    )
        .padding()
        .background(Color(.systemGroupedBackground))
}
