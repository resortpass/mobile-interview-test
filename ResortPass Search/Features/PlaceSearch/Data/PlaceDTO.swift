import Foundation

// Everything except `id` is optional, so a partially broken element
// fails our validation and gets dropped instead of killing the decode.
nonisolated struct PlaceDTO: Decodable {
    let id: Int
    let name: String?
    let type: String?
    let latitude: Double?
    let longitude: Double?
}

extension Place {
    // nil rather than defaults: a suggestion without a coordinate can't
    // power the hotel search and would dead-end the user.
    init?(dto: PlaceDTO) {
        guard
            let name = dto.name, !name.isEmpty,
            let latitude = dto.latitude,
            let longitude = dto.longitude
        else { return nil }

        let kind: Kind
        switch dto.type {
        case "hotel": kind = .hotel
        case "city": kind = .city
        case "alias": kind = .alias
        default: kind = .other
        }

        self.init(
            numericID: dto.id,
            name: name,
            kind: kind,
            coordinate: Coordinate(latitude: latitude, longitude: longitude)
        )
    }
}
