import Foundation

protocol PlaceSearching: Sendable {
    func places(matching term: String) async throws -> [Place]
}
