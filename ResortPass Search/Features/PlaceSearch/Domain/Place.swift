import Foundation

struct Place: Identifiable, Hashable {
    enum Kind: Hashable {
        case city
        case hotel
        case alias
        case other
    }

    // Identity is (kind, number) rather than the number alone: the API's
    // numeric ids come from separate sequences per type, so a city and a
    // hotel can share a number within one result list.
    struct ID: Hashable {
        let kind: Kind
        let number: Int
    }

    let numericID: Int
    let name: String
    let kind: Kind
    let coordinate: Coordinate

    var id: ID { ID(kind: kind, number: numericID) }
}

struct Coordinate: Hashable {
    let latitude: Double
    let longitude: Double
}
